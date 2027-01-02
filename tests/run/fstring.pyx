# mode: run
# tag: f_strings, pep498, werror

# Validate that the typedefs use corresponding conversion functions.
# cython: test_assert_c_code_has = __Pyx_PyUnicode_From_uintptr_t\(
# cython: test_assert_c_code_has = __Pyx_PyUnicode_From_intptr_t\(
# cython: test_assert_c_code_has = __Pyx_PyUnicode_From_int\(
# cython: test_assert_c_code_has = __Pyx_PyUnicode_FromDouble\(
# cython: test_fail_if_c_code_has = __Pyx_PyUnicode_From_BIGINT

####
# Cython specific PEP 498 tests in addition to test_fstring.pyx from CPython
####

cimport cython

import sys
IS_PYPY = hasattr(sys, 'pypy_version_info')

from libc.limits cimport INT_MAX, LONG_MAX, LONG_MIN
from libc.stdint cimport uintptr_t

max_int = INT_MAX
max_long = LONG_MAX
min_long = LONG_MIN


@cython.test_fail_if_path_exists(
    "//JoinedStrNode",
)
@cython.test_assert_path_exists(
    "//AddNode",
)
def concat_strings(a, b):
    """
    >>> concat_strings("", "")
    x
    <BLANKLINE>
    x
    x
    x
    xx
    >>> concat_strings("a", "")
    ax
    a
    x
    ax
    ax
    axx
    >>> concat_strings("", "b")
    x
    b
    xb
    xb
    xb
    xxb
    >>> concat_strings("a", "b")
    ax
    ab
    xb
    axb
    axb
    axxb
    >>> concat_strings("".join(["a", "b"]), "")  # fresh temp string left
    abx
    ab
    x
    abx
    abx
    abxx
    >>> concat_strings("", "".join(["a", "b"]))  # fresh temp string right
    x
    ab
    xab
    xab
    xab
    xxab
    """
    print(f"{a}x")
    print(f"{a}{b}")
    print(f"x{b}")
    print(f"{a+'x'}{b}")      # fresh temp string left
    print(f"{a}{'x'+b}")      # fresh temp string right
    print(f"{a+'x'}{'x'+b}")  # fresh temp strings right and left


@cython.test_fail_if_path_exists(
    "//FormattedValueNode",
    "//JoinedStrNode",
    "//AddNode",
)
def escaping():
    """
    >>> escaping()
    """
    assert f'{{{{{"abc"}}}}}{{}}{{' == '{{abc}}{}{'
    s = f'{{{{{"abc"}}}}}{{}}{{'
    assert s == '{{abc}}{}{', s

    assert f'\x7b}}' == '{}'
    s = f'\x7b}}'
    assert s == '{}', s

    assert f'{"{{}}"}' == '{{}}'
    s = f'{"{{}}"}'
    assert s == '{{}}', s


@cython.test_fail_if_path_exists(
    "//FormattedValueNode",
    "//JoinedStrNode",
    "//AddNode",
)
def nested_constant():
    """
    >>> print(nested_constant())
    xyabc123321
    """
    return f"""{f'''xy{f"abc{123}{'321'}"!s}'''}"""


def format2(ab, cd):
    """
    >>> a, b, c = format2(1, 2)
    >>> print(a)
    ab2
    >>> print(b)
    1cd
    >>> print(c)
    12

    >>> a, b, c = format2('ab', 'cd')
    >>> print(a)
    abcd
    >>> print(b)
    abcd
    >>> print(c)
    abcd
    """
    a = f"ab{cd}"
    assert isinstance(a, unicode), type(a)
    b = f"{ab}cd"
    assert isinstance(b, unicode), type(b)
    c = f"{ab}{cd}"
    assert isinstance(c, unicode) or (IS_PYPY and isinstance(c, str)), type(c)
    return a, b, c


ctypedef enum TestValues:
    enum_ABC = 1
    enum_XYZ = 2


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_c_enum():
    """
    >>> s = format_c_enum()
    >>> s == '1-2' or s
    True
    """
    return f"{enum_ABC}-{enum_XYZ}"


ctypedef int BIGINT

