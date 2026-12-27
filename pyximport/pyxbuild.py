"""Build a Pyrex file from .pyx source to .so loadable module using
the installed distutils infrastructure. Call:

out_fname = pyx_to_dll("foo.pyx")
"""
import errno
import os
import shutil
import sys
import tempfile

from distutils import log
from distutils.errors import DistutilsArgError, DistutilsError, CCompilerError
from distutils.extension import Extension
from distutils.util import grok_environment_error
try:
    from Cython.Distutils.build_ext import build_ext as _cython_build_ext, _build_ext
    HAS_CYTHON = True
except ImportError:
    HAS_CYTHON = False

DEBUG = 0

_reloads={}


def _is_up_to_date(target, sources):
    # Like distutils' newer_group(sources, target, missing='newer'), negated.
    try:
        target_mtime = os.path.getmtime(target)
        return all(os.path.getmtime(source) <= target_mtime for source in sources)
    except OSError:
        return False


def _replace_file(path, target):
    # Like os.replace(), but also from another file system, e.g. to the source tree with inplace=True.
    try:
        os.replace(path, target)
    except OSError as exc:
        if exc.errno != errno.EXDEV:
            raise
        tmp_path = '%s.%d.tmp' % (target, os.getpid())
        shutil.copy2(path, tmp_path)
        try:
            os.replace(tmp_path, target)
        except OSError:
            try:
                os.unlink(tmp_path)
            except OSError:
                pass
            raise


if HAS_CYTHON:
    class _build_ext_privately(_build_ext):
        """Compile and link each module in a temporary directory of its own, and only then move it
        into place.  Other processes may build or import the same module at the same time.
        """
        def build_extension(self, ext):
            ext_path = self.get_ext_fullpath(ext.name)
            sources = list(ext.sources) + list(ext.depends)
            if not self.force and _is_up_to_date(ext_path, sources):
                log.debug("skipping '%s' extension (up-to-date)", ext.name)
                return

            build_temp, build_lib, inplace = self.build_temp, self.build_lib, self.inplace
            os.makedirs(build_temp, exist_ok=True)
            # mkdtemp() returns an absolute path in Python 3.12+, but pyximport uses relative paths on Windows
            # to keep them short.
            self.build_temp = self.build_lib = os.path.join(
                build_temp, os.path.basename(tempfile.mkdtemp(dir=build_temp)))
            self.inplace = False
            try:
                super().build_extension(ext)
                os.makedirs(os.path.dirname(ext_path), exist_ok=True)
                try:
                    _replace_file(self.get_ext_fullpath(ext.name), ext_path)
                except PermissionError:
                    # Windows cannot replace a module that another process has loaded.
                    # Keep it if it is up to date, e.g. because that process has just built it.
                    if not _is_up_to_date(ext_path, sources):
                        raise
            finally:
                shutil.rmtree(self.build_temp, ignore_errors=True)
                self.build_temp, self.build_lib, self.inplace = build_temp, build_lib, inplace

    class build_ext(_cython_build_ext, _build_ext_privately):
        pass


