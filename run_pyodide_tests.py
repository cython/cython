from argparse import ArgumentParser
import os
from pathlib import Path
import subprocess
import sys

EXCLUSION_ARGS = [
    "--no-end-to-end", "--no-unit", "--no-doctest",
    # Threads don't work at all. And we can't add tags to bugs files
    "-x", "tag:threads"
]

def print_stderr(*args, **kwds):
    print(*args, **kwds, file=sys.stderr)

def run_compilation_step(runtests_args):
    import pyodide_build.build_env as pyodide_build_env
    import pyodide_build.pypabuild as pyodide_pypabuild
    from distutils.sysconfig import get_config_var

    # STEP 1:
    # First we build all the tests for Pyodide using our regular Python
    print_stderr()
    print_stderr("--------------------")
    print_stderr("Building for pyodide")
    print_stderr("--------------------")
    print_stderr()

    pyodide_build_env.ensure_emscripten()
    pyodide_env = pyodide_pypabuild.get_build_env(
        os.environ,
        pkgname="dummy_pkg",
        cflags="",
        cxxflags="",
        ldflags="",
        target_install_dir="dummy_install_dir",
        exports="").__enter__()
    # BUILD_ENV_SCRIPTS_DIR is hopefully unused by our tests but checked by
    # the pyodide compiler wrapper.
    pyodide_env.setdefault('BUILD_ENV_SCRIPTS_DIR', '')
    result = subprocess.run(
        [
            sys.executable,
            os.path.join(os.path.split(__file__)[0], "runtests.py"),
            *runtests_args,
            "--stages", "cython", "c",
            *EXCLUSION_ARGS,
            # We need to leave the compiled files for the second call in Pyodide-proper
            "--no-cleanup", "--no-cleanup-sharedlib"
        ],
        env=pyodide_env
    )
    if result.returncode:
        exit(result.returncode)

def _serialize_runtests_args(runtests_args):
    # Remove -j - pyodide doesn't parallelize
    while True:
        try:
            j_index = runtests_args.index('-j')
        except ValueError:
            break
        else:
            del runtests_args[j_index:j_index+2]
    return [arg for arg in runtests_args if not arg.startswith('-j')]


def _run_in_pyodide_python(venv_path, args):
    # Activates the virtual environment and then runs a Python command
    if sys.platform == "win32":
        # Untested placeholder (but something similar should work)
        script_args = [os.path.join("Tools", "pyodide_runners", "run_windows.ps1")]
    else:
        script_args = ["sh", os.path.join("Tools", "pyodide_runners", "run_unix.sh")]

    result = subprocess.run(
        [
            *script_args,
            venv_path,
            *args,
        ]
    )
    if result.returncode:
        exit(result.returncode)


def set_up_pyodide_venv(runtests_args):
    # Step 2:
    # We set up pyodide
    print_stderr()
    print_stderr("---------------------")
    print_stderr("Creating pyodide venv")
    print_stderr("---------------------")
    print_stderr()
    work_dir = "TEST_TMP"
    try:
        work_dir_index = runtests_args.index('--work-dir')
    except ValueError:
        for arg in runtests_args:
            if arg.startswith("--work-dir="):
                work_dir = arg.split("=", 1)[1]
                break
    else:
        work_dir = runtests_args[work_dir_index+1]       

    env_path = os.path.join(work_dir, ".pyodide_venv")
    result = subprocess.run(
        ["pyodide", "venv", env_path]
    )
    if result.returncode:
        exit(result.returncode)

    pip_args = ["-m", "pip", "install", "setuptools"]
    try:
        import numpy
    except ImportError:
        pass
    else:
        pip_args.append(f"numpy=={numpy.__version__}")
    _run_in_pyodide_python(env_path, pip_args)
    return env_path

def run_run_step(runtests_args, run_venv):
    if run_venv is None:
        run_venv = set_up_pyodide_venv(runtests_args)
    print_stderr(f"pyodide_venv path: {run_venv}")

    # Step 3:
    # We run all the tests on the Pyodide Python (which is a
    # wrapper around "invoke node.js and call pyodide").
    print_stderr()
    print_stderr("------------------------")
    print_stderr("Running tests in pyodide")
    print_stderr("------------------------")
    print_stderr()
    runtests_args = _serialize_runtests_args(runtests_args)

    _run_in_pyodide_python(
        run_venv,
        [
            os.path.join(os.path.split(__file__)[0], "runtests.py"),
            *runtests_args,
            "--stages", "run",
            *EXCLUSION_ARGS,
            # Can't create time stamper thread
            "--no-capture",
        ]
    )


def filter_args(args):
    this_file = os.path.split(__file__)[-1]
    runtests_args = [
        arg for arg in args
        if not (arg.startswith("--pyodide-tests-")
        or this_file in arg)
    ]
    pyodide_tests_args = [
        arg for arg in args
        if arg.startswith("--pyodide-tests-") or arg in ['--help', '-h']
    ]
    return pyodide_tests_args, runtests_args

def main():
    parser = ArgumentParser(usage="usage: %(prog)s [pyodide-specific-options] [other-arguments-passed-directly-to-runtests]")
    parser.add_argument("--pyodide-tests-compilation-only", dest='compilation_only', action='store_true')
    parser.add_argument("--pyodide-tests-run-only", dest='run_only', action='store_true')
    parser.add_argument(
        "--pyodide-tests-run-venv", dest='run_venv',
        action='store', default=None,
        help="Path to a pyodide venv (if unspecified, one is created for the tests)"
    )

    pyodide_tests_args, runtests_args = filter_args(sys.argv)

    options = parser.parse_args(pyodide_tests_args)
    
    if not options.run_only:
        run_compilation_step(runtests_args)
    if not options.compilation_only:
        run_run_step(runtests_args, options.run_venv)

if __name__ == "__main__":
    main()