cdef extern from "stdint.h":
    ctypedef signed char intptr_t  # typedef is intentionally too narrow


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_typedefs(BIGINT local_tdef, uintptr_t ext_tdef, intptr_t wrong_typedef):
    """
    >>> format_typedefs(3434, 4343, 1234)
    4343 3434 1234
    4343 3434 1234
          4343       3434       1234
    >>> format_typedefs(-3434, 4343, -1234)
    4343 -3434 -1234
    4343 -3434 -1234
          4343      -3434      -1234

    >>> format_typedefs(2**30, 2**30, 2**30)
    1073741824 1073741824 1073741824
    1073741824 1073741824 1073741824
    1073741824 1073741824 1073741824
    >>> format_typedefs(-(2**30), 2**30, -(2**30))
    1073741824 -1073741824 -1073741824
    1073741824 -1073741824 -1073741824
    1073741824 -1073741824 -1073741824
    """
    print(f"{ext_tdef} {local_tdef} {wrong_typedef}")
    print(f"{ext_tdef:d} {local_tdef:d} {wrong_typedef:d}")
    print(f"{ext_tdef:-10d} {local_tdef:-10d} {wrong_typedef:-10d}")


def format_c_numbers(signed char c, short s, int n, long l, float f, double d):
    """
    >>> s1, s2, s3, s4 = format_c_numbers(123, 135, 12, 12312312, 2.3456, 3.1415926)
    >>> print(s1)
    123 13512312312122.35
    >>> print(s2)
    3.14 2.3
    >>> print(s3)
      12f
    >>> print(s4)
    0C014 3.14

    >>> s1, s2, s3, s4 = format_c_numbers(-123, -135, -12, -12312312, -2.3456, -3.1415926)
    >>> print(s1)
    -123-135-12312312-12-2.35
    >>> print(s2)
    -3.14-2.3
    >>> print(s3)
     -12f
    >>> print(s4)
    -C-14-3.14

    >>> s1, s2, s3, s4 = format_c_numbers(0, 0, 0, 0, -2.3456, -0.1415926)
    >>> print(s1)
    0   000-2.35
    >>> print(s2)
    -0.142-2.3
    >>> print(s3)
       0f
    >>> print(s4)
    00000-0.142

    """
    s1 = f"{c}{s:4}{l}{n}{f:.3}"
    assert isinstance(s1, unicode), type(s1)
    s2 = f"{d:.3}{f:4.2}"
    assert isinstance(s2, unicode), type(s2)
    s3 = f"{n:-4}f"
    assert isinstance(s3, unicode), type(s3)
    s4 = f"{n:02X}{n:03o}{d:5.3}"
    assert isinstance(s4, unicode), type(s4)
    return s1, s2, s3, s4


def format_c_numbers_unsigned(unsigned char c, unsigned short s, unsigned int n, unsigned long l):
    """
    >>> s1, s2, s3 = format_c_numbers_unsigned(123, 135, 12, 12312312)
    >>> print(s1)
    123 135 5675737012
    >>> print(s2)
      12f
    >>> print(s3)
    0C014    bbdef8

    """
    s1 = f"{c}{s:4} {l:o}{n}"
    assert isinstance(s1, unicode), type(s1)
    s2 = f"{n:-4}f"
    assert isinstance(s2, unicode), type(s2)
    s3 = f"{n:02X}{n:03o}{l:10x}"
    assert isinstance(s3, unicode), type(s3)
    return s1, s2, s3


def format_c_doubles(double d):
    """
    >>> format_c_doubles(1.5)
    ('1.5', '1.50', '1.500e+00', '1.5', '1.5', '      1.50', '+1.50')
    >>> format_c_doubles(-0.0)
    ('-0.0', '-0.00', '-0.000e+00', '-0', '-0.0', '     -0.00', '-0.00')
    >>> format_c_doubles(1/3)
    ('0.3333333333333333', '0.33', '3.333e-01', '0.33', '0.33', '      0.33', '+0.33')
    >>> format_c_doubles(float('inf'))
    ('inf', 'inf', 'inf', 'inf', 'inf', '       inf', '+inf')
    >>> format_c_doubles(float('nan'))
    ('nan', 'nan', 'nan', 'nan', 'nan', '       nan', '+nan')
    """
    # The first four are formatted in C, the last three are left to PyObject_Format().
    return f"{d}", f"{d:.2f}", f"{d:.3e}", f"{d:.2g}", f"{d:.2}", f"{d:>10.2f}", f"{d:+.2f}"


