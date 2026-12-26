# mode: run

import cython


def simple_convert(*o):
    """
    >>> simple_convert(1, 2)
    (1, 2.0)

    >>> simple_convert(1)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 2, got size 1
    >>> simple_convert(1, 2, 3)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 2, got size 3
    """
    cdef (int, double) xy = o
    return xy


def convert_from_list(*o):
    """
    >>> convert_from_list(1, 2)
    (1, 2.0)

    >>> convert_from_list(1)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 2, got size 1
    >>> convert_from_list(1, 2, 3)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 2, got size 3
    """
    cdef object values = list(o)
    cdef (int, double) xy = values
    return xy


def convert_from_deque(*o):
    """
    >>> convert_from_deque(1, 2)
    (1, 2.0)

    >>> convert_from_deque(1)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 2, got size 1
    >>> convert_from_deque(1, 2, 3)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 2, got size 3
    """
    from collections import deque
    cdef object values = deque(o)
    cdef (int, double) xy = values
    return xy


def indexing((int, double) xy):
    """
    >>> indexing((1, 2))
    (2, 3.0)
    """
    x = xy[0]
    y = xy[1]
    xy[0] = x + 1
    xy[1] = y + 1
    return xy

def unpacking((int, double) xy):
    """
    >>> unpacking((1, 2))
    (1, 2.0)
    """
    x, y = xy
    return x, y

cdef (int, double) side_effect((int, double) xy):
    print "called with", xy
    return xy

def unpacking_with_side_effect((int, double) xy):
    """
    >>> unpacking_with_side_effect((1, 2))
    called with (1, 2.0)
    (1, 2.0)
    """
    x, y = side_effect(xy)
    return x, y

def packing_tuple(int x, double y):
    """
    >>> packing_tuple(1, 2)
    (1, 2.0)
    """
    cdef (int, double) xy = (x, y)
    assert xy == (x, y), xy
    xy = (x, y) * 1
    assert xy == (x, y), xy
    xy = 1 * (x, y)
    return xy

def packing_list(int x, double y):
    """
    >>> packing_list(1, 2)
    (1, 2.0)
    """
    cdef (int, double) xy = [x, y]
    assert xy == (x, y), xy
    xy = [x, y] * 1
    assert xy == (x, y), xy
    xy = 1 * [x, y]
    return xy

def coerce_packing_tuple(int x, int y):
    cdef (int, double) xy = (x, y)
    """
    >>> coerce_packing_tuple(1, 2)
    (1, 2.0)
    """
    return xy

def c_types(int a, double b):
    """
    >>> c_types(1, 2)
    (1, 2.0)
    """
    cdef int* a_ptr
    cdef double* b_ptr
    cdef (int*, double*) ab = (&a, &b)
    a_ptr, b_ptr = ab
    return a_ptr[0], b_ptr[0]


cdef union Union:
    int x
    double y


def union_in_ctuple_literal():
    """
    >>> union_in_ctuple_literal()
    (1, 2.0)
    """
    cdef (Union,) a = ({"x": 1},)
    cdef (Union,) b = ({"y": 2},)
    return a[0].x, b[0].y


def union_in_ctuple_dynamic(*values):
    """
    >>> union_in_ctuple_dynamic(1, {'x': 1})
    1
    >>> union_in_ctuple_dynamic(2, {'y': 2})
    2.0
    >>> union_in_ctuple_dynamic(1, {'x': 1, 'y': 2})
    Traceback (most recent call last):
    ValueError: More than one union attribute passed: 'x' and 'y'
    """
    cdef (int, Union) a = values
    return a[1].x if a[0] == 1 else a[1].y


cdef (int, int*) cdef_ctuple_return_type(int x, int* x_ptr):
    return x, x_ptr

def call_cdef_ctuple_return_type(int x):
    """
    >>> call_cdef_ctuple_return_type(2)
    (2, 2)
    """
    cdef (int, int*) res = cdef_ctuple_return_type(x, &x)
    return res[0], res[1][0]


cpdef (int, double) cpdef_ctuple_return_type(int x, double y):
    """
    >>> cpdef_ctuple_return_type(1, 2)
    (1, 2.0)
    """
    return x, y


def cast_to_ctuple(*o):
    """
    >>> cast_to_ctuple(1, 2.)
    (1, 2.0)
    """
    cdef int x
    cdef double y
    x, y = <(int, double)>o
    return x, y


@cython.infer_types(True)
def test_type_inference():
    """
    >>> test_type_inference()
    """
    cdef int x = 1
    cdef double y = 2
    cdef object o = 3
    xy = (x, y)
    assert cython.typeof(xy) == "(int, double)", cython.typeof(xy)
    xo = (x, o)
    assert cython.typeof(xo) == "tuple[int,Python object] object", cython.typeof(xo)


@cython.locals(a=(int,int), b=(cython.long,cython.float))
def test_pure_python_declaration(x, y):
    """
    >>> test_pure_python_declaration(1, 2)
    (int, int)
    (long, float)
    ((1, 2), (1, 2.0))
    >>> test_pure_python_declaration(1.0, 2.0)
    (int, int)
    (long, float)
    ((1, 2), (1, 2.0))
    >>> test_pure_python_declaration('x', 'y')
    Traceback (most recent call last):
    TypeError: an integer is required
    """
    a = (x, y)
    b = (x, y)
    print(cython.typeof(a))
    print(cython.typeof(b))
    return (a, b)


