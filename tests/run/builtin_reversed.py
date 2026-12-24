# cython: language_level=3
# mode: run
# tag: pure3.7, pep526, pep484

import cython

# pypy has different TypeError message
def test_no_argument():
    """
    >>> test_no_argument()  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...
    """
    reversed()

def test_empty():
    """
    >>> test_empty()
    """
    for l in reversed(()):
        print(l, cython.typeof(l))

# pypy has different TypeError message
def test_noniterable():
    """
    >>> test_noniterable()  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...
    """
    for l in reversed(1):
        print(l, cython.typeof(l))

def test_missing_type(l1):
    """
    >>> test_missing_type([1, 2])
    2 Python object
    1 Python object
    """
    for l in reversed(l1):
        print(l, cython.typeof(l) if cython.compiled else 'Python object')

def test_c_type():
    """
    >>> test_c_type()
    2 int
    1 int
    """
    l1: list[cython.int] = [1, 2]
    for l in reversed(l1):
        print(l, cython.typeof(l))

def test_bytes(b: bytes):
    """
    >>> test_bytes(b'abc')
    99 unsigned char
    98 unsigned char
    97 unsigned char
    99 unsigned char
    98 unsigned char
    97 unsigned char
    """
    for l in reversed(b):
        print(l, cython.typeof(l) if cython.compiled else 'unsigned char')
    for l in reversed(b'abc'):
        print(l, cython.typeof(l) if cython.compiled else 'unsigned char')

def test_str(s: str):
    """
    >>> test_str('abc')
    c Py_UCS4
    b Py_UCS4
    a Py_UCS4
    c Py_UCS4
    b Py_UCS4
    a Py_UCS4
    """
    for l in reversed(s):
        print(l, cython.typeof(l) if cython.compiled else 'Py_UCS4')
    for l in reversed('abc'):
        print(l, cython.typeof(l) if cython.compiled else 'Py_UCS4')

# pypy has different TypeError message
def test_set(s: set[int]):
    """
    >>> test_set(set({1, 2, 3}))  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...
    """
    for l in reversed(s):
        print(l, cython.typeof(l))

@cython.cclass
class A:
    pass

@cython.cclass
class B(A):
    pass

def test_common_type1():
    """
    >>> test_common_type1()
    1 A
    0 A
    """
    l1: tuple[A, B] = (A(), B())  # Common type: A
    for l in reversed(l1):
        # Python iterates: B A, compiled iterates: A A
        print(l1.index(l), cython.typeof(l) if cython.compiled else 'A')

def test_common_type2():
    """
    >>> test_common_type2()
    1 A
    0 A
    """
    l2: tuple[B, A] = (B(), A())  # Common type: A
    for l in reversed(l2):
        # Python iterates: B A, compiled iterates: A A
        print(l2.index(l), cython.typeof(l) if cython.compiled else 'A')

def test_common_type3():
    """
    >>> test_common_type3()
    1 B
    0 B
    """
    l3: tuple[B, B] = (B(), B())  # Common type: B
    for l in reversed(l3):
        print(l3.index(l), cython.typeof(l))

def test_common_type4():
    """
    >>> test_common_type4()
    1 Python object
    0 Python object
    """
    l4: tuple[A, int] = (A(), 5)  # Common type: python object
    for l in reversed(l4):
        # Python iterates: A 5, compiled iterates: Python object Python object
        print(l4.index(l), cython.typeof(l) if cython.compiled else 'Python object')

def _reversed(l):
    return "Custom reversed"

def test_overriden_reversed():
    """
    >>> test_overriden_reversed()
    """
    l = []
    reversed = _reversed
    assert reversed(l) == "Custom reversed", reversed(l)

def test_zip():
    """
    >>> test_zip()
    ('aa', 'bb') tuple[str object,str object] object
    ('a', 'b') tuple[str object,str object] object
    """
    l1: list[str] = ['a', 'aa']
    l2: list[str] = ['b', 'bb']
    for l in zip(reversed(l1), reversed(l2)):
        print(l, cython.typeof(l) + ('[str object,str object] object' if not cython.compiled else ''))

def test_dict():
    """
    >>> test_dict()
    int int
    int int
    int
    int
    int
    int
    """
    d: dict[cython.int, cython.int] = {1: 2, 3: 4}
    for k, v in reversed(d.items()):
        print(cython.typeof(k), cython.typeof(v))
    for key in reversed(d.keys()):
        print(cython.typeof(key))
    for val in reversed(d.values()):
        print(cython.typeof(key))

def test_infer_for_loop_variables():
    """
    >>> test_infer_for_loop_variables()
    2 b int str object
    1 a int str object
    """
    l: list[tuple[cython.int, str]] = [(1, 'a'), (2, 'b')]
    for i, ch in reversed(l):
        print(i, ch, cython.typeof(i), cython.typeof(ch) + (' object' if not cython.compiled else ''))
