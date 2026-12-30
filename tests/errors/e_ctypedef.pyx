# mode: error

cdef struct Foo

ctypedef struct Foo:
    int i

ctypedef struct Blarg:
    char c

cdef struct Blarg

cdef Foo f
cdef Blarg b

ctypedef void (broken*)(object)
ctypedef void ()(object)
ctypedef public void (int)(int)
ctypedef api void (int)(int)
ctypedef int (foo)

cdef extern from *:
    ctypedef void (broken_ext*)(object)

_ERRORS = u"""
5:0: 'Foo' previously declared using 'cdef'
11:0: 'Blarg' previously declared using 'ctypedef'

16:14: Function cannot return a function
16:15: 'broken' is not a type identifier
16:23: Missing name in declaration.
17:14: Function cannot return a function
17:16: Missing name in declaration.
18:21: Function cannot return a function
18:26: Missing name in declaration.
19:18: Function cannot return a function
19:23: Missing name in declaration.
20:13: Missing name in declaration.
23:18: Function cannot return a function
23:19: 'broken_ext' is not a type identifier
23:31: Missing name in declaration.
"""
