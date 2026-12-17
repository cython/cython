cimport cython
from cython cimport typeof
from libc.stdint cimport PTRDIFF_MAX

def test(ptrdiff_t i):
    """
    >>> int(test(0))
    0
    >>> int(test(1))
    1
    >>> int(test(2))
    2
    >>> int(test(-1))
    -1
    >>> int(test(-2))
    -2
    >>> int(test((1<<31)-1))
    2147483647
    """
    return i

cdef class A:
    """
    >>> try: test(1<<200)
    ... except (OverflowError, TypeError): print("ERROR")
    ERROR

    >>> a = A(1,2)
    >>> a.a == 1
    True
    >>> a.b == 2
    True
    >>> print(a.foo(5))
    5
    >>> try: a.foo(1<<200)
    ... except (OverflowError, TypeError): print("ERROR")
    ERROR
    """
    cdef public ptrdiff_t a
    cdef readonly ptrdiff_t b

    def __init__(self, ptrdiff_t a, object b):
        self.a = a
        self.b = b

    cpdef ptrdiff_t foo(self, ptrdiff_t x):
        cdef object o = x
        return o

def test_types():
    """
    >>> test_types()
    """
    cdef int a = 1, b = 2
    assert typeof(&a - &b) == "ptrdiff_t", typeof(&a - &b)
    assert typeof((&a - &b) + 1) == "ptrdiff_t", typeof((&a - &b) + 1)
    assert typeof(&a + (&b - &a)) == "int *", typeof(&a + (&b - &a))


@cython.overflowcheck(True)
def test_ptr_sub_overflowcheck(const int[::1] view, ptrdiff_t offset=0):
    """
    >>> from array import array
    >>> a = array('i', range(5))
    >>> test_ptr_sub_overflowcheck(a)
    (3, -3, 3, -3, 3)
    >>> test_ptr_sub_overflowcheck(a, 2)
    (5, -1, 5, -1, 5)
    >>> test_ptr_sub_overflowcheck_max(a)  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    ...
    OverflowError: value too large
    """
    cdef int arr[5]
    cdef const int *p1 = &view[1]
    cdef const int *p2 = &view[4]
    cdef int *ap2 = &arr[3]
    return (
        (p2 - p1) + offset,
        (p1 - p2) + offset,
        (ap2 - arr) + offset,
        (arr - ap2) + offset,
        (&view[4] - &view[1]) + offset,
    )


@cython.overflowcheck(True)
@cython.overflowcheck.fold(False)
def test_ptr_sub_overflowcheck_nofold(const int[::1] view, ptrdiff_t offset=0):
    """
    >>> from array import array
    >>> a = array('i', range(5))
    >>> test_ptr_sub_overflowcheck_nofold(a, 2)
    5
    >>> test_ptr_sub_overflowcheck_max_nofold(a)  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    ...
    OverflowError: value too large
    """
    cdef const int *p1 = &view[1]
    cdef const int *p2 = &view[4]
    return (p2 - p1) + offset


def test_ptr_sub_overflowcheck_max(const int[::1] view):
    cdef ptrdiff_t max_ptrdiff = <ptrdiff_t>PTRDIFF_MAX
    return test_ptr_sub_overflowcheck(view, max_ptrdiff)


def test_ptr_sub_overflowcheck_max_nofold(const int[::1] view):
    cdef ptrdiff_t max_ptrdiff = <ptrdiff_t>PTRDIFF_MAX
    return test_ptr_sub_overflowcheck_nofold(view, max_ptrdiff)