def pyx_to_dll(filename, ext=None, force_rebuild=0, build_in_temp=False, pyxbuild_dir=None,
               setup_args=None, reload_support=False, inplace=False):
    """Compile a PYX file to a DLL and return the name of the generated .so
       or .dll ."""
    assert os.path.exists(filename), "Could not find %s" % os.path.abspath(filename)

    path, name = os.path.split(os.path.abspath(filename))

    if not ext:
        modname, extension = os.path.splitext(name)
        assert extension in (".pyx", ".py"), extension
        if not HAS_CYTHON:
            filename = filename[:-len(extension)] + '.c'
        ext = Extension(name=modname, sources=[filename])

    if setup_args is None:
        setup_args = {}
    if not pyxbuild_dir:
        pyxbuild_dir = os.path.join(path, "_pyxbld")

    package_base_dir = path
    for package_name in ext.name.split('.')[-2::-1]:
        package_base_dir, pname = os.path.split(package_base_dir)
        if pname != package_name:
            # something is wrong - package path doesn't match file path
            package_base_dir = None
            break

    script_args=setup_args.get("script_args",[])
    if DEBUG or "--verbose" in script_args:
        quiet = "--verbose"
    else:
        quiet = "--quiet"
    if build_in_temp:
        args = [quiet, "build_ext", '--cython-c-in-temp']
    else:
        args = [quiet, "build_ext"]
    if force_rebuild:
        args.append("--force")
    if inplace and package_base_dir:
        args.extend(['--build-lib', package_base_dir])
        if ext.name == '__init__' or ext.name.endswith('.__init__'):
            # package => provide __path__ early
            if not hasattr(ext, 'cython_directives'):
                ext.cython_directives = {'set_initial_path' : 'SOURCEFILE'}
            elif 'set_initial_path' not in ext.cython_directives:
                ext.cython_directives['set_initial_path'] = 'SOURCEFILE'

    sargs = setup_args.copy()
    sargs.update({
        "script_name": None,
        "script_args": args + script_args,
    })
    # late import, in case setuptools replaced it
    from distutils.dist import Distribution
    dist = Distribution(sargs)
    if not dist.ext_modules:
        dist.ext_modules = []
    dist.ext_modules.append(ext)
    if HAS_CYTHON:
        dist.cmdclass = {'build_ext': build_ext}
    build = dist.get_command_obj('build')
    build.build_base = pyxbuild_dir

    cfgfiles = dist.find_config_files()
    dist.parse_config_files(cfgfiles)

    try:
        ok = dist.parse_command_line()
    except DistutilsArgError:
        raise

    if DEBUG:
        print("options (after parsing command line):")
        dist.dump_option_dicts()
    assert ok


    try:
        obj_build_ext = dist.get_command_obj("build_ext")
        dist.run_commands()
        so_path = obj_build_ext.get_outputs()[0]
        if obj_build_ext.inplace:
            # Python distutils get_outputs()[ returns a wrong so_path
            # when --inplace ; see https://bugs.python.org/issue5977
            # workaround:
            so_path = os.path.join(os.path.dirname(filename),
                                   os.path.basename(so_path))
        if reload_support:
            org_path = so_path
            timestamp = os.path.getmtime(org_path)
            global _reloads
            last_timestamp, last_path, count = _reloads.get(org_path, (None,None,0) )
            if last_timestamp == timestamp:
                so_path = last_path
            else:
                basename = os.path.basename(org_path)
                # Copy the module under a temporary name and then replace the file of
                # a free slot, so that other processes never load a partial copy.
                # Replacing the file (instead of overwriting it) also does not change
                # a copy that another process has mmapped, which would crash it (on
                # Linux).  On Windows, replacing a module that is loaded just fails.
                tmp_path = '%s.%d.tmp' % (os.path.join(obj_build_ext.build_lib, basename), os.getpid())
                shutil.copy2(org_path, tmp_path)
                try:
                    while count < 100:
                        count += 1
                        r_path = os.path.join(obj_build_ext.build_lib,
                                              basename + '.reload%s' % count)
                        try:
                            os.replace(tmp_path, r_path)
                        except OSError:
                            continue
                        so_path = r_path
                        break
                    else:
                        # used up all 100 slots
                        raise ImportError("reload count for %s reached maximum" % org_path)
                except BaseException:
                    try:
                        os.unlink(tmp_path)
                    except OSError:
                        pass
                    raise
                _reloads[org_path]=(timestamp, so_path, count)
        return so_path
    except KeyboardInterrupt:
        sys.exit(1)
    except (IOError, os.error):
        exc = sys.exc_info()[1]
        error = grok_environment_error(exc)

        if DEBUG:
            sys.stderr.write(error + "\n")
        raise


if __name__=="__main__":
    pyx_to_dll("dummy.pyx")
    from . import test
