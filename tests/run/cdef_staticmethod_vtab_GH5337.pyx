# mode: run
# tag: cdef, staticmethod

cdef extern from "Python.h":
    ctypedef struct PyFloatObject:
        pass

from cython cimport final

@final
cdef class FinalEmpty(float):
    pass

@final
cdef class FinalWithStatic(float):
    @staticmethod
    cdef int helper(int x):
        return x + 1

cdef class BaseWithStatic(float):
    @staticmethod
    cdef int base_helper(int x):
        return x + 2

cdef class SubWithStatic(BaseWithStatic):
    @staticmethod
    cdef int sub_helper(int x):
        return x + 3

cdef class SubWithMethod(BaseWithStatic):
    cdef int inst_method(self):
        return 10

cdef class GrandSubWithMethod(SubWithMethod):
    cdef int inst_method(self):
        return 20

def test_sizes():
    """
    >>> test_sizes()
    True
    """
    assert sizeof(FinalEmpty) == sizeof(PyFloatObject)
    assert sizeof(FinalWithStatic) == sizeof(PyFloatObject), (sizeof(FinalWithStatic), sizeof(PyFloatObject))
    assert sizeof(BaseWithStatic) == sizeof(PyFloatObject), (sizeof(BaseWithStatic), sizeof(PyFloatObject))
    assert sizeof(SubWithStatic) == sizeof(PyFloatObject), (sizeof(SubWithStatic), sizeof(PyFloatObject))
    assert sizeof(SubWithMethod) > sizeof(PyFloatObject)
    assert sizeof(GrandSubWithMethod) == sizeof(SubWithMethod)
    return True

def test_calls():
    """
    >>> test_calls()
    (42, 42, 43, 10, 20, 42, 42)
    """
    cdef SubWithMethod s = SubWithMethod()
    cdef SubWithMethod g = GrandSubWithMethod()
    return (
        FinalWithStatic.helper(41),
        BaseWithStatic.base_helper(40),
        SubWithStatic.sub_helper(40),
        s.inst_method(),
        g.inst_method(),
        SubWithMethod.base_helper(40),
        GrandSubWithMethod.base_helper(40),
    )

def test_instance_static_attr():
    """
    >>> test_instance_static_attr()
    True
    """
    cdef BaseWithStatic b = BaseWithStatic()
    cdef SubWithMethod s = SubWithMethod()
    assert b.base_helper is not None
    assert s.base_helper is not None
    return True
