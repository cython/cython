# mode: error

cimport cython

cdef class Test:
    cdef __cinit__(self):
        pass

    cdef __len__(self):
        pass


cdef class FusedSpecialMethods:
    def __init__(self, cython.integral x):
        pass

    def __cinit__(self, cython.floating[:] x):
        pass


_ERRORS = u"""
6:4: Special methods must be declared with 'def', not 'cdef'
9:4: Special methods must be declared with 'def', not 'cdef'
14:4: Fused types not allowed in special methods of extension types
17:4: Fused types not allowed in special methods of extension types
"""
