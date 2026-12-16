# mode: run
# tag: openmp

# cython: test_fail_if_c_code_has = __pyx_parallel_exc_type

# A slice can only fail if its step is zero. If it can't be zero, slicing in a parallel section
# must not generate error handling, because each thread would then take the GIL at the start
# and at the end of the section.

cimport cython
from cython.parallel cimport parallel, prange

include "../buffers/mockbuffers.pxi"


cdef long total(int[:] view) noexcept nogil:
    cdef Py_ssize_t i
    cdef long result = 0
    with cython.boundscheck(False), cython.wraparound(False):
        for i in range(view.shape[0]):
            result += view[i]
    return result


def slice_no_step(int[:] view, int n):
    """
    >>> data = list(range(20))
    >>> slice_no_step(IntMockBuffer(None, data, (20,)), 25) == sum(
    ...     sum(data[i:i+5]) + sum(data[-i:]) + sum(data[:i]) for i in range(25))
    True
    """
    cdef int i
    cdef long result = 0
    for i in prange(n, nogil=True):
        result += total(view[i:i+5]) + total(view[-i:]) + total(view[:i])
    return result


def slice_literal_step(int[:] view, int n):
    """
    >>> data = list(range(20))
    >>> slice_literal_step(IntMockBuffer(None, data, (20,)), 25) == sum(
    ...     sum(data[i:i+5:2]) + sum(data[i::-1]) for i in range(25))
    True
    """
    cdef int i
    cdef long result = 0
    with nogil, parallel():
        for i in prange(n):
            result += total(view[i:i+5:2]) + total(view[i::-1])
    return result


def slice_2d(int[:, :] view, int n):
    """
    >>> slice_2d(IntMockBuffer(None, range(20), (4, 5)), 4) == sum(
    ...     sum(range(5 * i + 1, 5 * i + 4, 2)) for i in range(4))
    True
    """
    cdef int i
    cdef long result = 0
    with cython.boundscheck(False):
        for i in prange(n, nogil=True):
            result += total(view[i, 1:4:2])
    return result
