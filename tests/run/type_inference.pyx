# cython: infer_types = True
# cython: language_level=3

# Also see type_inference_ll2.pyx for the same tests with language_level=2

cimport cython
from cython cimport typeof, infer_types
from cpython cimport bool

assert typeof(1 / 2) in ('long', 'double')
IS_LANGUAGE_LEVEL_3 = typeof(1 / 2) == 'double'

##################################################
# type inference tests in 'full' mode (infer_types=True)

cdef class MyType:
    pass

def simple():
    """
    >>> simple()
    """
    i = 3
    assert typeof(i) == "long", typeof(i)
    x = 1.41
    assert typeof(x) == "double", typeof(x)
    xptr = &x
    assert typeof(xptr) == "double *", typeof(xptr)
    xptrptr = &xptr
    assert typeof(xptrptr) == "double **", typeof(xptrptr)
    b = b"abc"
    assert typeof(b) == "bytes object", typeof(b)
    s = "abc"
    assert typeof(s) == "str object", typeof(s)
    u = u"xyz"
    assert typeof(u) == "str object", typeof(u)
    L = [1,2,3]
    assert typeof(L) == "list object", typeof(L)
    t = (4,5,6,())
    assert typeof(t) == "tuple[long,long,long,tuple object] object", typeof(t)
    t2 = (4, 5.0, 6)
    assert typeof(t2) == "(long, double, long)", typeof(t)

def builtin_types():
    """
    >>> builtin_types()
    """
    b = bytes()
    assert typeof(b) == "bytes object", typeof(b)
    s = str()
    assert typeof(s) == "str object", typeof(u)
    u = unicode()  # legacy name is still available
    assert typeof(u) == "str object", typeof(u)
    L = list()
    assert typeof(L) == "list object", typeof(L)
    t = tuple()
    assert typeof(t) == "tuple object", typeof(t)
    d = dict()
    assert typeof(d) == "dict object", typeof(d)
    B = bool()
    assert typeof(B) == "bool", typeof(B)


def builtin_exceptions():
    """
    >>> builtin_exceptions()
    """
    a = Exception("msg")
    assert typeof(a) == "Exception object", typeof(a)
    b = BaseException("msg")
    assert typeof(b) == "BaseException object", typeof(b)

    c = TypeError("msg")
    assert typeof(c) == "TypeError object", typeof(c)
    d = AssertionError("msg")
    assert typeof(d) == "AssertionError object", typeof(d)

    e = FutureWarning("msg")
    assert typeof(e) == "FutureWarning object", typeof(e)
    f = DeprecationWarning("msg")
    assert typeof(f) == "DeprecationWarning object", typeof(f)


def exception_hierarchy_inference(x):
    """
    >>> exception_hierarchy_inference(True)
    BaseException object
    Exception object
    ArithmeticError object
    ArithmeticError object
    ArithmeticError object
    """
    base_exc = BaseException() if x else Exception()
    print(cython.typeof(base_exc))

    exc = Exception() if x else KeyError()
    print(cython.typeof(exc))

    arith_exc = FloatingPointError() if x else OverflowError()
    print(cython.typeof(arith_exc))

    arith_exc_or = OverflowError() or FloatingPointError()
    print(cython.typeof(arith_exc_or))

    arith_exc_cascade = OverflowError() or FloatingPointError() and ZeroDivisionError()
    print(cython.typeof(arith_exc_cascade))


def exception_hierarchy_raise(x):
    """
    See https://github.com/cython/cython/issues/7902

    >>> exception_hierarchy_raise(True)
    Traceback (most recent call last):
    ConnectionAbortedError
    >>> exception_hierarchy_raise(False)
    Traceback (most recent call last):
    ConnectionRefusedError
    """
    raise ConnectionAbortedError() if x else ConnectionRefusedError()


def try_except_target(call):
    """
    >>> try_except_target(list)
    TypeError object
    Exception object
    LookupError object
    Exception object
    BaseException object
    """
    try:
        call(123)
    except TypeError as except_exc1:
        print(cython.typeof(except_exc1))

    try:
        call(123)
    except (ValueError, TypeError) as except_exc2:
        print(cython.typeof(except_exc2))

    try:
        call()[1]
    except (IndexError, KeyError) as except_exc2_lookup:
        print(cython.typeof(except_exc2_lookup))

    try:
        call(123)
    except (ValueError, TypeError, OverflowError) as except_exc3:
        print(cython.typeof(except_exc3))

    try:
        call(123)
    except (ValueError, TypeError, KeyError, GeneratorExit) as except_exc4:
        print(cython.typeof(except_exc4))


