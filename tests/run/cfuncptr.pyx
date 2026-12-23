# mode: run


cdef int grail():
    cdef int (*spam)()
    spam = &grail
    spam = grail
    assert spam is grail
    assert spam == grail
    assert spam == &grail


ctypedef int funcptr_t()

cdef funcptr_t* get_grail():
    return &grail


def test_assignments():
    """
    >>> test_assignments()
    """
    grail()


def test_return_value():
    """
    >>> test_return_value()
    True
    """
    g = get_grail()
    return g == &grail


def call_cfuncptr():
    """
    >>> call_cfuncptr()
    """
    cdef int (*spam)()
    spam = grail
    spam()

cdef int exceptminus2(int bad) except -2:
    if bad:
        raise RuntimeError
    else:
        return 0

def call_exceptminus2_through_exceptstar_pointer(bad):
    """
    >>> call_exceptminus2_through_exceptstar_pointer(True)
    Traceback (most recent call last):
    ...
    RuntimeError
    >>> call_exceptminus2_through_exceptstar_pointer(False)
    0
    """
    cdef int (*fptr)(int) except *  # GH4770 - should not be treated as except? -1
    fptr = exceptminus2
    return fptr(bad)

def call_exceptminus2_through_exceptmaybeminus2_pointer(bad):
    """
    >>> call_exceptminus2_through_exceptmaybeminus2_pointer(True)
    Traceback (most recent call last):
    ...
    RuntimeError
    >>> call_exceptminus2_through_exceptmaybeminus2_pointer(False)
    0
    """
    cdef int (*fptr)(int) except ?-2  # exceptions should be compatible
    fptr = exceptminus2
    return fptr(bad)

cdef int noexcept_func():  # noexcept
    return 0

def call_noexcept_func_except_star():
    """
    >>> call_noexcept_func_except_star()
    0
    """
    cdef int (*fptr)() except *
    fptr = noexcept_func  # exception specifications are compatible
    return fptr()

def call_noexcept_func_except_check():
    """
    >>> call_noexcept_func_except_check()
    0
    """
    cdef int (*fptr)() except ?-1
    fptr = noexcept_func  # exception specifications are compatible
    return fptr()


cimport cython
from cython.operator cimport dereference
cimport libc.math

cdef extern from *:
    """
    static int _cfuncptr_add1(int x) { return x + 1; }
    typedef int (*_cfuncptr_cb_t)(int);
    static int _cfuncptr_call_cb(_cfuncptr_cb_t f, int x) { return f(x); }
    """
    int _cfuncptr_add1(int x)
    ctypedef int (*_cfuncptr_cb_t)(int)
    int _cfuncptr_call_cb(_cfuncptr_cb_t f, int x)

cdef struct _FuncHolder:
    int (*cb)(int) noexcept

def test_infer_addressof_cfunc():
    """
    >>> test_infer_addressof_cfunc()
    (4, 4, 4, 4, 4, 4, 2.5)
    """
    p1 = &_cfuncptr_add1
    r1 = _cfuncptr_call_cb(p1, 3)

    p2 = &(_cfuncptr_add1)
    r2 = _cfuncptr_call_cb(p2, 3)

    p3 = cython.address(_cfuncptr_add1)
    r3 = _cfuncptr_call_cb(p3, 3)

    p4 = &dereference(&_cfuncptr_add1)
    r4 = _cfuncptr_call_cb(p4, 3)

    f = &noexcept_func
    p5 = &f
    assert p5[0]() == 0
    assert dereference(p5[0])() == 0

    cdef _FuncHolder h
    h.cb = &_cfuncptr_add1
    p6 = &h.cb
    r5 = p6[0](3)
    p7 = &dereference(h.cb)
    r6 = _cfuncptr_call_cb(p7, 3)

    p8 = &libc.math.fabs
    r7 = p8(-2.5)

    return (r1, r2, r3, r4, r5, r6, r7)


def test_infer_addressof_local_cfunc():
    """
    >>> test_infer_addressof_local_cfunc()
    (0, 0, 0)
    """
    f = &exceptminus2
    pp = &f
    return (f(0), pp[0](0), dereference(pp[0])(0))
