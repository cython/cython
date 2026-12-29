import functools
cimport cython


def generator():
    yield 2
    yield 1
    yield 3


def returns_set():
    return {"foo", "bar", "baz"}


def returns_tuple():
    return (1, 2, 3, 0)


@cython.test_fail_if_path_exists("//SimpleCallNode")
def sorted_arg(x):
    """
    >>> a = [3, 2, 1]
    >>> sorted_arg(a)
    [1, 2, 3]
    >>> a
    [3, 2, 1]
    >>> sorted(generator())
    [1, 2, 3]
    >>> sorted(returns_set())
    ['bar', 'baz', 'foo']
    >>> sorted(returns_tuple())
    [0, 1, 2, 3]
    >>> sorted(object())
    Traceback (most recent call last):
    TypeError: 'object' object is not iterable
    """
    return sorted(x)


@cython.test_assert_path_exists(
    "//PyMethodCallNode",
)
@cython.test_fail_if_path_exists(
    "//GeneralCallNode",
    "//SimpleCallNode",
)
def sorted_arg_with_key(x):
    """
    >>> a = [3, 2, 1]
    >>> sorted_arg_with_key(a)
    [3, 2, 1]
    >>> a
    [3, 2, 1]
    >>> sorted_arg_with_key(generator())
    [3, 2, 1]
    >>> sorted_arg_with_key(returns_tuple())
    [3, 2, 1, 0]
    >>> sorted_arg_with_key(object())
    Traceback (most recent call last):
    TypeError: 'object' object is not iterable
    """
    return sorted(x, key=lambda x: -x)


@cython.test_fail_if_path_exists("//YieldExprNode",
                                 "//NoneCheckNode")
@cython.test_assert_path_exists(
    "//InlinedGeneratorExpressionNode",
    "//SortedListNode",
)
def sorted_genexp():
    """
    >>> sorted_genexp()
    [1, 4, 9, 16, 25, 36, 49, 64, 81, 100]
    """
    return sorted(i*i for i in range(10,0,-1))


@cython.test_fail_if_path_exists("//YieldExprNode",
                                 "//NoneCheckNode")
@cython.test_assert_path_exists(
    "//ComprehensionNode",
    "//SortedListNode",
)
def sorted_listcomp():
    """
    >>> sorted_listcomp()
    [1, 4, 9, 16, 25, 36, 49, 64, 81, 100]
    """
    return sorted([i*i for i in range(10,0,-1)])


@cython.test_fail_if_path_exists("//SimpleCallNode//SimpleCallNode")
@cython.test_assert_path_exists(
    "//SimpleCallNode/NameNode[@name = 'range']",
    "//SortedListNode",
)
def sorted_list_of_range():
    """
    >>> sorted_list_of_range()
    [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    """
    return sorted(list(range(10,0,-1)))


@cython.test_fail_if_path_exists("//SimpleCallNode")
@cython.test_assert_path_exists(
    "//ListNode",
    "//SortedListNode",
)
def sorted_list_literal():
    """
    >>> sorted_list_literal()
    [1, 1, 2, 2, 3, 3]
    """
    return sorted([3, 1, 2] * 2)


@cython.test_fail_if_path_exists("//SimpleCallNode")
@cython.test_assert_path_exists(
    "//ListNode",
    "//SortedListNode",
)
def sorted_tuple_literal():
    """
    >>> sorted_tuple_literal()
    [1, 1, 2, 2, 3, 3]
    """
    return sorted((1, 3, 2) * 2)


@cython.test_fail_if_path_exists("//SimpleCallNode")
@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiCallNode[@function.cname = '__Pyx_PySequence_ListKeepNew']",
)
def sorted_or_empty_list(x):
    # See https://github.com/cython/cython/issues/7957
    # Non-trivial expressions do not trivially expose their type.
    """
    >>> class AttrHolder:
    ...     methods = None

    >>> holder = AttrHolder()
    >>> sorted_or_empty_list(holder)
    []

    >>> holder.methods = [3, 1, 2]
    >>> sorted_or_empty_list(holder)
    [1, 2, 3]
    """
    return sorted(x.methods or [])


@cython.test_fail_if_path_exists("//SimpleCallNode")
@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiCallNode[@function.cname = '__Pyx_PySequence_ListKeepNew']",
)
def sorted_or_empty_list_known_type(x: list):
    """
    >>> sorted_or_empty_list_known_type([])
    []
    >>> sorted_or_empty_list_known_type([3, 1, 2])
    [1, 2, 3]
    """
    return sorted(x or [])


@cython.test_fail_if_path_exists(
    "//SimpleCallNode",
    "//PythonCapiCallNode[@function.cname = '__Pyx_PySequence_ListKeepNew']",
)
@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiCallNode[@function.cname = 'PySequence_List']",
)
def sorted_or_empty_non_list(x: tuple):
    """
    >>> sorted_or_empty_non_list(())
    []
    >>> sorted_or_empty_non_list((3, 1, 2))
    [1, 2, 3]
    """
    return sorted(x or ())