def slicing():
    """
    >>> slicing()
    """
    b = b"abc"
    assert typeof(b) == "bytes object", typeof(b)
    b1 = b[1:2]
    assert typeof(b1) == "bytes object", typeof(b1)
    b2 = b[1:2:2]
    assert typeof(b2) == "bytes object", typeof(b2)

    u = u"xyz"
    assert typeof(u) == "str object", typeof(u)
    u1 = u[1:2]
    assert typeof(u1) == "str object", typeof(u1)
    u2 = u[1:2:2]
    assert typeof(u2) == "str object", typeof(u2)

    s = "xyz"
    assert typeof(s) == "str object", typeof(s)
    s1 = s[1:2]
    assert typeof(s1) == "str object", typeof(s1)
    s2 = s[1:2:2]
    assert typeof(s2) == "str object", typeof(s2)

    L = [1,2,3]
    assert typeof(L) == "list object", typeof(L)
    L1 = L[1:2]
    assert typeof(L1) == "list object", typeof(L1)
    L2 = L[1:2:2]
    assert typeof(L2) == "list object", typeof(L2)

    t = (4,5,6,())
    assert typeof(t) == "tuple[long,long,long,tuple object] object", typeof(t)
    t1 = t[1:2]
    assert typeof(t1) == "tuple object", typeof(t1)
    t2 = t[1:2:2]
    assert typeof(t2) == "tuple object", typeof(t2)


def indexing():
    """
    >>> indexing()
    """
    b = b"abc"
    assert typeof(b) == "bytes object", typeof(b)
    b1 = b[1]
    assert typeof(b1) == "unsigned char", typeof(b1)

    u = u"xyz"
    assert typeof(u) == "str object", typeof(u)
    u1 = u[1]
    assert typeof(u1) == "Py_UCS4", typeof(u1)

    s = "xyz"
    assert typeof(s) == "str object", typeof(s)
    s1 = s[1]
    assert typeof(s1) == "Py_UCS4", typeof(s1)

    L = [1,2,3]
    assert typeof(L) == "list object", typeof(L)
    L1 = L[1]
    assert typeof(L1) == "Python object", typeof(L1)

    t = (4,5,())
    assert typeof(t) == "tuple[long,long,tuple object] object", typeof(t)
    t1 = t[1]
    assert typeof(t1) == "long", typeof(t1)

    t2 = ('abc', 'def', 'ghi')
    assert typeof(t2) == "tuple[str object,str object,str object] object", typeof(t2)
    t2_1 = t2[1]
    assert typeof(t2_1) == "str object", typeof(t2_1)
    t2_2 = t2[t[0]-3]
    assert typeof(t2_2) == "str object", typeof(t2_2)

    t5 = (b'abc', 'def', u'ghi')
    t5_0 = t5[0]
    assert typeof(t5_0) == "bytes object", typeof(t5_0)
    t5_1 = t5[1]
    assert typeof(t5_1) == "str object", typeof(t5_1)
    t5_2 = t5[2]
    assert typeof(t5_2) == "str object", typeof(t5_2)
    t5_3 = t5[t[0]-3]
    assert typeof(t5_3) == "Python object", typeof(t5_3)


def multiple_assignments():
    """
    >>> multiple_assignments()
    """
    a = 3
    a = 4
    a = 5
    assert typeof(a) == "long", typeof(a)
    b = a
    b = 3.1
    b = 3.14159
    assert typeof(b) == "double", typeof(b)
    c = a
    c = b
    c = [1,2,3]
    assert typeof(c) == "Python object", typeof(c)
    d = b'abc'
    d = bytes()
    d = bytes(b'xyz')
    d = None
    assert typeof(d) == "bytes object", typeof(d)


def arithmetic():
    """
    >>> arithmetic()
    """
    a = 1 + 2
    assert typeof(a) == "long", typeof(a)
    b = 1 + 1.5
    assert typeof(b) == "double", typeof(b)
    c = 1 + <object>2
    assert typeof(c) == "Python object", typeof(c)
    d = 1 * 1.5 ** 2
    assert typeof(d) == "double", typeof(d)
    e = 4 / 2
    assert typeof(e) == ("double" if IS_LANGUAGE_LEVEL_3 else "long"), typeof(e)
    f = 4 // 2
    assert typeof(f) == "long", typeof(f)
    g = 4 // <int>2
    assert typeof(g) == "long", typeof(g)
    h = int(2) / 3.0
    assert typeof(h) == "double", typeof(h)
    i = 3.0 + int(5)
    assert typeof(h) == "double", typeof(h)
    j = int(-1) + 1.0
    assert typeof(j) == "double", typeof(j)
    k = 7.0 - int(2)
    assert typeof(k) == "double", typeof(k)

cdef class some_class:
    pass

def unary_operators():
    """
    >>> unary_operators()
    """
    cdef int x = 1
    assert typeof(~x) == "int", typeof(~x)
    cdef some_class obj
    assert typeof(~obj) == "Python object", typeof(~obj)
    a = int(1)
    assert typeof(a) == "int object", typeof(a)
    b = not int(3)
    assert typeof(b) == "bint", typeof(b)
    c = +int(3)
    assert typeof(c) == "int object", typeof(c)
    d = -int(5)
    assert typeof(d) == "int object", typeof(d)
    e = ~int(5)
    assert typeof(e) == "int object", typeof(e)


