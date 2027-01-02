# mode: run
# tag: memoryview, cdivision, array

cimport cython
from cpython.array cimport array  # make Cython aware of the array type

def div_memoryview(int[:] A):
    """
    >>> from array import array
    >>> x = array('i', [6])
    >>> div_memoryview(x)
    >>> x[0]
    3
    """
    with cython.cdivision(True):
        A[0] /= 2

def div_buffer(object[int, ndim=1] A):
    """
    >>> from array import array
    >>> x = array('i', [6])
    >>> div_buffer(x)
    >>> x[0]
    3
    """
    with cython.cdivision(True):
        A[0] /= 2


def floordiv_memoryview(double[:] A, double x):
    """
    >>> from array import array
    >>> x = array('d', [5.0, -5.0, 1.0])
    >>> floordiv_memoryview(x, 2.0)
    >>> list(x)
    [2.0, -3.0, 0.0]
    >>> floordiv_memoryview(x, 0.0)
    Traceback (most recent call last):
    ZeroDivisionError: float division
    >>> list(x)
    [2.0, -3.0, 0.0]
    """
    cdef Py_ssize_t i
    for i in range(A.shape[0]):
        A[i] //= x


def mod_memoryview(float[:] A, x):
    """
    >>> from array import array
    >>> x = array('f', [5.0, -5.0, 1.0])
    >>> mod_memoryview(x, 2)
    >>> list(x)
    [1.0, 1.0, 1.0]
    >>> mod_memoryview(x, 0)
    Traceback (most recent call last):
    ZeroDivisionError: float divmod()
    """
    cdef Py_ssize_t i
    for i in range(A.shape[0]):
        A[i] %= x


def floordiv_mod_nogil(double[:, ::1] A, double x, double y):
    """
    >>> from array import array
    >>> x = memoryview(array('d', [5.5, -5.5])).cast('B').cast('d', shape=[1, 2])
    >>> floordiv_mod_nogil(x, 2, 4)
    >>> x.tolist()
    [[2.0, 1.0]]
    >>> floordiv_mod_nogil(x, 2, 0)
    Traceback (most recent call last):
    ZeroDivisionError: float divmod()
    """
    with nogil:
        A[0, 0] //= x
        A[0, 1] //= x
        A[0, 1] %= y


def floordiv_mod_constant(double[:] A):
    """
    >>> from array import array
    >>> x = array('d', [-5.0, -5.0])
    >>> floordiv_mod_constant(x)
    >>> list(x)
    [-3.0, 1.0]
    """
    A[0] //= 2
    A[1] %= 2.0


cdef list calls = []

cdef int next_index() except -1:
    calls.append("index")
    return 0

cdef double next_value() except? -1:
    calls.append("value")
    return 2


def floordiv_evaluates_once(double[:] A):
    """
    >>> from array import array
    >>> x = array('d', [5.0])
    >>> floordiv_evaluates_once(x)
    ['index', 'value']
    >>> list(x)
    [2.0]
    """
    calls.clear()
    A[next_index()] //= next_value()
    return sorted(calls)


def floordiv_mod_buffer(object[double, ndim=1] A, double x):
    """
    >>> from array import array
    >>> x = array('d', [-5.0, -5.0])
    >>> floordiv_mod_buffer(x, 2)
    >>> list(x)
    [-3.0, 1.0]
    """
    A[0] //= x
    A[1] %= x


@cython.cdivision(True)
def floordiv_mod_cdivision(double[:] A, double x):
    """
    >>> from array import array
    >>> x = array('d', [-5.0, -5.0])
    >>> floordiv_mod_cdivision(x, 2)
    >>> list(x)
    [-3.0, -1.0]
    >>> floordiv_mod_cdivision(x, 0)
    """
    A[0] //= x
    A[1] %= x