def format_c_doubles_default_precision(double d):
    """
    >>> format_c_doubles_default_precision(1.5)
    ('1.500000e+00', '1.500000E+00', '1.500000', '1.500000', '1.5', '1.5')
    >>> format_c_doubles_default_precision(1/3)
    ('3.333333e-01', '3.333333E-01', '0.333333', '0.333333', '0.333333', '0.333333')
    >>> format_c_doubles_default_precision(float('inf'))
    ('inf', 'INF', 'inf', 'INF', 'inf', 'INF')
    >>> format_c_doubles_default_precision(float('nan'))
    ('nan', 'NAN', 'nan', 'NAN', 'nan', 'NAN')
    """
    return f"{d:e}", f"{d:E}", f"{d:f}", f"{d:F}", f"{d:g}", f"{d:G}"


def format_non_ascii_digits(int i, double d):
    """
    Non-ASCII digits pass isdigit() but not int(), so they must not be parsed
    as a width or precision.

    >>> format_non_ascii_digits(5, 1.5)
    ('ValueError', 'ValueError')
    """
    try:
        s1 = f"{i:²}"
    except ValueError:
        s1 = 'ValueError'
    try:
        s2 = f"{d:.²f}"
    except ValueError:
        s2 = 'ValueError'
    return s1, s2


def format_c_float_widths(float f, double d, long double ld):
    """
    >>> format_c_float_widths(1.5, 1.5, 1.5)
    ('1.5', '1.5', '1.5', '1.500', '1.500', '1.500')
    """
    return f"{f}", f"{d}", f"{ld}", f"{f:.3f}", f"{d:.3f}", f"{ld:.3f}"


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_c_numbers_max(int n, long l):
    """
    >>> n, l = max_int, max_long
    >>> s1, s2 = format_c_numbers_max(n, l)
    >>> s1 == '{n}:{l}'.format(n=n, l=l) or s1
    True
    >>> s2 == '{n:012X}:{l:020X}'.format(n=n, l=l) or s2
    True

    >>> n, l = -max_int-1, -max_long-1
    >>> s1, s2 = format_c_numbers_max(n, l)
    >>> s1 == '{n}:{l}'.format(n=n, l=l) or s1
    True
    >>> s2 == '{n:012X}:{l:020X}'.format(n=n, l=l) or s2
    True
    """
    s1 = f"{n}:{l}"
    assert isinstance(s1, unicode), type(s1)
    s2 = f"{n:012X}:{l:020X}"
    assert isinstance(s2, unicode), type(s2)
    return s1, s2


def format_c_number_const():
    """
    >>> s = format_c_number_const()
    >>> s == '{0}'.format(max_long) or s
    True
    """
    return f"{LONG_MAX}"


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_c_number_range(int n):
    """
    >>> for i in range(-1000, 1001):
    ...     assert format_c_number_range(i) == str(i)
    """
    return f'{n}'


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_c_number_range_width(int n):
    """
    >>> for i in range(-1000, 1001):
    ...     formatted = format_c_number_range_width(i)
    ...     expected = '{n:04d}'.format(n=i)
    ...     assert formatted == expected, "%r != %r" % (formatted, expected)
    """
    return f'{n:04}'


def format_c_number_range_width0(int n):
    """
    >>> for i in range(-100, 101):
    ...     formatted = format_c_number_range_width0(i)
    ...     expected = '{n:00d}'.format(n=i)
    ...     assert formatted == expected, "%r != %r" % (formatted, expected)
    """
    return f'{n:00}'


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_c_number_range_width1(int n):
    """
    >>> for i in range(-100, 101):
    ...     formatted = format_c_number_range_width1(i)
    ...     expected = '{n:01d}'.format(n=i)
    ...     assert formatted == expected, "%r != %r" % (formatted, expected)
    """
    return f'{n:01}'


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_c_number_range_width_m4(int n):
    """
    >>> for i in range(-100, 101):
    ...     formatted = format_c_number_range_width_m4(i)
    ...     expected = '{n:-4d}'.format(n=i)
    ...     assert formatted == expected, "%r != %r" % (formatted, expected)
    """
    return f'{n:-4}'