def builtin_type_operations():
    """
    >>> builtin_type_operations()
    """
    b1 = b'a' * 10
    b1 = 10 * b'a'
    b1 = 10 * b'a' * 10
    assert typeof(b1) == "bytes object", typeof(b1)
    b2 = b'a' + b'b'
    assert typeof(b2) == "bytes object", typeof(b2)

    u1 = u'a' * 10
    u1 = 10 * u'a'
    assert typeof(u1) == "str object", typeof(u1)
    u2 = u'a' + u'b'
    assert typeof(u2) == "str object", typeof(u2)
    u3 = u'a%s' % u'b'
    u3 = u'a%s' % 10
    assert typeof(u3) == "str object", typeof(u3)

    s1 = "abc %s" % "x"
    s1 = "abc %s" % 10
    assert typeof(s1) == "str object", (typeof(s1), "str object")
    s2 = "abc %s" + "x"
    assert typeof(s2) == "str object", (typeof(s2), "str object")
    s3 = "abc %s" * 10
    s3 = "abc %s" * 10 * 10
    s3 = 10 * "abc %s" * 10
    assert typeof(s3) == "str object", (typeof(s3), "str object")

    x: int = 15
    f1 = x / 3
    assert typeof(f1) == ("double" if IS_LANGUAGE_LEVEL_3 else "Python object"), typeof(f1)
    i1 = x // 3
    assert typeof(i1) == "int object", typeof(i1)
    i2 = x * 3
    assert typeof(i2) == "int object", typeof(i2)

    L1 = [] + []
    assert typeof(L1) == "list object", typeof(L1)
    L2 = [] * 2
    assert typeof(L2) == "list object", typeof(L2)
    T1 = () + ()
    assert typeof(T1) == "tuple object", typeof(T1)
    T2 = () * 2
    assert typeof(T2) == "tuple object", typeof(T2)


def builtin_type_methods():
    """
    >>> builtin_type_methods()
    """
    l = []
    assert typeof(l) == 'list object', typeof(l)
    append = l.append
    assert typeof(append) == 'Python object', typeof(append)
    append(1)
    assert l == [1], str(l)

    u = u'abc def'
    split = u.split()
    assert typeof(split) == 'list[str object] object', typeof(split)

    str_result1 = u.upper()
    assert typeof(str_result1) == "str object", typeof(str_result1)
    str_result2 = u.upper().lower()
    assert typeof(str_result2) == "str object", typeof(str_result2)
    str_result3 = u.upper().lower().strip()
    assert typeof(str_result3) == "str object", typeof(str_result3)
    str_result4 = u.upper().lower().strip().lstrip()
    assert typeof(str_result4) == "str object", typeof(str_result4)
    str_result5 = u.upper().lower().strip().lstrip().rstrip()
    assert typeof(str_result5) == "str object", typeof(str_result5)
    str_result6 = u.upper().lower().strip().lstrip().rstrip().center(20)
    assert typeof(str_result6) == "str object", typeof(str_result6)
    str_result7 = u.upper().lower().strip().lstrip().rstrip().center(20).format()
    assert typeof(str_result7) == "str object", typeof(str_result7)
    str_result8 = u.upper().lower().strip().lstrip().rstrip().center(20).format().expandtabs(4)
    assert typeof(str_result8) == "str object", typeof(str_result8)
    str_result9 = u.upper().lower().strip().lstrip().rstrip().center(20).format().expandtabs(4).swapcase()
    assert typeof(str_result9) == "str object", typeof(str_result9)

    predicate1 = u.isupper()
    assert typeof(predicate1) == 'bint', typeof(predicate1)
    predicate2 = u.istitle()
    assert typeof(predicate2) == 'bint', typeof(predicate2)


cdef int cfunc(int x):
    return x+1

def c_functions():
    """
    >>> c_functions()
    """
    f = cfunc
    assert typeof(f) == 'int (*)(int) except? -1', typeof(f)
    assert 2 == f(1)

def builtin_functions():
    """
    >>> _abs, _getattr = builtin_functions()
    Python object
    Python object
    >>> _abs(-1)
    1
    >>> class o(object): pass
    >>> o.x = 1
    >>> _getattr(o, 'x')
    1
    """
    _abs = abs
    print(typeof(_abs))
    _getattr = getattr
    print(typeof(_getattr))
    return _abs, _getattr

def cascade():
    """
    >>> cascade()
    """
    a = 1.0
    b = a + 2
    c = b + 3
    d = c + 4
    assert typeof(d) == "double"
    e = a + b + c + d
    assert typeof(e) == "double"

def cascaded_assignment():
    """
    >>> cascaded_assignment()
    """
    a = b = c = d = 1.0
    assert typeof(a) == "double"
    assert typeof(b) == "double"
    assert typeof(c) == "double"
    assert typeof(d) == "double"
    e = a + b + c + d
    assert typeof(e) == "double"


def unpacking(x):
    """
    >>> unpacking(0)
    """
    a, b, c, (d, e) = x, 1, 2.0, [3, [5, 6]]
    assert typeof(a) == "Python object", typeof(a)
    assert typeof(b) == "long", typeof(b)
    assert typeof(c) == "double", typeof(c)
    assert typeof(d) == "long", typeof(d)
    assert typeof(e) == "list object", typeof(e)


