# ticket: t260
# tag: division

cimport cython

INF = float('inf')


def floor_div_float(double a, double b):
    """
    >>> floor_div_float(2, 1.5)
    1.0
    >>> floor_div_float(2, -1.5)
    -2.0
    >>> floor_div_float(-2.3, 1.5)
    -2.0
    >>> floor_div_float(1e10, 1e-10) == 1e20
    True

    The exact quotient is just below an integer, but 'a / b' rounds up to it.

    >>> 1.0 // 0.1, 6.0 // 0.1, -1.0 // -0.1, 1.0 // -0.1
    (9.0, 59.0, 9.0, -10.0)
    >>> floor_div_float(1.0, 0.1)
    9.0
    >>> floor_div_float(6.0, 0.1)
    59.0
    >>> floor_div_float(-1.0, -0.1)
    9.0
    >>> floor_div_float(1.0, -0.1)
    -10.0
    >>> values = [n / 10 for n in range(-50, 51)]
    >>> [(a, b) for a in values for b in values if b and floor_div_float(a, b) != a // b]
    []

    >>> floor_div_float(6.0, 2.0), floor_div_float(-6.0, 2.0), floor_div_float(0.0, 2.0)
    (3.0, -3.0, 0.0)
    >>> floor_div_float(1.0, INF), floor_div_float(-1.0, INF)
    (0.0, -1.0)
    >>> floor_div_float(1.0, -INF), floor_div_float(-1.0, -INF)
    (-1.0, 0.0)
    >>> floor_div_float(INF, 2.0), floor_div_float(INF, INF), floor_div_float(1.0, float('nan'))
    (nan, nan, nan)
    >>> floor_div_float(1.0, 0.0)
    Traceback (most recent call last):
    ZeroDivisionError: float division
    """
    return a // b


def floor_div_float_const(double a):
    """
    >>> floor_div_float_const(1.0)
    9.0
    >>> floor_div_float_const(0.95)
    9.0
    """
    return a // 0.1


def floor_div_float_inplace(double a, double b):
    """
    >>> floor_div_float_inplace(1.0, 0.1)
    9.0
    """
    with nogil:
        a //= b
    return a


def floor_div_c_float(float a, float b):
    """
    >>> floor_div_c_float(7.0, 2.0), floor_div_c_float(-7.0, 2.0), floor_div_c_float(-1.0, INF)
    (3.0, -4.0, -1.0)
    """
    return a // b


def floor_div_long_double(long double a, long double b):
    """
    >>> floor_div_long_double(1.0, 0.1), floor_div_long_double(-7.0, 2.0), floor_div_long_double(-1.0, INF)
    (9.0, -4.0, -1.0)
    """
    return a // b


cdef extern from *:
    """
    typedef double larger_than_float;
    """
    ctypedef float larger_than_float


def floor_div_extern_typedef(int x):
    """
    >>> floor_div_extern_typedef(16777217)
    16777217.0
    """
    cdef larger_than_float a = x, b = 1.0
    return a // b


@cython.cdivision(True)
def floor_div_float_cdivision(double a, double b):
    """
    >>> floor_div_float_cdivision(-7.0, 2.0)
    -4.0
    >>> floor_div_float_cdivision(1.0, 0.1)
    10.0
    """
    return a // b
