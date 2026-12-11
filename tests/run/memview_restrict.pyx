# mode: run
# tag: memoryview, restrict, warnings
# cython: test_assert_c_code_has = char \*CYTHON_RESTRICT __pyx_dp_v_saxpy_y
# cython: test_assert_c_code_has = char \*CYTHON_RESTRICT __pyx_dp_v_saxpy_x
# cython: test_assert_c_code_has = CYTHON_UNUSED char \*CYTHON_RESTRICT __pyx_dp_v_unused
# cython: test_assert_c_code_has = \(double const  \*\) __pyx_dp_v_saxpy_x
# cython: test_assert_c_code_has = static CYTHON_FORCE_INLINE void __pyx_ri_f_16memview_restrict_saxpy\(
# cython: test_assert_c_code_has = char \*CYTHON_RESTRICT __pyx_dp_v_va_arr;
# cython: test_assert_c_code_has = __pyx_dp_v_va_arr = __pyx_v_va_arr.data;

cimport cython

from array import array


cdef void saxpy(const double[::1] restrict saxpy_x, double[::1] restrict saxpy_y, double alpha):
    cdef Py_ssize_t i
    for i in range(saxpy_y.shape[0]):
        saxpy_y[i] = alpha * saxpy_x[i] + saxpy_y[i]


def test_saxpy():
    """
    >>> test_saxpy()
    [3.0, 5.0, 7.0]
    """
    x = array('d', [1.0, 2.0, 3.0])
    y = array('d', [1.0, 1.0, 1.0])
    saxpy(x, y, 2.0)
    return list(y)


def def_function(double[:, :] restrict m, int restrict):  # warning: restrict is ignored
    """
    'restrict' can still be used as an argument name.

    >>> import array
    >>> data = array.array('d', range(6))
    >>> def_function(memoryview(data).cast('B').cast('d', (2, 3)), 10)
    14.0
    """
    return m[1, 1] + restrict


def def_function_star_args(double[::1] restrict a, *args, **kwargs):  # warning: restrict is ignored
    """
    >>> def_function_star_args(array('d', [1.0, 2.0]), 1, 2, x=3)
    (2.0, 2, 1)
    """
    return a[1], len(args), len(kwargs)

cdef void unused_variable(
        const double[::1] restrict x, double[::1] restrict y, double[::1] restrict unused, double alpha):
    cdef Py_ssize_t i
    for i in range(y.shape[0]):
        y[i] = alpha * x[i] + y[i]

def test_unused_variable():
    """
    >>> test_unused_variable()
    [3.0, 5.0, 7.0]
    """
    x = array('d', [1.0, 2.0, 3.0])
    y = array('d', [1.0, 1.0, 1.0])
    unused = array('d', [3.0, 3.0, 3.0])
    unused_variable(x, y, unused, 2.0)
    return list(y)

def plain_and_restrict(double[::1] plain_arg, double[::1] restrict r):  # warning: restrict is ignored
    """
    >>> plain_and_restrict(array('d', [1.0]), array('d', [2.0]))
    3.0
    """
    return plain_arg[0] + r[0]

cdef cdef_plain_and_restrict(double[::1] plain_arg, double[::1] restrict r):
    return plain_arg[0] + r[0]

def test_cdef_plain_and_restrict():
    """
    >>> test_cdef_plain_and_restrict()
    3.0
    """
    return cdef_plain_and_restrict(array('d', [1.0]), array('d', [2.0]))

cdef int strided_2d(double[:, :] restrict a, double[:, :] restrict b) except -1:
    cdef Py_ssize_t i, j
    for i in range(a.shape[0]):
        for j in range(a.shape[1]):
            b[i, j] = a[i, j] * 2
    return 0


def test_strided_2d():
    """
    >>> test_strided_2d()
    [0.0, 2.0, 4.0, 6.0]
    """
    a = array('d', [0.0, 1.0, 2.0, 3.0])
    b = array('d', [0.0] * 4)
    strided_2d(memoryview(a).cast('B').cast('d', (2, 2)), memoryview(b).cast('B').cast('d', (2, 2)))
    return list(b)


cdef double recursive_sum(double[::1] restrict a, Py_ssize_t n):
    if n == 0:
        return 0
    return a[n - 1] + recursive_sum(a, n - 1)


def test_recursion():
    """
    >>> test_recursion()
    10.0
    """
    a = array('d', [1.0, 2.0, 3.0, 4.0])
    return recursive_sum(a, 4)


cdef reassigned(double[::1] restrict a, double[::1] b):  # warning: restrict is ignored
    first = a[0]
    a = b
    return first, a[0]

def test_reassigned():
    """
    Reassigned arguments are not hoisted, their data pointer changes.

    >>> test_reassigned()
    (1.0, 5.0)
    """
    return reassigned(array('d', [1.0]), array('d', [5.0]))

