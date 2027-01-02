# tag: gh6302

cimport cython

cdef extern from *:
    const Py_ssize_t PY_SSIZE_T_MIN
    const Py_ssize_t PY_SSIZE_T_MAX

SSIZE_T_MAX = PY_SSIZE_T_MAX
SSIZE_T_MIN = PY_SSIZE_T_MIN


b_a = b'a'
b_b = b'b'

fake_none = object()


### .startswith()

@cython.test_assert_path_exists(
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchLiteral']",
)
@cython.test_fail_if_path_exists(
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
    "//SimpleCallNode",
)
def bytes_literal_affixes(bytes s):
    r"""
    >>> bytes_literal_affixes(b'')
    (False, False, True, True)
    >>> bytes_literal_affixes(b'a')
    (False, False, True, True)
    >>> bytes_literal_affixes(b'a\x00')
    (True, True, True, True)
    >>> bytes_literal_affixes(b'a\x00b')
    (True, False, True, True)
    >>> bytes_literal_affixes(b'ba\x00')
    (False, True, True, True)
    >>> bytes_literal_affixes(None)
    Traceback (most recent call last):
    ...
    AttributeError: 'NoneType' object has no attribute 'startswith'
    """
    return s.startswith(b'a\x00'), s.endswith(b'a\x00'), s.startswith(b''), s.endswith(b'')


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_Tailmatch']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_startswith(bytes s, sub, start=None, stop=None):
    """
    >>> bytes_startswith(b_a, b_a)
    True
    >>> bytes_startswith(b_a+b_b, b_a)
    True
    >>> bytes_startswith(b_a, b_b)
    False
    >>> bytes_startswith(b_a+b_b, b_b)
    False
    >>> bytes_startswith(b_a, (b_a, b_b))
    True
    >>> bytes_startswith(b_a, b_a, 1)
    False
    >>> bytes_startswith(b_a, b_a, 0, 0)
    False
    >>> bytes_startswith(b_a+b_b, bytearray(b_a))
    True
    >>> bytes_startswith(b_a+b_b, bytearray(b_b))
    False
    >>> bytes_startswith(b_a, b_a, fake_none)
    True
    >>> bytes_startswith(b_a, b_b, fake_none)
    False
    >>> bytes_startswith(b_a, b_a, fake_none, fake_none)
    True
    >>> bytes_startswith(b_a, b_a, fake_none, 0)
    False
    >>> bytes_startswith(b_a, b_a, 0, fake_none)
    True
    >>> bytes_startswith(b_a, b_a, 1, fake_none)
    False
    """

    if start is None:
      return s.startswith(sub)
    elif start is fake_none and stop is fake_none:
      return s.startswith(sub, None, None)
    elif start is fake_none:
      if stop is None:
        return s.startswith(sub, None)
      else:
        return s.startswith(sub, None, stop)
    elif stop is fake_none:
      return s.startswith(sub, start, None)
    elif stop is None:
      return s.startswith(sub, start)
    else:
      return s.startswith(sub, start, stop)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def startswith_bytes_ab_space(s: bytes, start=None, end=None):
    """
    >>> def test_startswith_bytes_ab_space(s, start, end):
    ...     py = s.startswith(b'ab ', start, end)
    ...     cy = startswith_bytes_ab_space(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_bytes_ab_space(b'ab cd ef', None, None)
    True
    >>> test_startswith_bytes_ab_space(b'xyz', None, None)
    False
    >>> test_startswith_bytes_ab_space(b'ab cd ef', 1, None)
    False
    """
    return s.startswith(b'ab ', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def startswith_bytes_cd(s: bytes, start=None, end=None):
    """
    >>> def test_startswith_bytes_cd(s, start, end):
    ...     py = s.startswith(b'cd', start, end)
    ...     cy = startswith_bytes_cd(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_bytes_cd(b'cd ef', None, None)
    True
    >>> test_startswith_bytes_cd(b'ab cd ef', None, None)
    False
    >>> test_startswith_bytes_cd(b'ab cd ef', 3, None)
    True
    """
    return s.startswith(b'cd', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def startswith_bytes_empty(s: bytes, start=None, end=None):
    """
    >>> def test_startswith_bytes_empty(s, start, end):
    ...     py = s.startswith(b'', start, end)
    ...     cy = startswith_bytes_empty(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_bytes_empty(b'ab cd ef', None, None)
    True
    >>> test_startswith_bytes_empty(b'', None, None)
    True
    >>> test_startswith_bytes_empty(b'ab cd ef', 3, 3)
    True
    """
    return s.startswith(b'', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchTuple']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def startswith_bytes_tuple(s: bytes, start=None, end=None):
    """
    >>> def test_startswith_bytes_tuple(s, start, end):
    ...     py = s.startswith((b'xx', b'ab'), start, end)
    ...     cy = startswith_bytes_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_bytes_tuple(b'ab cd ef', None, None)
    True
    >>> test_startswith_bytes_tuple(b'xyz', None, None)
    False
    >>> test_startswith_bytes_tuple(b'xx!', 0, 2)
    True
    """
    return s.startswith((b'xx', b'ab'), start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchTuple']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def startswith_bytes_empty_tuple(s: bytes, start=None, end=None):
    """
    >>> def test_startswith_bytes_empty_tuple(s, start, end):
    ...     py = s.startswith((), start, end)
    ...     cy = startswith_bytes_empty_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_bytes_empty_tuple(b'ab cd ef', None, None)
    False
    >>> test_startswith_bytes_empty_tuple(b'', None, None)
    False
    >>> test_startswith_bytes_empty_tuple(b'ab cd ef', 0, 0)
    False
    """
    return s.startswith((), start, end)


### .endswith()

@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_Tailmatch']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_endswith(bytes s, sub, start=None, stop=None):
    """
    >>> bytes_endswith(b_a, b_a)
    True
    >>> bytes_endswith(b_b+b_a, b_a)
    True
    >>> bytes_endswith(b_a, b_b)
    False
    >>> bytes_endswith(b_b+b_a, b_b)
    False
    >>> bytes_endswith(b_a, (b_a, b_b))
    True
    >>> bytes_endswith(b_a, b_a, 1)
    False
    >>> bytes_endswith(b_a, b_a, 0, 0)
    False
    >>> bytes_endswith(b_a+b_a, bytearray(b_a))
    True
    >>> bytes_endswith(b_a+b_a, bytearray(b_b))
    False
    """

    if start is None:
      return s.endswith(sub)
    elif stop is None:
      return s.endswith(sub, start)
    else:
      return s.endswith(sub, start, stop)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def endswith_bytes_ef(s: bytes, start=None, end=None):
    """
    >>> def test_endswith_bytes_ef(s, start, end):
    ...     py = s.endswith(b'ef', start, end)
    ...     cy = endswith_bytes_ef(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_bytes_ef(b'ab cd ef', None, None)
    True
    >>> test_endswith_bytes_ef(b'xyz', None, None)
    False
    >>> test_endswith_bytes_ef(b'ab cd ef', 0, 5)
    False
    """
    return s.endswith(b'ef', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def endswith_bytes_cd_space(s: bytes, start=None, end=None):
    """
    >>> def test_endswith_bytes_cd_space(s, start, end):
    ...     py = s.endswith(b'cd ', start, end)
    ...     cy = endswith_bytes_cd_space(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_bytes_cd_space(b'ab cd ', None, None)
    True
    >>> test_endswith_bytes_cd_space(b'ab cd ef', None, None)
    False
    >>> test_endswith_bytes_cd_space(b'ab cd ef', 0, 6)
    True
    """
    return s.endswith(b'cd ', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchSingle']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def endswith_bytes_empty(s: bytes, start=None, end=None):
    """
    >>> def test_endswith_bytes_empty(s, start, end):
    ...     py = s.endswith(b'', start, end)
    ...     cy = endswith_bytes_empty(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_bytes_empty(b'xyz', None, None)
    True
    >>> test_endswith_bytes_empty(b'', None, None)
    True
    >>> test_endswith_bytes_empty(b'ab cd ef', 0, 0)
    True
    >>> test_endswith_bytes_empty(None, 0, 0)
    Traceback (most recent call last):
    AttributeError: 'NoneType' object has no attribute 'endswith'
    """
    return s.endswith(b'', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchTuple']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def endswith_bytes_tuple(s: bytes, start=None, end=None):
    """
    >>> def test_endswith_bytes_tuple(s, start, end):
    ...     py = s.endswith((b'xx', b'ef'), start, end)
    ...     cy = endswith_bytes_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_bytes_tuple(b'ab cd ef', None, None)
    True
    >>> test_endswith_bytes_tuple(b'xyz', None, None)
    False
    >>> test_endswith_bytes_tuple(b'ab cd ef', 0, 5)
    False
    """
    return s.endswith((b'xx', b'ef'), start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyBytes_TailmatchTuple']",
)
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def endswith_bytes_empty_tuple(s: bytes, start=None, end=None):
    """
    >>> def test_endswith_bytes_empty_tuple(s, start, end):
    ...     py = s.endswith((), start, end)
    ...     cy = endswith_bytes_empty_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_bytes_empty_tuple(b'ab cd ef', None, None)
    False
    >>> test_endswith_bytes_empty_tuple(b'', None, None)
    False
    >>> test_endswith_bytes_empty_tuple(b'ab cd ef', 0, 0)
    False
    >>> test_endswith_bytes_empty_tuple(None, 0, 0)
    Traceback (most recent call last):
    AttributeError: 'NoneType' object has no attribute 'endswith'
    """
    return s.endswith((), start, end)


### .find()

def bytes_find(bytes s, sub, start=None, stop=None):
    """
    >>> bytes_find(b_a, b_a)
    0
    >>> bytes_find(b_a+b_b, b_a)
    0
    >>> bytes_find(b_a, b_b)
    -1
    >>> bytes_find(b_a+b_b, b_b)
    1
    >>> bytes_find(b_a, b_a, 1)
    -1
    >>> bytes_find(b_a, b_a, 0, 0)
    -1
    >>> bytes_find(b_a, b_a, fake_none)
    0
    >>> bytes_find(b_a, b_b, fake_none)
    -1
    >>> bytes_find(b_a, b_a, fake_none, fake_none)
    0
    >>> bytes_find(b_a, b_a, fake_none, 0)
    -1
    >>> bytes_find(b_a, b_a, 0, fake_none)
    0
    >>> bytes_find(b_a, b_a, 1, fake_none)
    -1
    """

    if start is None:
      return s.find(sub)
    elif start is fake_none and stop is fake_none:
      return s.find(sub, None, None)
    elif start is fake_none:
      if stop is None:
        return s.find(sub, None)
      else:
        return s.find(sub, None, stop)
    elif stop is fake_none:
      return s.find(sub, start, None)
    elif stop is None:
      return s.find(sub, start)
    else:
      return s.find(sub, start, stop)


### .decode()

@cython.test_assert_path_exists(
    "//PythonCapiCallNode")
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_decode(bytes s, start=None, stop=None):
    """
    >>> s = b_a+b_b+b_a+b_a+b_b
    >>> print(bytes_decode(s))
    abaab

    >>> print(bytes_decode(s, 2))
    aab
    >>> print(bytes_decode(s, -3))
    aab

    >>> print(bytes_decode(s, None, 4))
    abaa
    >>> print(bytes_decode(s, None, 400))
    abaab
    >>> print(bytes_decode(s, None, -2))
    aba
    >>> print(bytes_decode(s, None, -4))
    a
    >>> print(bytes_decode(s, None, -5))
    <BLANKLINE>
    >>> print(bytes_decode(s, None, -200))
    <BLANKLINE>

    >>> print(bytes_decode(s, 2, 5))
    aab
    >>> print(bytes_decode(s, 2, 500))
    aab
    >>> print(bytes_decode(s, 2, -1))
    aa
    >>> print(bytes_decode(s, 2, -3))
    <BLANKLINE>
    >>> print(bytes_decode(s, 2, -300))
    <BLANKLINE>
    >>> print(bytes_decode(s, -3, -1))
    aa
    >>> print(bytes_decode(s, -300, 300))
    abaab
    >>> print(bytes_decode(s, -300, -4))
    a
    >>> print(bytes_decode(s, -300, -5))
    <BLANKLINE>
    >>> print(bytes_decode(s, -300, -6))
    <BLANKLINE>
    >>> print(bytes_decode(s, -300, -500))
    <BLANKLINE>
    >>> print(bytes_decode(s, SSIZE_T_MIN, SSIZE_T_MIN))
    <BLANKLINE>
    >>> print(bytes_decode(s, SSIZE_T_MIN, SSIZE_T_MAX))
    abaab
    >>> print(bytes_decode(s, SSIZE_T_MAX, SSIZE_T_MIN))
    <BLANKLINE>
    >>> print(bytes_decode(s, SSIZE_T_MAX, SSIZE_T_MAX))
    <BLANKLINE>

    >>> s[:'test']                       # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError:...
    >>> print(bytes_decode(s, 'test'))   # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError:...
    >>> print(bytes_decode(s, None, 'test'))    # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError:...
    >>> print(bytes_decode(s, 'test', 'test'))  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError:...

    >>> print(bytes_decode(None))
    Traceback (most recent call last):
    AttributeError: 'NoneType' object has no attribute 'decode'
    >>> print(bytes_decode(None, 1))
    Traceback (most recent call last):
    TypeError: 'NoneType' object is not subscriptable
    >>> print(bytes_decode(None, None, 1))
    Traceback (most recent call last):
    TypeError: 'NoneType' object is not subscriptable
    >>> print(bytes_decode(None, 0, 1))
    Traceback (most recent call last):
    TypeError: 'NoneType' object is not subscriptable
    """
    if start is None:
        if stop is None:
            return s.decode('utf8')
        else:
            return s[:stop].decode('utf8')
    elif stop is None:
        return s[start:].decode('utf8')
    else:
        return s[start:stop].decode('utf8')


@cython.test_fail_if_path_exists(
    "//SimpleCallNode",
    "//PythonCapiCallNode")
def bytes_literal_decode():
    """
    >>> for s in bytes_literal_decode(): print(s)
    abc
    abc
    abc
    ac
    """
    return (
        b'abc'.decode(),
        b'abc'.decode('utf8'),
        b'abc'.decode('ascii', 'strict'),
        b'a\xffc'.decode('ascii', 'ignore'),
    )


def bytes_literal_decode_error():
    """
    >>> bytes_literal_decode_error()  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    UnicodeDecodeError: 'utf-8' codec can't decode byte 0xff in position 1: ...
    """
    return b'a\xffc'.decode()


@cython.test_assert_path_exists(
    "//PythonCapiCallNode")
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_decode_utf16(bytes s):
    """
    >>> s = 'abc'.encode('UTF-16')
    >>> print(bytes_decode_utf16(s))
    abc
    """
    return s.decode('utf16')


@cython.test_assert_path_exists(
    "//PythonCapiCallNode")
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_decode_utf16_le(bytes s):
    """
    >>> s = 'abc'.encode('UTF-16LE')
    >>> assert s != 'abc'.encode('UTF-16BE')
    >>> print(bytes_decode_utf16_le(s))
    abc
    """
    return s.decode('utf_16_le')


@cython.test_assert_path_exists(
    "//PythonCapiCallNode")
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_decode_utf16_be(bytes s):
    """
    >>> s = 'abc'.encode('UTF-16BE')
    >>> assert s != 'abc'.encode('UTF-16LE')
    >>> print(bytes_decode_utf16_be(s))
    abc
    """
    return s.decode('utf_16_be')


@cython.test_assert_path_exists(
    "//PythonCapiCallNode")
@cython.test_fail_if_path_exists(
    "//SimpleCallNode")
def bytes_decode_unbound_method(bytes s, start=None, stop=None):
    """
    >>> s = b_a+b_b+b_a+b_a+b_b
    >>> print(bytes_decode_unbound_method(s))
    abaab
    >>> print(bytes_decode_unbound_method(s, 1))
    baab
    >>> print(bytes_decode_unbound_method(s, None, 3))
    aba
    >>> print(bytes_decode_unbound_method(s, 1, 4))
    baa

    >>> print(bytes_decode_unbound_method(None))
    Traceback (most recent call last):
    TypeError: descriptor 'decode' requires a 'bytes' object but received a 'NoneType'
    >>> print(bytes_decode_unbound_method(None, 1))
    Traceback (most recent call last):
    TypeError: 'NoneType' object is not subscriptable
    >>> print(bytes_decode_unbound_method(None, None, 1))
    Traceback (most recent call last):
    TypeError: 'NoneType' object is not subscriptable
    >>> print(bytes_decode_unbound_method(None, 0, 1))
    Traceback (most recent call last):
    TypeError: 'NoneType' object is not subscriptable
    """
    if start is None:
        if stop is None:
            return bytes.decode(s, 'utf8')
        else:
            return bytes.decode(s[:stop], 'utf8')
    elif stop is None:
        return bytes.decode(s[start:], 'utf8')
    else:
        return bytes.decode(s[start:stop], 'utf8')


### .join()

@cython.test_assert_path_exists(
    "//SimpleCallNode",
    "//SimpleCallNode//NoneCheckNode",
    "//SimpleCallNode//AttributeNode[@is_py_attr = false]")
def bytes_join(bytes s, *args):
    """
    >>> print(bytes_join(b_a, b_b, b_b, b_b).decode('utf8'))
    babab
    """
    result = s.join(args)
    assert cython.typeof(result) == 'bytes object', cython.typeof(result)
    return result


@cython.test_fail_if_path_exists(
    "//SimpleCallNode//NoneCheckNode",
)
@cython.test_assert_path_exists(
    "//SimpleCallNode",
    "//SimpleCallNode//AttributeNode[@is_py_attr = false]")
def literal_join(*args):
    """
    >>> print(literal_join(b_b, b_b, b_b, b_b).decode('utf8'))
    b|b|b|b
    """
    result = b'|'.join(args)
    assert cython.typeof(result) == 'bytes object', cython.typeof(result)
    return result


### .fromhex()

def fromhex(bytes b):
    """
    https://github.com/cython/cython/issues/5051
    Optimization of bound method calls was breaking classmethods
    >>> fromhex(b"")
    """
    assert b.fromhex('2Ef0 F1f2  ') == b'.\xf0\xf1\xf2'