def format_c_number_range_dyn_width(int n, int width):
    """
    >>> for i in range(-1000, 1001):
    ...     assert format_c_number_range_dyn_width(i, 0) == str(i), format_c_number_range_dyn_width(i, 0)
    ...     assert format_c_number_range_dyn_width(i, 1) == '%01d' % i, format_c_number_range_dyn_width(i, 1)
    ...     assert format_c_number_range_dyn_width(i, 4) == '%04d' % i, format_c_number_range_dyn_width(i, 4)
    ...     assert format_c_number_range_dyn_width(i, 5) == '%05d' % i, format_c_number_range_dyn_width(i, 5)
    ...     assert format_c_number_range_dyn_width(i, 6) == '%06d' % i, format_c_number_range_dyn_width(i, 6)
    """
    return f'{n:0{width}}'


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_bool(bint x):
    """
    >>> a, b, c, d = format_bool(1)
    >>> print(a)  # 1
    True
    >>> print(b)  # 1
    True
    >>> print(c)  # 1
    False
    >>> print(d)  # 1
    False

    >>> a, b, c, d = format_bool(2)
    >>> print(a)  # 2
    True
    >>> print(b)  # 2
    True
    >>> print(c)  # 2
    False
    >>> print(d)  # 2
    False

    >>> a, b, c, d = format_bool(0)
    >>> print(a)  # 3
    False
    >>> print(b)  # 3
    True
    >>> print(c)  # 3
    False
    >>> print(d)  # 3
    False
    """
    return f'{x}', f'{True}', f'{x == 2}', f'{2 > 3}'


def format_c_values(Py_UCS4 uchar, Py_UNICODE pyunicode):
    """
    >>> s, s1, s2, s3 = format_c_values(b'A'.decode('ascii'), b'X'.decode('ascii'))
    >>> print(s)
    AXAX
    >>> print(s1)
    A
    >>> print(s2)
    X
    >>> print(s3)
    None

    """
    s = f"{uchar}{pyunicode}{uchar!s}{pyunicode!s}"
    assert isinstance(s, unicode), type(s)
    s1 = f"{uchar}"
    assert isinstance(s1, unicode), type(s1)
    s2 = f"{pyunicode}"
    assert isinstance(s2, unicode), type(s2)
    l = [1, 2, 3]
    s3 = f"{l.reverse()}"  # C int return value => 'None'
    assert isinstance(s3, unicode), type(s3)
    assert l == [3, 2, 1]
    return s, s1, s2, s3


xyz_ustring = u'xÄyÖz'

def format_strings(str s, unicode u):
    u"""
    >>> a, b, c, d, e, f, g = format_strings('abc', b'xyz'.decode('ascii'))
    >>> print(a)
    abcxyz
    >>> print(b)
    xyzabc
    >>> print(c)
    uxyzsabc
    >>> print(d)
    sabcuxyz
    >>> print(e)
    sabcuÄÄuxyz
    >>> print(f)
    sabcu\N{SNOWMAN}uxyz
    >>> print(g)
    sabcu\N{OLD PERSIAN SIGN A}uxyz\N{SNOWMAN}

    >>> a, b, c, d, e, f, g = format_strings('abc', xyz_ustring)
    >>> print(a)
    abcxÄyÖz
    >>> print(b)
    xÄyÖzabc
    >>> print(c)
    uxÄyÖzsabc
    >>> print(d)
    sabcuxÄyÖz
    >>> print(e)
    sabcuÄÄuxÄyÖz
    >>> print(f)
    sabcu\N{SNOWMAN}uxÄyÖz
    >>> print(g)
    sabcu\N{OLD PERSIAN SIGN A}uxÄyÖz\N{SNOWMAN}
    """
    a = f"{s}{u}"
    assert isinstance(a, unicode), type(a)
    b = f"{u}{s}"
    assert isinstance(b, unicode), type(b)
    c = f"u{u}s{s}"
    assert isinstance(c, unicode), type(c)
    d = f"s{s}u{u}"
    assert isinstance(d, unicode), type(d)
    e = f"s{s}uÄÄu{u}"
    assert isinstance(e, unicode), type(e)
    f = f"s{s}u\N{SNOWMAN}u{u}"
    assert isinstance(f, unicode), type(f)
    g = f"s{s}u\N{OLD PERSIAN SIGN A}u{u}\N{SNOWMAN}"
    assert isinstance(g, unicode), type(g)
    return a, b, c, d, e, f, g