def star_unpacking(*x):
    """
    >>> star_unpacking(1, 2)
    """
    a, b = x
    c, *d = x
    *e, f = x
    *g, g = x  # re-assignment
    assert typeof(a) == "Python object", typeof(a)
    assert typeof(b) == "Python object", typeof(b)
    assert typeof(c) == "Python object", typeof(c)
    assert typeof(d) == "list object", typeof(d)
    assert typeof(e) == "list object", typeof(e)
    assert typeof(f) == "Python object", typeof(f)
    assert typeof(g) == "Python object", typeof(f)


def increment():
    """
    >>> increment()
    """
    a = 5
    a += 1
    assert typeof(a) == "long"


def loop():
    """
    >>> loop()
    """
    for a in range(10):
        pass
    assert typeof(a) == "long", typeof(a)

    b = 1.0
    for b in range(5):
        pass
    assert typeof(b) == "double", typeof(b)

    for c from 0 <= c < 10 by .5:
        pass
    assert typeof(c) == "double", typeof(c)

    for d in range(0, 10L, 2):
        pass
    assert typeof(d) == "long", typeof(d)


def loop_over_charptr():
    """
    >>> print( loop_over_charptr() )
    char
    """
    cdef char* char_ptr_string = 'abcdefg'
    for c in char_ptr_string:
        pass
    return typeof(c)

def loop_over_bytes_literal():
    """
    >>> print( loop_over_bytes_literal() )
    unsigned char
    """
    for c in b'abcdefg':
        pass
    return typeof(c)

def loop_over_bytes():
    """
    >>> print( loop_over_bytes() )
    unsigned char
    """
    cdef bytes bytes_string = b'abcdefg'
    # bytes in Py2, int in Py3
    for c in bytes_string:
        pass
    return typeof(c)

def loop_over_str():
    """
    >>> loop_over_str()
    """
    cdef str string = 'abcdefg'
    # str (bytes) in Py2, str (unicode) in Py3
    for c in string:
        pass
    assert typeof(c) == 'Py_UCS4', typeof(c)

def loop_over_unicode():
    """
    >>> print( loop_over_unicode() )
    Py_UCS4
    """
    cdef unicode ustring = u'abcdefg'
    # Py_UCS4 can represent any Unicode character
    for uchar in ustring:
        pass
    return typeof(uchar)

def loop_over_unicode_literal():
    """
    >>> print( loop_over_unicode_literal() )
    Py_UCS4
    """
    # Py_UCS4 can represent any Unicode character
    for uchar in u'abcdefg':
        pass
    return typeof(uchar)


def loop_over_sequence_literal_str():
    """
    >>> loop_over_sequence_literal_str()
    """
    for tuple_str_item in ("abc", "", "x"):
        pass
    assert typeof(tuple_str_item) == 'str object', typeof(tuple_str_item)

    for list_str_item in ["abc", "", "x"]:
        pass
    assert typeof(list_str_item) == 'str object', typeof(list_str_item)

    for set_str_item in {"abc", "", "x"}:
        pass
    assert typeof(set_str_item) == 'str object', typeof(set_str_item)


def loop_over_sequence_literal_with_none():
    """
    >>> loop_over_sequence_literal_with_none()
    """
    for tuple_str_item in ("abc", "", None, "x"):
        pass
    assert typeof(tuple_str_item) == 'str object', typeof(tuple_str_item)

    for list_str_item in ["abc", "", "x", None]:
        pass
    assert typeof(list_str_item) == 'str object', typeof(list_str_item)

    for set_str_item in {None, "abc", "", "x"}:
        pass
    assert typeof(set_str_item) == 'str object', typeof(set_str_item)


def loop_over_sequence_literal_int():
    """
    >>> loop_over_sequence_literal_int()
    """
    for tuple_int_item in (1, 2, 3, 4):
        pass
    assert typeof(tuple_int_item) == 'long', typeof(tuple_int_item)

    for list_int_item in [1, 2, 3, 4]:
        pass
    assert typeof(list_int_item) == 'long', typeof(list_int_item)

    for set_int_item in {1, 2, 3, 4}:
        pass
    assert typeof(set_int_item) == 'long', typeof(set_int_item)


def loop_over_sequence_literal_float():
    """
    >>> loop_over_sequence_literal_float()
    """
    for tuple_float_item in (1., 2., 3., 4.):
        pass
    assert typeof(tuple_float_item) == 'double', typeof(tuple_float_item)

    for list_float_item in [1., 2., 3., 4.]:
        pass
    assert typeof(list_float_item) == 'double', typeof(list_float_item)

    for set_float_item in {1., 2., 3., 4.}:
        pass
    assert typeof(set_float_item) == 'double', typeof(set_float_item)