@cython.test_fail_if_path_exists("//SimpleCallNode")
def sorted_in_loop(L: list, repeat: cython.int, raise_at: cython.int = -1):
    # See https://github.com/cython/cython/issues/6496
    """
    >>> L = [3, 1, 2]
    >>> sorted_in_loop(L, 3)
    OK: [1, 2, 3] [1, 2, 3]
    OK: [1, 2, 3] [1, 2, 3]
    OK: [1, 2, 3] [1, 2, 3]
    [1, 2, 3]
    >>> L
    [3, 1, 2]

    >>> L = [3, 1, 2]
    >>> sorted_in_loop(L, 1)
    OK: [1, 2, 3] [1, 2, 3]
    [1, 2, 3]
    >>> L
    [3, 1, 2]

    >>> L = [3, 1, 2]
    >>> sorted_in_loop(L, 5, raise_at=2)
    OK: [1, 2, 3] [1, 2, 3]
    OK: [1, 2, 3] [1, 2, 3]
    EX: [1, 2, 3] [1, 2, 3]
    OK: [1, 2, 3] [1, 2, 3]
    OK: [1, 2, 3] [1, 2, 3]
    [1, 2, 3]
    >>> L
    [3, 1, 2]
    """
    for i in range(repeat):
        try:
            if i == raise_at:
                raise ValueError
            L = sorted(L)
            print(f"OK: {sorted(L)} {L}")
        except ValueError:
            L = sorted(L)
            print(f"EX: {sorted(L)} {L}")
    return L

def infer_c_type():
    """
    >>> infer_c_type()
    simple:
    (1, 'int')
    (2, 'int')
    reverse:
    (2, 'int')
    (1, 'int')
    key:
    (2, 'int')
    (1, 'int')
    reverse,key:
    (1, 'int')
    (2, 'int')
    """
    l1: list[cython.int] = [2, 1]
    print("simple:")
    for l in sorted(l1):
        print(l, cython.typeof(l))
    print("reverse:")
    for ll in sorted(l1, reverse=True):
        print(ll, cython.typeof(ll))
    print("key:")
    for lll in sorted(l1, key=lambda x: -1 * x):
        print(lll, cython.typeof(lll))
    print("reverse,key:")
    for llll in sorted(l1, key=lambda x: -1 * x, reverse=True):
        print(llll, cython.typeof(llll))

def infer_bytes(b: bytes):
    """
    >>> infer_bytes(b'cba')
    simple variable:
    (97, 'unsigned char')
    (98, 'unsigned char')
    (99, 'unsigned char')
    simple literal:
    (97, 'unsigned char')
    (98, 'unsigned char')
    (99, 'unsigned char')
    variable reverse:
    (99, 'unsigned char')
    (98, 'unsigned char')
    (97, 'unsigned char')
    literal reverse:
    (99, 'unsigned char')
    (98, 'unsigned char')
    (97, 'unsigned char')
    key variable:
    (99, 'unsigned char')
    (98, 'unsigned char')
    (97, 'unsigned char')
    key literal:
    (99, 'unsigned char')
    (98, 'unsigned char')
    (97, 'unsigned char')
    reverse,key variable:
    (97, 'unsigned char')
    (98, 'unsigned char')
    (99, 'unsigned char')
    reverse,key literal:
    (97, 'unsigned char')
    (98, 'unsigned char')
    (99, 'unsigned char')
    """
    print("simple variable:")
    for l1 in sorted(b):
        print(l1, cython.typeof(l1))
    print("simple literal:")
    for l2 in sorted(b'cba'):
        print(l2, cython.typeof(l2))
    print("variable reverse:")
    for l3 in sorted(b, reverse=True):
        print(l3, cython.typeof(l3))
    print("literal reverse:")
    for l4 in sorted(b'cba', reverse=True):
        print(l4, cython.typeof(l4))
    print("key variable:")
    for l5 in sorted(b, key=lambda x: -1 * x):
        print(l5, cython.typeof(l5))
    print("key literal:")
    for l6 in sorted(b'cba', key=lambda x: -1 * x):
        print(l6, cython.typeof(l6))
    print("reverse,key variable:")
    for l7 in sorted(b, key=lambda x: -1 * x, reverse=True):
        print(l7, cython.typeof(l7))
    print("reverse,key literal:")
    for l8 in sorted(b'cba', key=lambda x: -1 * x, reverse=True):
        print(l8, cython.typeof(l8))