def format_pystr(str s1, str s2):
    """
    >>> a, b, c, d = format_pystr('abc', 'xyz')
    >>> print(a)
    abcxyz
    >>> print(b)
    xyzabc
    >>> print(c)
    uxyzsabc
    >>> print(d)
    sabcuxyz
    """
    a = f"{s1}{s2}"
    assert isinstance(a, unicode) or (IS_PYPY and isinstance(a, str)), type(a)
    b = f"{s2}{s1}"
    assert isinstance(b, unicode) or (IS_PYPY and isinstance(a, str)), type(b)
    c = f"u{s2}s{s1}"
    assert isinstance(c, unicode), type(c)
    d = f"s{s1}u{s2}"
    assert isinstance(d, unicode), type(d)
    return a, b, c, d


def raw_fstring(value):
    """
    >>> print(raw_fstring('abc'))
    abc\\x61
    """
    return fr'{value}\x61'


def format_repr(value):
    """
    >>> a, b = format_repr('abc')
    >>> print('x{value!r}x'.format(value='abc'))
    x'abc'x
    >>> print('x{value!r:6}x'.format(value='abc'))
    x'abc' x
    >>> print(a)
    x'abc'x
    >>> print(b)
    x'abc' x
    """
    a = f'x{value!r}x'
    assert isinstance(a, unicode), type(a)
    b = f'x{value!r:6}x'
    assert isinstance(b, unicode), type(b)
    return a, b


def format_str(value):
    """
    >>> a, b = format_str('abc')
    >>> print('x{value!s}x'.format(value='abc'))
    xabcx
    >>> print('x{value!s:6}x'.format(value='abc'))
    xabc   x
    >>> print(a)
    xabcx
    >>> print(b)
    xabc   x
    """
    a = f'x{value!s}x'
    assert isinstance(a, unicode), type(a)
    b = f'x{value!s:6}x'
    assert isinstance(b, unicode), type(b)
    return a, b


@cython.test_fail_if_path_exists(
    "//FormattedValueNode",  # bytes.decode() returns unicode => formatting is useless
    "//JoinedStrNode",       # replaced by call to PyUnicode_Concat()
    "//PythonCapiCallNode//PythonCapiCallNode",
)
def format_decoded_bytes(bytes value):
    """
    >>> print(format_decoded_bytes(b'xyz'))
    U-xyz
    """
    return f"U-{value.decode('utf-8')}"


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
    "//CloneNode",  # No repeated formats.
)
def format_uchar(int x):
    """
    >>> char, right8, right12, _ = format_uchar(0)
    >>> (char, right8, right12)
    ('\\x00', '       \\x00', '           \\x00')
    >>> char, right8, right12, _ = format_uchar(13)
    >>> (char, right8, right12)
    ('\\r', '       \\r', '           \\r')

    >>> for c in range(1114111 + 1):
    ...     char, right8, right12, right252 = format_uchar(c)
    ...     assert right8[:-1] == ' ' * 7, (c, right8)
    ...     assert char == right8[-1], (char, right8)
    ...     assert right12[:-1] == ' ' * 11, (c, right12)
    ...     assert char == right12[-1], (char, right12)
    ...     assert right252[:-1] == ' ' * 251, (c, right252)
    ...     assert char == right252[-1], (char, right252)
    ...     assert ord(char) == c, (c, char)

    >>> format_uchar(1114111 + 1)
    Traceback (most recent call last):
    OverflowError: %c arg not in range(0x110000)
    """
    # 252 is just outside the fast path size (padding > 250 characters).
    return f"{x:c}", f"{x:>8c}", f"{x:12c}", f"{x:>252c}"


