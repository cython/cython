# mode: error

cdef struct Spam

cdef extern int spam(void)           # function argument cannot be void
cdef extern int grail(int i, void v) # function argument cannot be void
cdef int tomato(Spam s):             # incomplete type
    pass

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

_ERRORS = """
5:21: Use spam() rather than spam(void) to declare a function with no arguments.
6:29: Use spam() rather than spam(void) to declare a function with no arguments.
7:16: Argument type 'Spam' is incomplete
10:27: Missing argument name
13:7: Cannot convert 'void (<error>) except *' to Python object
15:33: Missing argument name
18:25: Missing argument name
21:29: Missing argument name
24:25: Missing argument name
27:23: Missing argument name
27:28: Missing argument name
30:0: undeclared name not builtin:
30:34: Missing argument name
30:34: Missing argument name
"""
