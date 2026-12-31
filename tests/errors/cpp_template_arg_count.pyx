# mode: error
# tag: cpp
# ticket: 8209

cdef extern from *:
    T tmpl[T](T a, T b)


def call_template():
    tmpl[int](1)
    tmpl[int](1, 2, 3)


_ERRORS = """
10:13: Call with wrong number of arguments (expected 2, got 1)
11:13: Call with wrong number of arguments (expected 2, got 3)
"""
