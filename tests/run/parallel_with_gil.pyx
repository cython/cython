# mode: run
# tag: warnings, threads

# Without freethreading_compatible this test will generate warnings to let us know
# that parallel+GIL won't work well.
# cython: freethreading_compatible=True

include "sequential_parallel_with_gil.pyx"

_WARNINGS = """
"""