def test_equality((int, int) ab, (int, int) cd, (int, int) ef):
    """
    >>> test_equality((1, 2), (3, 4), (5, 6))
    True
    >>> test_equality((1, 2), (3, 4), (3, 4))
    True
    >>> test_equality((3, 4), (3, 4), (3, 4))
    False
    """
    return ab < cd <= ef

def test_equality_different_types((double, int) ab, (int, int) cd, (long, int) ef):
    """
    >>> test_equality((1, 2), (3, 4), (5, 6))
    True
    >>> test_equality((1, 2), (3, 4), (3, 4))
    True
    >>> test_equality((3, 4), (3, 4), (3, 4))
    False
    """
    return ab < cd <= ef

def test_binop((int, int) ab, (double, double) cd):
    """
    >>> test_binop((1, 2), (3, 4))
    (1, 2, 3.0, 4.0)
    """
    return ab + cd

def test_mul((int, int) ab, int c):
    """
    >>> test_mul((1, 2), 3)
    (1, 2, 1, 2, 1, 2)
    """
    return ab * c

def test_mul_to_ctuple((int, int) ab, int c):
    """
    >>> test_mul_to_ctuple((1, 2), 2)
    (1, 2, 1, 2)
    >>> test_mul_to_ctuple((1, 2), 3)
    Traceback (most recent call last):
    TypeError: Expected a sequence of size 4, got size 6
    """
    result: tuple[cython.int, cython.int, cython.int, cython.int] = ab * c
    return result

def test_unop((int, int) ab):
    """
    >>> test_unop((1, 2))
    True
    """
    return not ab

# This is testing both that fused ctuples work, and that
# different fused ctuples end up as separate types
cdef (cython.floating, cython.floating) two_fused(cython.floating x):
    return x, x

cdef (cython.floating, cython.floating, cython.floating) three_fused(cython.floating x):
    return x, x, x

def test_fused():
    """
    >>> a, b = test_fused()
    >>> a
    (1.0, 1.0)
    >>> b
    (2.0, 2.0, 2.0)
    """
    return two_fused(1.0), three_fused(2.0)


# "bint" and "int" are the same type in C, but ctuples of them must convert differently.
cdef (bint, int) find_item(list items, value):
    cdef int i
    for i in range(len(items)):
        if items[i] == value:
            return True, i
    return False, -1

cdef (int, int) two_ints(int x, int y):
    return x, y

cdef (bint, bint) two_bints(int x, int y):
    return x > 1, y > 1

def test_bint_and_int_items():
    """
    >>> found, pair, flags = test_bint_and_int_items()
    >>> found
    (True, 2)
    >>> pair
    (3, 4)
    >>> flags
    (True, False)
    """
    return find_item([5, 6, 7], 7), two_ints(3, 4), two_bints(2, 1)

def test_unpack_bint_and_int_items():
    """
    >>> test_unpack_bint_and_int_items()
    (True, 0, 3, 4)
    """
    found, index = find_item([5], 5)
    x, y = two_ints(3, 4)
    return found, index, x, y

def test_convert_bint_and_int_items(a, b):
    """
    >>> test_convert_bint_and_int_items((3, 4), (5, 6))
    ((3, 4), (True, 6))
    """
    cdef (int, int) ab = a
    cdef (bint, int) cd = b
    return ab, cd

def test_nested_bint_and_int_items(int x, int y):
    """
    >>> test_nested_bint_and_int_items(3, 4)
    ((3, (3, 4)), (3, (True, 4)))
    """
    cdef (int, (int, int)) ints = (x, (x, y))
    cdef (int, (bint, int)) mixed = (x, (x, y))
    return ints, mixed

def test_arrays_of_bint_and_int_items(int x, int y):
    """
    >>> test_arrays_of_bint_and_int_items(3, 4)
    ([(3, 4)], [(True, 4)])
    """
    cdef (int, int)[1] ints = [(x, y)]
    cdef (bint, int)[1] mixed = [(x, y)]
    return ints, mixed

def test_assign_between_bint_and_int_items(int x, int y):
    """
    >>> test_assign_between_bint_and_int_items(3, 4)
    ((True, 4), (1, 1))
    >>> test_assign_between_bint_and_int_items(0, 0)
    ((False, 0), (0, 0))
    """
    cdef (bint, int) found = two_ints(x, y)
    cdef (int, int) flags = two_bints(x, y)
    return found, flags

def test_choose_between_bint_and_int_items(int x, int y, choose_bints):
    """
    >>> test_choose_between_bint_and_int_items(3, 4, True)
    (True, True)
    >>> test_choose_between_bint_and_int_items(3, 4, False)
    (3, 4)
    """
    result = two_bints(x, y) if choose_bints else two_ints(x, y)
    return result

# The C signature is the same, regardless of "bint" and "int".
cdef (int, int) (*two_ints_func)(int, int)
two_ints_func = two_bints

def test_function_pointer(int x, int y):
    """
    >>> test_function_pointer(3, 0)
    (1, 0)
    """
    return two_ints_func(x, y)