def loop_over_sequence_literal_mixed():
    """
    >>> loop_over_sequence_literal_mixed()
    """
    for tuple_mixed_item in ("abc", b'', "x", None):
        pass
    assert typeof(tuple_mixed_item) == 'Python object', typeof(tuple_mixed_item)

    for list_mixed_item in ["abc", b'', "x", None]:
        pass
    assert typeof(list_mixed_item) == 'Python object', typeof(list_mixed_item)

    for set_mixed_item in {"abc", b'', "x", None}:
        pass
    assert typeof(set_mixed_item) == 'Python object', typeof(set_mixed_item)


def loop_over_int_array():
    """
    >>> print( loop_over_int_array() )
    int
    """
    cdef int[10] int_array
    for i in int_array:
        pass
    return typeof(i)


@cython.test_assert_path_exists(
    "//ForFromStatNode",
    "//ForFromStatNode//NameNode[@name = 'c_ch']",
    "//ForInStatNode",
    "//ForInStatNode//NameNode[@name = 'py_ch']",
)
def loop_over_character_list():
    """
    >>> loop_over_character_list()
    Py_UCS4
    str object
    """
    for c_ch in ['a', '\x0a', '\N{SNOWMAN}']:
        assert not c_ch.isdigit()
    print(typeof(c_ch))

    for py_ch in ['a', '\x0a', None, '\N{SNOWMAN}']:
        pass
    print(typeof(py_ch))


@cython.test_assert_path_exists(
    "//ForInStatNode//NameNode[@name = 'c_ch']",
    "//ForInStatNode//NameNode[@name = 'py_ch']",
)
@cython.test_fail_if_path_exists(
    "//ForFromStatNode",
)
def loop_over_single_bytes_tuple():
    """
    >>> loop_over_single_bytes_tuple()
    bytes object
    bytes object
    """
    for c_ch in (b'a', b'\x0a', b' '):
        assert c_ch in (b'a', b'\x0a', b' ')
    print(typeof(c_ch))

    for py_ch in (b'a', b'\x0a', b' ', None):
        assert py_ch in (b'a', b'\x0a', b' ', None)
    print(typeof(py_ch))


@cython.test_assert_path_exists(
    "//ForFromStatNode",
    "//ForFromStatNode//NameNode[@name = 'c_b']",
    "//ForInStatNode",
    "//ForInStatNode//NameNode[@name = 'py_b']",
)
def loop_over_bools():
    """
    >>> loop_over_bools()
    bint
    bool object
    """
    for c_b in True, False, False, True:
        assert c_b or not c_b
    print(typeof(c_b))

    for py_b in None, True, False, False, True:
        assert py_b or not py_b
    print(typeof(py_b))


def loop_over_mixed_sequence_literals():
    """
    >>> loop_over_mixed_sequence_literals()
    Python object
    Python object
    ['int', 'float']
    ['bool', 'int']
    """
    for int_float_item in (123, 123.45):
        assert typeof(int_float_item) == 'Python object', typeof(int_float_item)
    print(typeof(int_float_item))

    for bool_int_item in [True, 2]:
        assert typeof(bool_int_item) == 'Python object', typeof(bool_int_item)
    print(typeof(bool_int_item))

    int_float_items = []
    for item in (123, 123.45):
        int_float_items.append(item)
    print([type(item).__name__ for item in int_float_items])

    bool_int_items = []
    for item in [True, 2]:
        bool_int_items.append(item)
    print([type(item).__name__ for item in bool_int_items])


cdef struct MyStruct:
    int a

def loop_over_struct_ptr():
    """
    >>> print( loop_over_struct_ptr() )
    MyStruct
    """
    cdef MyStruct[10] a_list
    cdef MyStruct *a_ptr = a_list
    for i in a_list[:10]:
        pass
    return typeof(i)

cdef unicode retu():
    return u"12345"

cdef bytes retb():
    return b"12345"

def conditional(x):
    """
    >>> conditional(True)
    (True, 'Python object')
    >>> conditional(False)
    (False, 'Python object')
    """
    if x:
        a = retu()
    else:
        a = retb()
    return type(a) is unicode, typeof(a)

##################################################
# type inference tests that work in 'safe' mode

@infer_types(None)
def double_inference():
    """
    >>> values, types = double_inference()
    >>> values == (1.0, 1.0*2, 1.0*2.0+2.0*2.0, 1.0*2.0)
    True
    >>> types
    ('double', 'double', 'double', 'Python object')
    """
    d_a = 1.0
    d_b = d_a * float(2)
    d_c = d_a * float(some_float_value()) + d_b * float(some_float_value())
    o_d = d_a * some_float_value()
    return (d_a,d_b,d_c,o_d), (typeof(d_a), typeof(d_b), typeof(d_c), typeof(o_d))

cdef object some_float_value():
    return 2.0


@infer_types(None)
@cython.test_fail_if_path_exists('//DefNode//NameNode[@type.is_pyobject = True]')
@cython.test_assert_path_exists('//DefNode//NameNode[@type.is_pyobject]',
                                '//DefNode//NameNode[@type.is_pyobject = False]')
def double_loop():
    """
    >>> double_loop() == 1.0 * 10
    True
    """
    cdef int i
    d = 1.0
    for i in range(9):
        d += 1.0
    return d

