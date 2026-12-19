# mode: run

# cython: language_level=3

# Also used by the language_level=2 tests in "strmethods_ll2.pyx"

cimport cython

fake_none = object()


def skip_tests_in_impl(*implementation_names):
    def deco(f):
        import sys
        if sys.implementation.name in implementation_names:
            f.__doc__ = f.__doc__.replace("SKIP_DOCTEST", "doctest: +SKIP")
        return f

    return deco


def object_as_name(object):
    """
    >>> object_as_name('abx')
    True
    >>> object_as_name('abc')
    False
    """
    return object.endswith("x")


def str_as_name(str):
    """
    >>> str_as_name('abx')
    True
    >>> str_as_name('abc')
    False
    """
    return str.endswith("x")


### .startswith()

@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_Tailmatch']",
)
def str_startswith(str s, sub, start=None, stop=None):
    """
    >>> str_startswith('a', 'a')
    True
    >>> str_startswith('ab', 'a')
    True
    >>> str_startswith('a', 'b')
    False
    >>> str_startswith('ab', 'b')
    False
    >>> str_startswith('a', ('a', 'b'))
    True
    >>> str_startswith('a', 'a', 1)
    False
    >>> str_startswith('a', 'a', 0, 0)
    False
    >>> str_startswith('a', 'a', fake_none)
    True
    >>> str_startswith('a', 'b', fake_none)
    False
    >>> str_startswith('a', 'a', fake_none, fake_none)
    True
    >>> str_startswith('a', 'a', fake_none, 0)
    False
    >>> str_startswith('a', 'a', 0, fake_none)
    True
    >>> str_startswith('a', 'a', 1, fake_none)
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
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchSingle']",
)
def startswith_ab_space(s: str, start=None, end=None):
    """
    >>> def test_startswith_ab_space(s, start, end):
    ...     py = s.startswith('ab ', start, end)
    ...     cy = startswith_ab_space(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_ab_space('ab cd ef', None, None)
    True
    >>> test_startswith_ab_space('xyz', None, None)
    False
    >>> test_startswith_ab_space('ab cd ef', 1, None)
    False
    """
    return s.startswith('ab ', start, end)


@skip_tests_in_impl("graalpy")  # https://github.com/oracle/graalpython/issues/1474
@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchSingle']",
)
def startswith_cd(s: str, start=None, end=None):
    """
    >>> def test_startswith_cd(s, start, end):
    ...     py = s.startswith('cd', start, end)
    ...     cy = startswith_cd(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_cd('cd ef', None, None)
    True
    >>> test_startswith_cd('ab cd ef', None, None)
    False
    >>> test_startswith_cd('ab cd ef', 3, None)  # SKIP_DOCTEST
    True
    >>> test_startswith_cd('ab cd ef', 3, 5)  # SKIP_DOCTEST
    True
    >>> test_startswith_cd('ab cd ef', 3, 4)
    False
    >>> test_startswith_cd('ab cd ef', 2, 4)
    False
    """
    return s.startswith('cd', start, end)


@skip_tests_in_impl("graalpy")  # https://github.com/oracle/graalpython/issues/1474
@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchSingle']",
)
def startswith_empty(s: str, start=None, end=None):
    """
    >>> def test_startswith_empty(s, start, end):
    ...     py = s.startswith('', start, end)
    ...     cy = startswith_empty(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_empty('ab cd ef', None, None)
    True
    >>> test_startswith_empty('', None, None)
    True
    >>> test_startswith_empty('ab cd ef', 3, None)
    True
    >>> test_startswith_empty('ab cd ef', 3, 3)  # SKIP_DOCTEST
    True
    """
    return s.startswith('', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchTuple']",
)
def startswith_tuple(s: str, start=None, end=None):
    """
    >>> def test_startswith_tuple(s, start, end):
    ...     py = s.startswith(('xx', 'ab'), start, end)
    ...     cy = startswith_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_tuple('ab cd ef', None, None)
    True
    >>> test_startswith_tuple('xyz', None, None)
    False
    >>> test_startswith_tuple('xx!', 0, 2)
    True
    """
    return s.startswith(('xx', 'ab'), start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchTuple']",
)
def startswith_empty_tuple(s: str, start=None, end=None):
    """
    >>> def test_startswith_empty_tuple(s, start, end):
    ...     py = s.startswith((), start, end)
    ...     cy = startswith_empty_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_startswith_empty_tuple('ab cd ef', None, None)
    False
    >>> test_startswith_empty_tuple('', None, None)
    False
    >>> test_startswith_empty_tuple('ab cd ef', 0, 0)
    False
    """
    return s.startswith((), start, end)


### .endswith()

@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_Tailmatch']",
)
def str_endswith(str s, sub, start=None, stop=None):
    """
    >>> str_endswith('a', 'a')
    True
    >>> str_endswith('ba', 'a')
    True
    >>> str_endswith('a', 'b')
    False
    >>> str_endswith('ba', 'b')
    False
    >>> str_endswith('a', ('a', 'b'))
    True
    >>> str_endswith('a', 'a', 1)
    False
    >>> str_endswith('a', 'a', 0, 0)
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
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchSingle']",
)
def endswith_ef(s: str, start=None, end=None):
    """
    >>> def test_endswith_ef(s, start, end):
    ...     py = s.endswith('ef', start, end)
    ...     cy = endswith_ef(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_ef('ab cd ef', None, None)
    True
    >>> test_endswith_ef('xyz', None, None)
    False
    >>> test_endswith_ef('ab cd ef', 0, 5)
    False
    """
    return s.endswith('ef', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchSingle']",
)
def endswith_cd_space(s: str, start=None, end=None):
    """
    >>> def test_endswith_cd_space(s, start, end):
    ...     py = s.endswith('cd ', start, end)
    ...     cy = endswith_cd_space(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_cd_space('ab cd ', None, None)
    True
    >>> test_endswith_cd_space('ab cd ef', None, None)
    False
    >>> test_endswith_cd_space('ab cd ef', 0, 6)
    True
    """
    return s.endswith('cd ', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchSingle']",
)
def endswith_empty(s: str, start=None, end=None):
    """
    >>> def test_endswith_empty(s, start, end):
    ...     py = s.endswith('', start, end)
    ...     cy = endswith_empty(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_empty('xyz', None, None)
    True
    >>> test_endswith_empty('', None, None)
    True
    >>> test_endswith_empty('ab cd ef', 0, 0)
    True
    >>> test_endswith_empty(None, 0, 0)
    Traceback (most recent call last):
    AttributeError: 'NoneType' object has no attribute 'endswith'
    """
    return s.endswith('', start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchTuple']",
  )
def endswith_tuple(s: str, start=None, end=None):
    """
    >>> def test_endswith_tuple(s, start, end):
    ...     py = s.endswith(('xx', 'ef'), start, end)
    ...     cy = endswith_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_tuple('ab cd ef', None, None)
    True
    >>> test_endswith_tuple('xyz', None, None)
    False
    >>> test_endswith_tuple('ab cd ef', 0, 5)
    False
    """
    return s.endswith(('xx', 'ef'), start, end)


@cython.test_assert_path_exists(
    "//PythonCapiCallNode",
    "//PythonCapiFunctionNode[@cname='__Pyx_PyUnicode_TailmatchTuple']",
)
def endswith_empty_tuple(s: str, start=None, end=None):
    """
    >>> def test_endswith_empty_tuple(s, start, end):
    ...     py = s.endswith((), start, end)
    ...     cy = endswith_empty_tuple(s, start, end)
    ...     assert py == cy, (py, cy)
    ...     return cy
    >>> test_endswith_empty_tuple('ab cd ef', None, None)
    False
    >>> test_endswith_empty_tuple('', None, None)
    False
    >>> test_endswith_empty_tuple('ab cd ef', 0, 0)
    False
    >>> test_endswith_empty_tuple(None, 0, 0)
    Traceback (most recent call last):
    AttributeError: 'NoneType' object has no attribute 'endswith'
    """
    return s.endswith((), start, end)


### .find()

def str_find(str s, sub, start=None, stop=None):
    """
    >>> str_find('a', 'a')
    0
    >>> str_find('ab', 'a')
    0
    >>> str_find('a', 'b')
    -1
    >>> str_find('ab', 'b')
    1
    >>> str_find('a', 'a', 1)
    -1
    >>> str_find('a', 'a', 0, 0)
    -1
    >>> str_find('a', 'a', fake_none)
    0
    >>> str_find('a', 'b', fake_none)
    -1
    >>> str_find('a', 'a', fake_none, fake_none)
    0
    >>> str_find('a', 'a', fake_none, 0)
    -1
    >>> str_find('a', 'a', 0, fake_none)
    0
    >>> str_find('a', 'a', 1, fake_none)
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


### .join()

#@cython.test_fail_if_path_exists(
#    "//SimpleCallNode",
#    "//SimpleCallNode//NoneCheckNode",
#    "//SimpleCallNode//AttributeNode[@is_py_attr = false]")
def str_join(str s, args):
    """
    >>> print(str_join('a', list('bbb')))
    babab
    """
    result = s.join(args)
    assert cython.typeof(result) == "str object", cython.typeof(result)
    return result


#@cython.test_fail_if_path_exists(
#    "//SimpleCallNode",
#    "//SimpleCallNode//NoneCheckNode",
#    "//SimpleCallNode//AttributeNode[@is_py_attr = false]")
def literal_join(args):
    """
    >>> print(literal_join(list('abcdefg')))
    a|b|c|d|e|f|g
    """
    result = '|'.join(args)
    assert cython.typeof(result) == "str object", cython.typeof(result)
    return result


### unicode.__mod__(format, values)

format1 = 'abc%sdef'
format2 = 'abc%sdef%sghi'

def mod_format(str s, values):
    """
    >>> mod_format(format1, 'sa') == 'abcsadef'  or  mod_format(format1, 'sa')
    True
    >>> mod_format(format2, ('XYZ', 'ABC')) == 'abcXYZdefABCghi'  or  mod_format(format2, ('XYZ', 'ABC'))
    True
    >>> mod_format(None, 'sa')  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...NoneType...
    >>> class RMod(object):
    ...     def __rmod__(self, other):
    ...         return 123
    >>> mod_format(None, RMod())
    123
    """
    assert cython.typeof(s % values) == "Python object", cython.typeof(s % values)
    return s % values


def mod_format_literal(values):
    """
    >>> mod_format_literal('sa') == 'abcsadef'  or  mod_format(format1, 'sa')
    True
    >>> mod_format_literal(('sa',)) == 'abcsadef'  or  mod_format(format1, ('sa',))
    True
    >>> mod_format_literal(['sa']) == "abc['sa']def"  or  mod_format(format1, ['sa'])
    True
    """
    assert cython.typeof('abc%sdef' % values) == "str object", cython.typeof('abc%sdef' % values)
    return 'abc%sdef' % values


def mod_format_tuple(*values):
    """
    >>> mod_format_tuple('sa') == 'abcsadef'  or  mod_format(format1, 'sa')
    True
    >>> mod_format_tuple()  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: not enough arguments for format string...
    """
    assert cython.typeof('abc%sdef' % values) == "str object", cython.typeof('abc%sdef' % values)
    return 'abc%sdef' % values
