# cython: warn.unused=True, warn.unused_arg=True, warn.unused_result=True
# mode: error
# tag: werror

from cython.parallel cimport prange

def unused_variable():
    a = 1

def unused_cascade(arg):
    a, b = arg.split()
    return a

def unused_arg(arg):
    pass

def unused_result():
    r = 1 + 1
    r = 2
    return r

def unused_nested():
    def _unused_one():
        pass

def unused_class():
    class Unused:
        pass

# this should not generate warning
def used(x, y):
    x.y = 1
    y[0] = 1
    lambda x: x

def unused_and_unassigned():
    cdef object foo
    cdef int i

def unused_generic(*args, **kwargs):
    pass

def unused_in_closure(a,b,c):
    x = 1
    def inner():
        nonlocal c
        c = 1
        y = 2
        return a+b
    return inner()

def used_in_range_loops():
    cdef Py_ssize_t i, j = 0
    for i in range(10):
        j += i
    for i in range(1, 10):
        j += i
    for i in range(1, 10, 2):
        j += i
    for i in reversed(range(1, 10)):
        j += i
    for i in prange(1, 10, nogil=True):
        j += i
    for i in prange(1, 10, 2, nogil=True):
        j += i
    for i from 0 <= i < 10 by 2:
        j += i
    try:
        for i in range(1, 10):
            j += i
    except Exception:
        pass
    return j + sum([i for i in range(1, 10)])

def unused_in_range_loops():
    cdef Py_ssize_t i = 5, j = 0
    for i in range(1, 10):
        j += i
    for i in range(1, 10):
        pass
    for i in range(10):
        j += i
    return j


_ERRORS = """
8:4: Unused entry 'a'
11:7: Unused entry 'b'
14:15: Unused argument 'arg'
18:4: Unused result in 'r'
23:4: Unused entry '_unused_one'
27:4: Unused entry 'Unused'
37:16: Unused entry 'foo'
38:13: Unused entry 'i'
40:20: Unused argument 'args'
40:28: Unused argument 'kwargs'
43:26: Unused argument 'c'
43:26: Unused entry 'c'
44:4: Unused entry 'x'
48:8: Unused entry 'y'
76:4: Unused result in 'i'
79:8: Unused result in 'i'
"""