@infer_types(None)
def safe_only():
    """
    >>> safe_only()
    """
    a = 1.0
    assert typeof(a) == "double", typeof(a)
    b = 1
    assert typeof(b) == "long", typeof(b)
    c = MyType()
    assert typeof(c) == "MyType", typeof(c)
    for i in range(10): pass
    assert typeof(i) == "long", typeof(i)
    d = 1
    res = ~d
    assert typeof(d) == "long", typeof(d)

    pyint_val: int = 5
    div_res = pyint_val / 7
    assert typeof(div_res) == ("double" if IS_LANGUAGE_LEVEL_3 else "Python object"), typeof(div_res)

    s = "abc"
    assert typeof(s) == "str object", (typeof(s), "str object")
    cdef str t = "def"
    assert typeof(t) == "str object", (typeof(t), "str object")

    # potentially overflowing arithmetic
    e = 1
    e += 1
    assert typeof(e) == "int object", typeof(e)
    f = 1
    res = f * 10
    assert typeof(f) == "int object", typeof(f)
    g = 1
    res = 10*(~g)
    assert typeof(g) == "int object", typeof(g)
    for j in range(10):
        res = -j
    assert typeof(j) == "int object", typeof(j)
    h = 1
    res = abs(h)
    assert typeof(h) == "int object", typeof(h)
    cdef int c_int = 1
    assert typeof(abs(c_int)) == "int", typeof(abs(c_int))

    # potentially overflowing arithmetic on the result of a selection
    for k in range(10):
        res = 2 * (k if c_int else 0)
    assert typeof(k) == "int object", typeof(k)
    for l in range(10):
        res = 2 * (l or 1)
    assert typeof(l) == "int object", typeof(l)
    for m in range(10):
        res = 2 * (c_int and m)
    assert typeof(m) == "int object", typeof(m)
    for n in range(10):
        res = 2 * max(n, 1, 2)
    assert typeof(n) == "int object", typeof(n)
    for o in range(10):
        res = 2 * min(1, o)
    assert typeof(o) == "int object", typeof(o)
    for p in range(10):
        res = 2 * (q := p)
    assert typeof(p) == "int object", typeof(p)
    assert typeof(q) == "int object", typeof(q)

    # only used in a condition or without arithmetic
    for r in range(10):
        res = 2 * (3 if r else 4)
    assert typeof(r) == "long", typeof(r)
    for t1 in range(10):
        res = 2 * (t1 in (1, 2, 3))
    assert typeof(t1) == "long", typeof(t1)
    for u in range(10):
        res = max(u, 1), min(u, 1), u or 1, u if u else 1
    assert typeof(u) == "long", typeof(u)

    # float can be inferred
    cdef float fl = 5.0
    from_fl = fl
    assert typeof(from_fl) == "float", typeof(from_fl)


@infer_types(None)
def safe_comprehensions():
    """
    >>> safe_comprehensions()
    """
    data = [1, 2, 3]

    # no arithmetic on the loop variable
    assert [typeof(a) for a in range(1)] == ["long"]
    assert [typeof(b) for b in range(len(data)) if b < 1] == ["Py_ssize_t"]
    assert [[typeof(d) for d in range(e)] for e in range(3)] == [[], ["long"], ["long", "long"]]
    assert {f: data[f] for f in range(3)} == {0: 1, 1: 2, 2: 3}

    # potentially overflowing arithmetic
    assert [typeof(g) for g in range(1) if g + 1] == ["int object"]
    assert [typeof(h) for h in range(len(data)) if h * 2 == 0] == ["int object"]
    assert {typeof(j) for j in range(1) if 1 << j} == {"int object"}
    assert {k: typeof(k) for k in range(1) if -k == 0} == {0: "int object"}
    assert [{typeof(l) for m in range(1) if l - m} for l in range(1, 2)] == [{"int object"}]

    # The comprehension has its own variable, even if the name is the same.
    for i in range(3): pass
    assert {i + 1 for i in range(3)} == {1, 2, 3}
    assert typeof(i) == "long", typeof(i)


@infer_types(None)
def safe_overflowing_comprehensions():
    """
    >>> expected = [2**i for i in range(70)]
    >>> as_list, as_set, as_dict, nested, condition, scaled, powers = safe_overflowing_comprehensions()
    >>> as_list == expected  or  as_list
    True
    >>> as_set == set(expected)  or  as_set
    True
    >>> as_dict == dict(zip(expected, expected))  or  as_dict
    True
    >>> nested == [[2**(i + j) for j in range(2)] for i in range(62, 65)]  or  nested
    True
    >>> condition == list(range(10, 70))  or  condition
    True
    >>> scaled
    [9223200000000000000, 9223286400000000000, 9223372800000000000]
    >>> powers
    [1, 10, 100, 1000]
    """
    return (
        [1 << i for i in range(70)],
        {1 << i for i in range(70)},
        {1 << i: 1 << i for i in range(70)},
        [[1 << (i + j) for j in range(2)] for i in range(62, 65)],
        [i for i in range(70) if (1 << i) > 1000],
        [day * 86400 * 10**9 for day in range(106750, 106753)],
        [10**i for i in range(4)],
    )