@cython.test_fail_if_path_exists(
    "//CoerceToPyTypeNode",
)
def format_chars(int x, int y, int z):
    """
    >>> format_chars(32, 32, 32)
    '   '
    >>> format_chars(32, ord('ö'), 32)
    ' ö '
    >>> snowman = ord('\\N{SNOWMAN}')
    >>> emoji = ord('\\N{WHITE SMILING FACE}')
    >>> format_chars(32, snowman, 32)
    ' \N{SNOWMAN} '
    >>> format_chars(snowman, emoji, snowman)
    '\N{SNOWMAN}\N{WHITE SMILING FACE}\N{SNOWMAN}'
    >>> format_chars(emoji, snowman, snowman)
    '\N{WHITE SMILING FACE}\N{SNOWMAN}\N{SNOWMAN}'
    >>> format_chars(snowman, snowman, emoji)
    '\N{SNOWMAN}\N{SNOWMAN}\N{WHITE SMILING FACE}'
    """
    return f"{x:c}{y:c}{z:c}"


@cython.test_assert_path_exists(
    "//CoerceToPyTypeNode",
)
def format_cint_padding(int x):
    """
    >>> format_cint_padding(123)
    ('x=123\N{SNOWMAN}\N{SNOWMAN}=x', 'x=\N{SNOWMAN}\N{SNOWMAN}123=x')
    """
    # not currently optimised
    return f"x={x:\N{SNOWMAN}<5}=x", f"x={x:\N{SNOWMAN}>5}=x"


@cython.test_fail_if_path_exists(
    "//AddNode",
    "//ModNode",
    "//CloneNode",  # No repeated formats.
)
@cython.test_assert_path_exists(
    "//FormattedValueNode",
    "//JoinedStrNode",
)
def generated_fstring(int i, float f, unicode u not None, o):
    """
    >>> i, f, u, o = 11, 1.3125, u'xyz', [1]
    >>> print(((
    ...     u"(i) %s-%.3s-%r-%.3r-%d-%3d-%-3d-%o-%04o-%x-%4x-%X-%03X-%.1f-%04.2f %% "
    ...     u"(u) %s-%.2s-%r-%.7r-%05s-%-5s %% "
    ...     u"(o) %s-%.2s-%r-%.2r %% "
    ...     u"(f) %.2f-%d"
    ... ) % (
    ...     i, i, i, i, i, i, i, i, i, i, i, i, i, i, i,
    ...     u, u, u, u, u, u,
    ...     o, o, o, o,
    ...     f, f,
    ... )).replace("-u'xyz'", "-'xyz'"))
    (i) 11-11-11-11-11- 11-11 -13-0013-b-   b-B-00B-11.0-11.00 % (u) xyz-xy-'xyz'-'xyz'-  xyz-xyz   % (o) [1]-[1-[1]-[1 % (f) 1.31-1

    >>> print(generated_fstring(i, f, u, o).replace("-u'xyz'", "-'xyz'"))
    (i) 11-11-11-11-11- 11-11 -13-0013-b-   b-B-00B-11.0-11.00 % (u) xyz-xy-'xyz'-'xyz'-  xyz-xyz   % (o) [1]-[1-[1]-[1 % (f) 1.31-1
    """
    return (
        u"(i) %s-%.3s-%r-%.3r-%d-%3d-%-3d-%o-%04o-%x-%4x-%X-%03X-%.1f-%04.2f %% "
        u"(u) %s-%.2s-%r-%.7r-%05s-%-5s %% "
        u"(o) %s-%.2s-%r-%.2r %% "
        u"(f) %.2f-%d"
    ) % (
        i, i, i, i, i, i, i, i, i, i, i, i, i, i, i,
        u, u, u, u, u, u,
        o, o, o, o,
        f, f,
    )


@cython.test_fail_if_path_exists(
    "//ModNode",
)
@cython.test_assert_path_exists(
    "//FormattedValueNode",
    "//JoinedStrNode",
)
def percent_right_aligned(o, str s, int i):
    """
    >>> print(percent_right_aligned('ab', 'xyz', 42))
    |   ab|  'ab'|  'ab'|   ab|    a|  xyz|   42|
    >>> print(percent_right_aligned(None, None, -1))
    | None|  None|  None| None|    N| None|   -1|
    >>> print(percent_right_aligned(1.5, 'long string', 123456))
    |  1.5|   1.5|   1.5|  1.5|    1|long string|123456|
    """
    return "|%5s|%6r|%6a|%005s|%5.1s|%5s|%5s|" % (o, o, o, o, o, s, i)


