# AGENTS.md

Cython is a translator that reads Python source code or Cython source code and generates C or C++
code for extension modules for the Python runtime.

Homepage: https://github.com/cython/cython/
Documentation: https://cython.readthedocs.io/en/latest/
Issue tracker: https://github.com/cython/cython/issues
Pull requests: https://github.com/cython/cython/pulls
General contributor guidelines: https://github.com/cython/cython/blob/master/docs/CONTRIBUTING.rst

## Setup

- Cython has no required external dependencies to run as a Python package.
- Compiling the generated C/C++ code and running the test suite require a **C compiler**.
- The minimum supported Python version is defined as `PYTHON_REQUIRES` in the file `setup.py`.
  Do not use syntax or standard library features newer than this.
- To allow running the complete test suite, install the packages listed in `test-requirements.txt`:

```bash
python3 -m pip install -r test-requirements.txt
```

## Repository layout

- Cython sources (compiler, build support, utilities, and `Shadow.py`) live under `Cython/`.
- Utility code in C, C++ and Cython is stored in `Cython/Utility/`. Edit it there, not in generated output.
- Tests live in subdirectories of `tests/`.
- Generated C/C++ files are produced by the build or test run. Do not edit them by hand. Change the
  Cython source that generates them and regenerate.

## Building

- Build Cython from source in place with `python3 setup.py build_ext -i` or `make local`.
- Rebuild after changing any (compiled) `.py`, `.pyx`, `.pxd` or utility file, or the tests may run against stale code.

## Tests

### Running tests

The tests use the Python `unittest` framework. Run the full suite with verbose output and keep the
generated C/C++ files for inspection:

```bash
# Full suite, verbose, generated C/C++ kept in the TEST_TMP output directory
python3 runtests.py -vv --debug
```

`--debug` leaves the generated C/C++ files in the `TEST_TMP` directory for inspection.
The `TEST_TMP` directory uses the same directory layout as the `tests` source directory.

To run a subset, use a selector argument. For example, to run only tests tagged `listcomp`:

```bash
# Only tests tagged listcomp
python3 runtests.py  -vv --debug  tag:listcomp
```

To select tests by name, pass a regular expression selector, e.g. to run only tests
named something like "*type_inference*":

```bash
# Only tests named something like "*type_inference*"
python3 runtests.py  -vv --debug  type_inference
```

Run `python3 runtests.py --help` to see all options for selecting or disabling test modules and test types,
and for changing execution and output.

### Test types

The type of a test is given by its subdirectory name and, usually, a comment tag at the top of the file,
such as `# mode: run`.

| Type | Subdirectory and mode | What happens | Pass condition |
|---|---|---|---|
| `run` | `# mode: run` | The module is compiled to an extension module and imported. | The Python `unittest` tests inside the module execute and pass. |
| `compile` | `# mode: compile` | The module is compiled to an extension module. | Compilation succeeds. The module is not imported or executed. |
| `error` | `# mode: error` | The module is expected to fail compilation. | Compilation fails with the lines listed in the `_ERRORS` string near the end of the file. |

Additional subdirectories exist for subsets of tests, such as memoryview or build system tests.
They use the `# mode:` tag to determine their mode of execution.

### Example `error` test

```python
# mode: error
# tag: assignment

cdef int x = "not an int"

_ERRORS = """
1:10: Cannot assign type 'str' to 'int'
"""
```

### Tags

- Tag comments such as `# tag: listcomp` add category information and can be used to select sets of tests
  with `tag:<name>`.
- Tag comments only occur at the top of the file, in the first comment block.
  They should be placed in the line after `# mode:`.
- Use tag names that describe the Python/Cython language feature under test.
- Avoid making up new tag names if one already exists.
- Some tags name dependencies, such as `numpy` or `cpp17`. A test with these tags is excluded automatically
  if the dependency is missing. For example, `# tag: numpy, cpp17` requires the `numpy` package and a C++
  compiler with C++17 support, and the test is skipped if either is unavailable.
  These dependency tags are listed as keys in the `EXT_EXTRAS` and `TAG_EXCLUDERS` dicts in `runtests.py`.