@infer_types(None)
def safe_overflowing_selection(c):
    """
    >>> for result in safe_overflowing_selection(True):
    ...     assert result == [2**i for i in range(1, 70)], result
    """
    cond, or_, and_, max_, min_, assigned = [], [], [], [], [], []
    for i in range(1, 70):
        cond.append(1 << (i if c else 0))
    for i in range(1, 70):
        or_.append(1 << (i or 1))
    for i in range(1, 70):
        and_.append(1 << (c and i))
    for i in range(1, 70):
        max_.append(1 << max(i, 1, 0))
    for i in range(1, 70):
        min_.append(1 << min(i, 100))
    for i in range(1, 70):
        assigned.append(1 << (j := i))
    return cond, or_, and_, max_, min_, assigned


@infer_types(None)
def safe_c_functions():
    """
    >>> safe_c_functions()
    """
    f = cfunc
    assert typeof(f) == 'int (*)(int) except? -1', typeof(f)
    assert 2 == f(1)

@infer_types(None)
def ptr_types():
    """
    >>> ptr_types()
    """
    cdef int a
    a_ptr = &a
    assert typeof(a_ptr) == "int *", typeof(a_ptr)
    a_ptr_ptr = &a_ptr
    assert typeof(a_ptr_ptr) == "int **", typeof(a_ptr_ptr)
    cdef int[1] b
    b_ref = b
    assert typeof(b_ref) == "int *", typeof(b_ref)
    ptr = &a
    ptr = b
    assert typeof(ptr) == "int *", typeof(ptr)

def const_types(const double x, double y, double& z):
    """
    >>> const_types(1, 1, 1)
    """
    a = x
    a = y
    a = z
    assert typeof(a) == "double", typeof(a)

@infer_types(None)
def args_tuple_keywords(*args, **kwargs):
    """
    >>> args_tuple_keywords(1,2,3, a=1, b=2)
    """
    assert typeof(args) == "tuple object", typeof(args)
    assert typeof(kwargs) == "dict object", typeof(kwargs)

@infer_types(None)
def args_tuple_keywords_reassign_same(*args, **kwargs):
    """
    >>> args_tuple_keywords_reassign_same(1,2,3, a=1, b=2)
    """
    assert typeof(args) == "tuple object", typeof(args)
    assert typeof(kwargs) == "dict object", typeof(kwargs)

    args = ()
    kwargs = {}

@infer_types(None)
def args_tuple_keywords_reassign_pyobjects(*args, **kwargs):
    """
    >>> args_tuple_keywords_reassign_pyobjects(1,2,3, a=1, b=2)
    """
    assert typeof(args) == "Python object", typeof(args)
    assert typeof(kwargs) == "Python object", typeof(kwargs)

    args = []
    kwargs = "test"

#                 / A -> AA -> AAA
# Base0 -> Base -
#                 \ B -> BB
# C -> CC

cdef class Base0: pass
cdef class Base(Base0): pass
cdef class A(Base): pass
cdef class AA(A): pass
cdef class AAA(AA): pass
cdef class B(Base): pass
cdef class BB(B): pass
cdef class C: pass
cdef class CC(C): pass

@infer_types(None)
def common_extension_type_base():
    """
    >>> common_extension_type_base()
    """
    x = A()
    x = AA()
    assert typeof(x) == "A", typeof(x)
    y = A()
    y = B()
    assert typeof(y) == "Base", typeof(y)
    z = AAA()
    z = BB()
    assert typeof(z) == "Base", typeof(z)
    w = A()
    w = CC()
    assert typeof(w) == "Python object", typeof(w)

cdef class AcceptsKeywords:
    def __init__(self, *args, **kwds):
        pass

@infer_types(None)
def constructor_call():
    """
    >>> constructor_call()
    """
    x = AcceptsKeywords(a=1, b=2)
    assert typeof(x) == "AcceptsKeywords", typeof(x)


@infer_types(None)
def large_literals():
    """
    >>> large_literals()
    """
    # It's only safe to infer small integer literals.
    a = 10
    b = 100000000000000000000000000000000
    assert typeof(a) == "long", typeof(a)
    assert typeof(b) == "int object", typeof(b)
    c, d = 10, 100000000000000000000000000000000
    assert typeof(c) == "long", typeof(c)
    assert typeof(d) == "int object", typeof(d)


class EmptyContextManager(object):
    def __enter__(self):
        return None
    def __exit__(self, *args):
        return 0

def with_statement():
    """
    >>> with_statement()
    Python object
    Python object
    """
    x = 1.0
    with EmptyContextManager() as x:
        print(typeof(x))
    print(typeof(x))
    return x

@cython.final
cdef class TypedContextManager(object):
    cpdef double __enter__(self):
        return 2.0
    def __exit__(self, *args):
        return 0

def with_statement_typed():
    """
    >>> with_statement_typed()
    double
    double
    2.0
    """
    x = 1.0
    with TypedContextManager() as x:
        print(typeof(x))
    print(typeof(x))
    return x