@cython.test_fail_if_path_exists(
    "//ModNode",
)
@cython.test_assert_path_exists(
    "//FormattedValueNode",
    "//JoinedStrNode",
)
def percent_left_aligned(o, int i, double f):
    """
    >>> print(percent_left_aligned(42, 42, 1.5))
    |42   |42   |42   |42   |2a   |1.5   |
    >>> print(percent_left_aligned(-7, -7, -0.25))
    |-7   |-7   |-7   |-7   |-7   |-0.2  |
    """
    return "|%-5s|%-05s|%-05d|%-05d|%-05x|%-06.1f|" % (o, o, o, i, i, f)


@cython.test_assert_path_exists(
    "//FormattedValueNode",
    "//JoinedStrNode",
)
def percent_s_unicode(u, int i):
    u"""
    >>> u = u'x\\u0194z'
    >>> print(percent_s_unicode(u, 12))
    x\\u0194z-12
    """
    return u"%s-%d" % (u, i)


@cython.test_assert_path_exists(
    "//FormattedValueNode",
)
def sideeffect(l):
    """
    >>> class Listish(list):
    ...     def __format__(self, format_spec):
    ...         self.append("format called")
    ...         return repr(self)
    ...     def append(self, item):
    ...         list.append(self, item)
    ...         return self

    >>> l = Listish()
    >>> sideeffect(l)  if getattr(sys, 'pypy_version_info', ())[:2] != (7,3) else [123, 'format called']   # 7.3.4, 7.3.5
    [123, 'format called']
    """
    f"{l.append(123)}"  # unused f-string !
    return list(l)


@cython.test_assert_path_exists(
    "//JoinedStrNode",
    "//JoinedStrNode/CloneNode",
)
def dedup_same(x, int i, float f):
    """
    >>> dedup_same('abc', 5, 5.5)
    'xabci5f5.5xabci5f5.5'
    """
    return f"x{x}i{i}f{f}x{x}i{i}f{f}"


@cython.test_assert_path_exists(
    "//JoinedStrNode",
    "//JoinedStrNode/CloneNode",
)
def dedup_str(str x):
    """
    >>> dedup_str('abc')
    'xabcxabcxabcxabcxabcxabc'
    >>> dedup_str(None)
    'xNonexNonexNonexNonexNonexNone'
    """
    return f"x{x}x{x}x{x}x{x}x{x}x{x}"


@cython.test_assert_path_exists(
    "//JoinedStrNode",
    "//JoinedStrNode/CloneNode",
)
def dedup_same_kind(x, int i, float f):
    """
    >>> dedup_same_kind('abc', 5, 5.5)
    'xabci5f5.5xabci5f5.5'
    """
    return f"x{x}i{i}f{f}x{x!s}i{i!s}f{f!s}"


@cython.test_fail_if_path_exists(
    "//JoinedStrNode//CloneNode",
)
@cython.test_assert_path_exists(
    "//JoinedStrNode",
)
def dedup_different_format_char(x, int i, float f):
    """
    >>> dedup_different_format_char('abc', 5, 5.5)
    "xabci5f5.5x'abc'i5f5.5"
    """
    return f"x{x}i{i}f{f}x{x!r}i{i:d}f{f!a}"


@cython.test_fail_if_path_exists(
    "//JoinedStrNode//CloneNode",
)
@cython.test_assert_path_exists(
    "//JoinedStrNode",
)
def dedup_non_simple(x, int i, float f):
    """
    >>> dedup_non_simple('abc', 5, 5.5)
    'xabci6f6.5xabci6f6.5'
    """
    return f"x{x+''}i{i+1}f{f+1}x{x}i{i+1}f{f+1}"


########################################
# await inside f-string

def test_await_inside_f_string():
    """
    >>> test_await_inside_f_string()
    PARSED_SUCCESSFULLY
    """

    async def f():
        return "some value"

    async def main():
        print(f"{await f()}")

    print("PARSED_SUCCESSFULLY")


# Be very careful allowing this test to be reformatted by an editor.
# It deliberately contains tabs which should not be replaced with spaces.
def test_print_self_documenting_tabs(x):
    r"""
    >>> test_print_self_documenting_tabs(5)
    '\tx\t=5'
    """
    print(repr(f'{	x	=}'))