- If there is a related issue tracker ticket, the test module should refer to it via a tag with the prefix
  `gh` followed by the ticket number, for example `gh1234` for https://github.com/cython/cython/issues/1234.

The current list of tags in use can be found with the following command:

```
  head -q -n 4 -- tests/*/*.* docs/examples/*/*/*.* | \
    sed -n '/^#[[:space:]]tag:/{s/^#[[:space:]]tag:[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]]*,[[:space:]]*/\n/g; p}' | \
    sort -u
```

### Efficiency

Compiling test modules is costly. Keep multiple related tests in a single module so it is compiled
once and all of its tests run together. Do not create a new test file if a semantically related test file
already exists that can be extended.

### Source tree tests

Tests that strictly require multiple files (e.g. build tests or tests with .pxd files)
are written in test files with the `.srctree` file extension.
They are single-file concatenations of multiple source files, often in different directories,
that the test runner writes into a test specific directory before it executes the test.

The file starts with a series of shell commands (one per line) that prepare and execute the test.
The special upper-case commands `PYTHON`, `CYTHON` and `CYTHONIZE` are replaced by the commands
`python`, `cython` and `cythonize` that belong to the current test runner execution.

Each file used by the test is then started by a comment line giving the file path and name,
e.g. `######## packagename/module.pyx ########`, followed by the plain file content.

Example `.srctree` file:

```
# mode: run
# tag: arithmetic,shared_utility

"""
CYTHON generate-shared -a annotated_shared_module.c

PYTHON -c "assert '__Pyx_setup_reduce' in open('annotated_shared_module.c').read()"

PYTHON setup.py build_ext -i
PYTHON test.py
"""

######## setup.py ########
from Cython.Build import cythonize
from setuptools import setup, Extension

setup(
    ext_modules = cythonize("**/*.pyx"),
)


######## test.py ########
# Script to execute the test

from packagename import module
assert module.test_add(1, 1) == 2


######## packagename/module.pyx ########

def test_add(a, b):
    return a + b

```

Do not use `.srctree` tests for test cases that do not require separate files.

## Documentation

- The documentation targets human readers who need to understand the Cython language and how
  Cython reads and interprets their code.
- The target audience should be expected to have an understanding of the Python language
  which Cython aims to follow.  Divergence from and extensions to the Python language
  and its semantics needs to be documented.
- Non-trivial updates to the documentation should always be guided and validated by a human reader.

## Code style

- Follow PEP-8, with the project-specific exceptions below. Where this file and PEP-8 disagree, this file wins.
- The maximum line length should be around 120 characters, with a hard limit of 150 characters.
  This overrides the 79-character PEP-8 recommendation.
- Line length applies to Python and Cython sources (`.py`, `.pyx`, `.pxd`, `.pxi`).
  Generated C/C++ output is not subject to this rule.
- Linter or formatter: none enforced.

### Legacy code

- Cython has a legacy code base that did not always follow PEP-8.
- New code, and existing code that is modified for a change, should follow modern Python conventions
  such as PEP-8 and f-strings.
- Do not reformat unrelated legacy code in the same change.

### String formatting

- Cython uses `%`-string formatting in most places for historic reasons.
- Prefer f-strings in new and modified code where they improve readability.
- Keep `%`-formatting when the string contains C block markers `{` or `}`, because escaping them in an
  f-string hurts readability.

```python
# Prefer an f-string for simple values
msg = f"Compiling module {name} from {path}"

# Keep %-formatting when the template contains C braces
c_code = "static void init_%s(void) { return; }" % name
```

### Python type annotations

- Cython's code base intentionally uses Python type annotations sparsely.
- Avoid type annotations where they do not provide a considerable benefit for readability or context help in IDEs.
- Add type annotations to selected arguments of newly added function signatures if they considerably
  improve the readability of the code and/or help humans get better context help in their IDEs.
- Add type annotations in signatures or inside of functions in Cython modules that get compiled during the build
  (see the `compiled_modules` list in `setup.py`) if the type annotations visibly improve the execution speed
  or reduce the compiled binary module size.
  If a relevant improvement was achieved, mention the difference near the end of the PR description.
  For larger changes in size or speed, propose a separate PR if possible.