def with_statement_untyped():
    """
    >>> with_statement_untyped()
    Python object
    Python object
    2.0
    """
    x = 1.0
    cdef object t = TypedContextManager()
    with t as x:
        print(typeof(x))
    print(typeof(x))
    return x

def self_lookup(a):
    b = a
    b = b.foo(keyword=None)
    print(typeof(b))

# Regression test for trac #638.

def bar(foo):
    qux = foo
    quux = foo[qux.baz]


cdef enum MyEnum:
    enum_x = 1
    enum_y = 2

ctypedef long my_long
def test_int_typedef_inference():
    """
    >>> test_int_typedef_inference()
    """
    cdef long x = 1
    cdef my_long y = 2
    cdef long long z = 3
    assert typeof(x + y) == typeof(y + x) == 'my_long', typeof(x + y)
    assert typeof(y + z) == typeof(z + y) == 'long long', typeof(y + z)

from libc.stdint cimport int32_t, int64_t
def int64_long_sum():
    cdef long x = 1
    cdef int32_t x32 = 2
    cdef int64_t x64 = 3
    cdef unsigned long ux = 4
    assert typeof(x + x32) == typeof(x32 + x) == 'long', typeof(x + x32)
    assert typeof(x + x64) == typeof(x64 + x) == 'int64_t', typeof(x + x64)
    # The correct answer here is either unsigned long or int64_t, depending on
    # whether sizeof(long) == 64 or not.  Incorrect signedness is probably
    # preferable to incorrect width.
    assert typeof(ux + x64) == typeof(x64 + ux) == 'int64_t', typeof(ux + x64)


cdef class InferInProperties:
    """
    >>> InferInProperties().x
    ('double', 'str object', 'MyEnum', 'MyEnum')
    """
    cdef MyEnum attr
    def __cinit__(self):
        self.attr = enum_x

    property x:
        def __get__(self):
            a = 1.0
            b = u'abc'
            c = self.attr
            d = enum_y
            c = d
            return typeof(a), typeof(b), typeof(c), typeof(d)

cdef class WithMethods:
    cdef int offset
    def __init__(self, offset):
        self.offset = offset
    cpdef int one_arg(self, int x):
        return x + self.offset
    cpdef int default_arg(self, int x, int y=0):
        return x + y + self.offset


def test_bound_methods():
  """
  >>> test_bound_methods()
  """
  o = WithMethods(10)
  assert typeof(o) == 'WithMethods', typeof(o)

  one_arg = o.one_arg
  assert one_arg(2) == 12, one_arg(2)

  default_arg = o.default_arg
  assert default_arg(2) == 12, default_arg(2)
  assert default_arg(2, 3) == 15, default_arg(2, 2)


def test_builtin_max():
    """
    # builtin max is slightly complicated because it gets transformed to EvalWithTempExprNode
    # See https://github.com/cython/cython/issues/4155
    >>> test_builtin_max()
    """
    class C:
        a = 2
        def get_max(self):
            a = max(self.a, self.a)
            assert typeof(a) == "Python object", typeof(a)
    C().get_max()


def variable_with_name_of_type_builtin():
    """
    >>> variable_with_name_of_type_builtin()
    ([], 'abcabc')
    """
    # Names like 'list.append' refer to the type and must be inferred as such,
    # but a simple variable called 'list' is not the same and used to break type inference.
    # See https://github.com/cython/cython/issues/6835
    rest_list = []
    list = []  # note: same name as type of value
    list += rest_list
    list = list + rest_list
    assert typeof(list) == 'list object', typeof(list)

    rest_str = "abc"
    str = ""
    str += rest_str
    str = str + rest_str
    assert typeof(str) == 'str object', typeof(str)

    return list, str

cdef class SomeExtType:
    cdef SomeExtType get(self):
        return self

def variable_with_name_of_type_exttype(SomeExtType x):
    """
    >>> x = SomeExtType()
    >>> res = variable_with_name_of_type_exttype(x)
    >>> res == x
    True
    """
    SomeExtType = x
    SomeExtType = SomeExtType.get()
    assert typeof(SomeExtType) == "SomeExtType", typeof(SomeExtType)
    return SomeExtType

def type_bitwise_or(actually_run_it, type t1, type t2):
    """
    >>> import sys
    >>> type_bitwise_or(sys.version_info >= (3, 10), list, int)
    """
    if actually_run_it:
        t3 = t1 | t2
    # Generic object, not "type"
    assert typeof(t3) == "Python object", typeof(t3)


def resolve_circular_dependencies(ints: list[int]):
    """
    >>> resolve_circular_dependencies([])
    Python object
    0
    >>> resolve_circular_dependencies([0, 1, 2])
    Python object
    4
    >>> resolve_circular_dependencies([0, 1, 2, 5, 12, 16])
    Python object
    28
    """
    # Modelled after FlowControl.check_definitions().
    a: int = 0
    i: object = 1
    i_state = a
    for value in ints:
        i_state = i_state & ~value
        if value > 5:
            i_state |= value
        else:
            i_state |= i
        i <<= 1

    print(typeof(i_state))
    return i_state
