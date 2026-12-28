#!/usr/bin/env python3
# mode: run
# tag: refcount, gh6466

__doc__=u"""
>>> t = RefCountInMeth()
>>> t.chk_meth()
True
>>> t.chk_nogil()
True
>>> t.chk_meth_if()
True
>>> t.chk_nogil_if()
True
"""

cimport cython
from cpython.ref cimport PyObject, Py_REFCNT

@cython.always_allow_keywords(False)
def get_refcount(obj):
    return Py_REFCNT(obj)

cdef class RefCountInMeth(object):
    cdef double value

    def __cinit__(self):
        self.value = 1.5

    cdef double c_get_value(self) nogil:
        return self.value

    cdef double c_get_value_if(self) nogil:
        cdef double v
        if 9>4:
            v = 2.3
        return self.value

    cdef int c_meth(self):
        cdef int v

        v = get_refcount(self)
        return v

    cdef int c_meth_if(self):
        cdef int v
        if 5>6:
            v = 7
        v = get_refcount(self)
        return v

    def chk_meth(self):
        cdef int a,b

        a = get_refcount(self)
        b = self.c_meth()
        return a==b

    def chk_meth_if(self):
        cdef int a,b

        a = get_refcount(self)
        b = self.c_meth_if()
        return a==b

    def chk_nogil(self):
        cdef double v
        v = self.c_get_value()
        return v==self.value

    def chk_nogil_if(self):
        cdef double v
        v = self.c_get_value_if()
        return v==self.value


cdef list events = []

cdef class Item:
    cdef Item child

    def __init__(self, child=None):
        self.child = child

    def __dealloc__(self):
        events.append("dealloc")

    cdef object drop_child(self):
        self.child = None

    cdef object call(self, Item parent, arg=None):
        global global_item
        global_item = None
        if parent is not None:
            parent.child = None
        events.append("end of call")

    def call_attribute(self):
        """
        >>> Item(Item()).call_attribute()
        ['end of call', 'dealloc']
        """
        events.clear()
        self.child.call(self)
        return events[:]

    def replace_in_argument(self):
        """
        >>> Item(Item()).replace_in_argument()
        ['end of call', 'dealloc']
        """
        events.clear()
        self.child.call(None, self.drop_child())
        return events[:]


cdef Item global_item = None

def call_global():
    """
    >>> call_global()
    ['end of call', 'dealloc']
    """
    global global_item
    global_item = Item()
    events.clear()
    global_item.call(None)
    return events[:]