def infer_str(s: str):
    """
    >>> infer_str('cba')
    simple variable:
    ('a', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('c', 'Py_UCS4')
    simple literal:
    ('a', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('c', 'Py_UCS4')
    variable reverse:
    ('c', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('a', 'Py_UCS4')
    literal reverse:
    ('c', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('a', 'Py_UCS4')
    key variable:
    ('c', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('a', 'Py_UCS4')
    key literal:
    ('c', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('a', 'Py_UCS4')
    reverse,key variable:
    ('a', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('c', 'Py_UCS4')
    reverse,key literal:
    ('a', 'Py_UCS4')
    ('b', 'Py_UCS4')
    ('c', 'Py_UCS4')
    """
    print("simple variable:")
    for l1 in sorted(s):
        print(l1, cython.typeof(l1))
    print("simple literal:")
    for l2 in sorted('cba'):
        print(l2, cython.typeof(l2))
    print("variable reverse:")
    for l3 in sorted(s, reverse=True):
        print(l3, cython.typeof(l3))
    print("literal reverse:")
    for l4 in sorted('cba', reverse=True):
        print(l4, cython.typeof(l4))
    print("key variable:")
    for l5 in sorted(s, key=lambda x: -1 * ord(x)):
        print(l5, cython.typeof(l5))
    print("key literal:")
    for l6 in sorted('cba', key=lambda x: -1 * ord(x)):
        print(l6, cython.typeof(l6))
    print("reverse,key variable:")
    for l7 in sorted(s, reverse=True, key=lambda x: -1 * ord(x)):
        print(l7, cython.typeof(l7))
    print("reverse,key literal:")
    for l8 in sorted('cba', reverse=True, key=lambda x: -1 * ord(x)):
        print(l8, cython.typeof(l8))

def test_infer_for_loop_variables():
    """
    >>> test_infer_for_loop_variables()
    (1, 'a', 'int', 'str object')
    (2, 'b', 'int', 'str object')
    (2, 'b', 'int', 'str object')
    (1, 'a', 'int', 'str object')
    """
    l: list[tuple[cython.int, str]] = [(1, 'a'), (2, 'b')]
    for i1, ch1 in sorted(l):
        print(i1, ch1, cython.typeof(i1), cython.typeof(ch1))
    for i2, ch2 in sorted(l, reverse=True):
        print(i2, ch2, cython.typeof(i2), cython.typeof(ch2))

@functools.total_ordering
cdef class A:
    # A < B
    def __lt__(self, other):
        return True

    def __eq__(self, other):
        return id(self) == id(other)

@functools.total_ordering
cdef class B(A):
    # A < B
    def __lt__(self, other):
        return False

def infer_common_type1():
    """
    >>> infer_common_type1()
    (0, 'A')
    (1, 'A')
    (1, 'A')
    (0, 'A')
    """
    l1: tuple[A, B] = (A(), B())  # Common type: A
    for l in sorted(l1):
        # Python iterates: B A, compiled iterates: A A
        print(l1.index(l), cython.typeof(l))
    for ll in sorted(l1, reverse=True):
        # Python iterates: B A, compiled iterates: A A
        print(l1.index(ll), cython.typeof(ll))

def infer_common_type2():
    """
    >>> infer_common_type2()
    (1, 'A')
    (0, 'A')
    (0, 'A')
    (1, 'A')
    """
    l2: tuple[B, A] = (B(), A())  # Common type: A
    for l in sorted(l2):
        # Python iterates: B A, compiled iterates: A A
        print(l2.index(l), cython.typeof(l))
    for ll in sorted(l2, reverse=True):
        # Python iterates: B A, compiled iterates: A A
        print(l2.index(ll), cython.typeof(ll))

def infer_common_type3():
    """
    >>> infer_common_type3()
    (0, 'B')
    (1, 'B')
    (0, 'B')
    (1, 'B')
    """
    l3: tuple[B, B] = (B(), B())  # Common type: B
    for l in sorted(l3):
        print(l3.index(l), cython.typeof(l))
    for ll in sorted(l3, reverse=True):
        print(l3.index(ll), cython.typeof(ll))

def infer_common_type4():
    """
    >>> infer_common_type4()
    (0, 'Python object')
    (1, 'Python object')
    (1, 'Python object')
    (0, 'Python object')
    """
    l4: tuple[A, int] = (A(), 5)  # Common type: python object
    for l in sorted(l4):
        # Python iterates: A 5, compiled iterates: Python object Python object
        print(l4.index(l), cython.typeof(l))
    for ll in sorted(l4, reverse=True):
        # Python iterates: A 5, compiled iterates: Python object Python object
        print(l4.index(ll), cython.typeof(ll))

def _sorted(l):
    return "Custom sorted"

def test_overriden_sorted():
    """
    >>> test_overriden_sorted()
    """
    l = []
    sorted = _sorted
    assert sorted(l) == "Custom sorted", sorted(l)

def test_dict():
    """
    >>> test_dict()
    (1, 2, 'int', 'int')
    (3, 4, 'int', 'int')
    (1, 'int')
    (3, 'int')
    (2, 'int')
    (4, 'int')
    """
    d: dict[cython.int, cython.int] = {1: 2, 3: 4}
    for k, v in sorted(d.items()):
        print(k, v, cython.typeof(k), cython.typeof(v))
    for key in sorted(d.keys()):
        print(key, cython.typeof(key))
    for val in sorted(d.values()):
        print(val, cython.typeof(key))

def test_infer_for_loop_variables():
    """
    >>> test_infer_for_loop_variables()
    (1, 'a', 'int', 'str object')
    (2, 'b', 'int', 'str object')
    """
    l: list[tuple[cython.int, str]] = [(1, 'a'), (2, 'b')]
    for i, ch in sorted(l):
        print(i, ch, cython.typeof(i), cython.typeof(ch) + (' object' if not cython.compiled else ''))