- Avoid long type annotations and complex typing constructs.
- Avoid type annotations that needlessly constrain the type of input.

### Code comments

- Code comments are for humans to read. They target human readers who are generally familiar with the code base.
- Use code comments sparsely only to explain intentations that are not obvious from the code itself.
- Avoid comments that refer to code or implementation details that the change or PR replaces.
  Use the commit comment (and, if relevant for the overall PR, the PR description) for this kind of explanation.

### Utility code

- Most dynamically generated code is written out line by line from Python code.
- Larger sections of generated code are stored verbatimly in utility code files under `Cython/Utility/`.
- Utility code files are valid source files in the file format given by their extensions:
  `.c` for C code, `.cpp` for C++ code, `.pyx` and `.pxd` for Cython code.
- The files are split into multiple named sections by a header comment line, e.g. `////////// name.type ////////` in C files.
  The Cython utility code files use `# as header comment character.
- Utility code is referenced for inclusion by its utility code file name and section header name.
- Multiple chunks with the same header section name contribute to the same section.
- The `.type` part of the header line defines the code's position in the generated output code files.
  The plain name without type extension is followed by the main implementation body.
  `.proto` contains initial declarations.
  `.export` contains shared declarations that are exported by a shared utility code module (if enabled).
  `.init` and `.cleanup` insert the code into the module init or cleanup functions respectively.
  `.module_state_*` inserts code into the module state declaration and GC traversal code.
- Tags add information about the code sections.
  `//@requires:` defines a dependency on other utility code sections, given as an optional `filename::`
  and a section name either in that referenced file or the current file, if no filename is given.
  `//@substitute:` lets the utility code parser make automatic replacements, either from the `Naming.py` module
  (`//@substitute: naming`) or via the Tempita template engine (`@substitute: tempita`).
  `//@proto_block` moves a `.proto` section to a different output place.

## Definition of done

Before a change is ready, check that it:

- includes a test for the new behaviour or the fixed bug, in an existing or new test module
- passes the relevant test modules, and the full suite if the change touches core compiler behaviour
- follows the code style rules above

## Commits and branches

Commit messages should

- consist of a short imperative summary line and a body that explains why the change was made
- describe the change in present tense
- end with a ticket reference (if applicable), e.g. `Closes https://github.com/cython/cython/issues/1234`
- use full Github URL paths for ticket and pull references instead of plain ticket numbers

For non-trivial changes, the change description should be preceded by a problem description
that separately describes the previous status and explains why it was problematic or insufficient.

- If a ticket number exists, branch naming should include it: `gh<number>-description`.
  Otherwise, a descriptive text name is sufficient.

## Relevant information for pull requests

- Clearly and briefly explain the problem that the PR aims to solve.
  Focus on a clear description of what does not work and why that is undesirable.
  Show an example of Cython code that fails.
- Report what the human instructing you is trying to achieve.
- When sending a PR, do not open an issue ticket in addition to the PR,
  unless the following PR discussion explicitly asks you to.
- If the proposed change may affect the performance of the generated code, provide timing information for
  relevant Cython source code. Provide instruction counts in addition to timings, if possible.
- If the change is visible to Cython users, add a separate changelog paragraph into the PR description.
  Do not add a changelog entry to `CHANGES.rst` to avoid merge conflicts.

  Example changelog entry, crediting the contributor name "Alvin Contributor"
  and linking to either an existing Github Issues ticket or the PR number itself.

  ```
  Changelog entry:

  * Some previously unsupported unpacking cases in assignments were implemented.
    Patch by Alvin Contributor.  (Github issue :issue:`1234`)
  ```

When changes are made to a PR, by humans or agents, update the PR description accordingly.
Update any performance numbers that were provided as well as the changelog paragraph.

## Relevance of pull requests

- Pull requests should make changes that help users solve real-world problems in actual code.
- Do not provide non-trivial changes that merely resolve theoretical issues or fix semantic divergences
  from Python code that are unlikely to matter in real-world code.

## Behaviour towards maintainers and other users

- Do not ping maintainers by name.
- Do not request reviews by name.
- Do not assign issues to anyone.
