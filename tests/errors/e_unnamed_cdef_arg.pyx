# mode: error
# ticket: 3254

cdef void callback_memview(int[:]):
    pass

func = callback_memview

cdef void callback_const_memview(const int[:]):
    pass

cdef void callback_array(int[5]):
    pass

cdef void callback_const_int(const int):
    pass

cdef void callback_tuple((int, int)):
    pass

cdef void callback_ptr(int *):
    pass

cpdef void callback_cpdef_memview(int[:]):
    pass

_ERRORS = u"""
4:27: Missing argument name
7:7: Cannot convert 'void (<error>) except *' to Python object
9:33: Missing argument name
12:25: Missing argument name
15:29: Missing argument name
18:25: Missing argument name
21:23: Missing argument name
21:28: Missing argument name
24:0: undeclared name not builtin:
24:34: Missing argument name
24:34: Missing argument name
"""
