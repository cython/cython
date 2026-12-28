# mode: error

cdef struct Spam

cdef extern int spam(void)           # function argument cannot be void
cdef extern int grail(int i, void v) # function argument cannot be void
cdef int tomato(Spam s):             # incomplete type
    pass

cdef void no_arg_name_memview(int[:]):
    pass

cdef void no_arg_name_const_memview(const int[:]):
    pass

cdef void no_arg_name_array(int[5]):
    pass

cdef void no_arg_name_const_int(const int):
    pass

cdef void no_arg_name_tuple((int, int)):
    pass

cdef void no_arg_name_ptr(int *):
    pass

cpdef void no_arg_name_cpdef_memview(int[:]):
    pass

_ERRORS = """
5:21: Use spam() rather than spam(void) to declare a function with no arguments.
6:29: Use spam() rather than spam(void) to declare a function with no arguments.
7:16: Argument type 'Spam' is incomplete
10:30: Missing argument name
13:36: Missing argument name
16:28: Missing argument name
19:32: Missing argument name
22:28: Missing argument name
25:26: Missing argument name
25:31: Missing argument name
28:0: undeclared name not builtin:
28:37: Missing argument name
28:37: Missing argument name
"""