cdef closure(double[::1] restrict a):   # warning: restrict is ignored

    def inner():
        return a[0] + a[1]
    return inner()

def test_closure():
    """
    Arguments used in closures are not hoisted.

    >>> test_closure()
    3.0
    """
    return closure(array('d', [1.0, 2.0]))

cdef slicing(double[::1] restrict a):
    cdef double[::1] s = a[1:]
    return s[0], list(s)

def test_slicing():
    """
    >>> test_slicing()
    (2.0, [2.0, 3.0])
    """
    return slicing(array('d', [1.0, 2.0, 3.0]))

cdef double opt_args(double[::1] restrict a, double scale=2.0) except? -1:
    if a.shape[0] == 0:
        raise ValueError("empty")
    return a[0] * scale


def test_opt_args(values=(1.0,)):
    """
    >>> test_opt_args()
    (2.0, 3.0)
    >>> test_opt_args(())
    Traceback (most recent call last):
    ValueError: empty
    """
    a = array('d', values)
    return opt_args(a), opt_args(a, 3.0)


cdef double varargs_sum(double[::1] restrict va_arr, int n, ...):
    # The body of a varargs function cannot be moved into a separate inline function,
    # so the restrict data pointer is declared as a local variable instead.
    cdef double s = 0
    cdef Py_ssize_t i
    for i in range(n):
        s += va_arr[i]
    return s


def test_varargs():
    """
    >>> test_varargs()
    (3.0, 6.0)
    """
    a = array('d', [1.0, 2.0, 3.0])
    cdef int extra = 5
    return varargs_sum(a, 2), varargs_sum(a, 3, extra)


cpdef double cpdef_function(double[::1] restrict a, double[::1] restrict b):
    """
    >>> cpdef_function(array('d', [1.0]), array('d', [2.0]))
    3.0
    """
    return a[0] + b[0]


ctypedef fused number:
    int
    double


cdef number fused_sum(number[::1] restrict a, number[::1] restrict out):
    cdef Py_ssize_t i
    for i in range(a.shape[0]):
        out[0] += a[i]
    return out[0]


def test_fused():
    """
    >>> test_fused()
    (6, 6.0)
    """
    cdef int[::1] i_in = array('i', [1, 2, 3])
    cdef int[::1] i_out = array('i', [0])
    cdef double[::1] d_in = array('d', [1.0, 2.0, 3.0])
    cdef double[::1] d_out = array('d', [0.0])
    return fused_sum(i_in, i_out), fused_sum(d_in, d_out)


cdef class Holder:
    cdef double factor
    cdef double[::1] restrict b # warning: restrict is ignored

    def __init__(self, factor):
        self.factor = factor
        self.b = array('d', [3.0])

    cdef double scaled(self, double[::1] restrict a):
        return a[0] * self.factor

    def py_scaled(self, double[::1] restrict a):  # warning: restrict is ignored
        """
        >>> Holder(2.0).py_scaled(array('d', [3.0]))
        (6.0, 6.0)
        """
        return self.scaled(a), a[0] * self.factor

    def py_scaled2(self):
        """
        >>> Holder(2.0).py_scaled2()
        (6.0, 6.0)
        """
        return self.scaled(self.b), self.b[0] * self.factor

def test_local_variable_restrict():
    """
    >>> test_local_variable_restrict()
    3
    """
    cdef int[::1] restrict a = array('i', [1, 2, 3]) # warning: restrict is ignored
    cdef int[::1] restrict b = array('i', [2])       # warning: restrict is ignored
    return a[0] + b[0]

cdef none_argument(double[::1] restrict a=None):
    if a is None:
        return True
    return a[0]

def test_none_argument():
    """
    >>> test_none_argument()
    True
    1.0
    """
    print(none_argument())
    print(none_argument(array('d', [1.0])))

_WARNINGS = """
33:0: Restrict qualifier of memoryview type is ignored in def functions
45:0: Restrict qualifier of memoryview type is ignored in def functions
69:0: Restrict qualifier of memoryview type is ignored in def functions
120:16: Variable with restrict qualifier reassigned inside the function, or used inside a closure is ignored
134:13: Variable with restrict qualifier reassigned inside the function, or used inside a closure is ignored
232:4: Restrict qualifier of memoryview type is ignored in class attribute type
241:4: Restrict qualifier of memoryview type is ignored in def functions
260:18: Restrict qualifier of memoryview type is ignored in local variable type
261:18: Restrict qualifier of memoryview type is ignored in local variable type

26:4: 'cpdef_method' redeclared
36:4: 'cpdef_cname_method' redeclared
198:0: 'cpdef_function' redeclared
"""
