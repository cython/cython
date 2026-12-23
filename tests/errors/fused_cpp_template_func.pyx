# mode: error
# tag: cpp

cimport cython
from cython.operator cimport typeid

cdef extern from *:
    T identity[T](T)

def not_fused(int x):
    return identity[cython.integral](x)

cdef cython.floating other_fused_type(cython.floating x):
    identity[cython.integral](1)
    typeid(cython.integral)
    return x


_ERRORS = """
11:19: Invalid use of fused types, type cannot be specialized
11:26: Type is not specific
11:36: Type is not specialized
11:37: Cannot coerce to a type that is not specialized
14:19: Type cannot be specialized since it is not a fused argument to this function
14:19: Type cannot be specialized since it is not a fused argument to this function
15:17: Type cannot be specialized since it is not a fused argument to this function
15:17: Type cannot be specialized since it is not a fused argument to this function
"""
