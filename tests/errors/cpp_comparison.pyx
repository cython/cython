# mode: error
# tag: cpp

from libcpp.vector cimport vector

def vector_is_none(vector[int] iv):
    # TODO: this isn't strictly wrong, so it might be allowed as a 'feature' at some point
    if iv is None:
        pass


cdef extern from "foo.h" nogil:
    cdef cppclass Foo:
        bint operator==(Foo&)
    cdef cppclass Bar:
        bint operator==(object)

cdef void cpp_cascade(Foo a, Foo b) nogil:
    if a == b == a:
        pass

cdef bint operator_taking_object(Bar a, object o) nogil:
    return a == o


_ERRORS = """
8:10: Invalid types for 'is' (vector[int], Python object)
19:9: Cascading comparison not yet supported for cpp types.
"""
