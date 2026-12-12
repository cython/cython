# mode: error
# ticket: gh6954

from cython.parallel cimport prange

def del_item_without_gil(bytearray ba):
    with nogil:
        del ba[0]


cdef void del_item_in_nogil_function(bytearray ba) noexcept nogil:
    del ba[0]


cdef class HasBytearray:
    cdef bytearray ba

    def del_attribute_item_without_gil(self):
        with nogil:
            del self.ba[0]


def del_item_in_prange(bytearray ba, int n):
    cdef int i
    for i in prange(n, nogil=True):
        del ba[0]


def allowed_with_gil(bytearray ba):
    del ba[0]
    with nogil:
        ba[0] = 1  # replacing an item does not resize the bytearray
        with gil:
            del ba[0]


_ERRORS = u"""
8:8: Deleting Python object not allowed without gil
12:4: Deleting Python object not allowed without gil
20:12: Deleting Python object not allowed without gil
26:8: Deleting Python object not allowed without gil
"""
