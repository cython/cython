# mode: error
# ticket: 3498

ctypedef void (broken*)(object)
ctypedef void ()(object)
ctypedef public void (int)(int)
ctypedef api void (int)(int)
ctypedef int (foo)
cdef extern from *:
    ctypedef void (broken_ext*)(object)


_ERRORS = u"""
4:14: Function cannot return a function
4:15: 'broken' is not a type identifier
4:23: Missing name in declaration.
5:14: Function cannot return a function
5:16: Missing name in declaration.
6:21: Function cannot return a function
6:26: Missing name in declaration.
7:18: Function cannot return a function
7:23: Missing name in declaration.
8:13: Missing name in declaration.
10:18: Function cannot return a function
10:19: 'broken_ext' is not a type identifier
10:31: Missing name in declaration.
"""
