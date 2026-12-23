# mode: run
# tag: memoryview
# cython: test_fail_if_c_code_has = static PyObject \*(generic|strided|indirect|contiguous|indirect_contiguous)\b
# cython: test_fail_if_c_code_has = static [^;\n]*\b(_unellipsify|_unellipsify_index_tuple|assert_direct_dimensions|abs_py_ssize_t|_copy_strided_to_strided|copy_strided_to_strided)\(

import cython

cdef int generic = 1
cdef int strided = 2
cdef int indirect = 3
cdef int contiguous = 4
cdef int indirect_contiguous = 5

cdef class array:
    cdef public int value
    def __init__(self, int value):
        self.value = value

cdef class memoryview:
    cdef public int tag
    def __init__(self, int tag):
        self.tag = tag

cdef class Enum:
    cdef public object label
    def __init__(self, label):
        self.label = label

cdef int _err_ValueError():
    return 10

cdef int copy_strided_to_strided():
    return 20

cdef char[:] memslice = bytearray(b"abcd")


def test_user_globals_and_memoryview():
    """
    >>> test_user_globals_and_memoryview()
    (1, 2, 3, 4, 5, b'abcd', b'bc')
    """
    cdef char[:] copy_slice = memslice[1:3].copy()
    return (
        generic, strided, indirect, contiguous, indirect_contiguous,
        bytes(memslice), bytes(copy_slice),
    )


def test_cython_view_constants():
    """
    >>> test_cython_view_constants()
    ('<strided and direct or indirect>', '<strided and direct>', '<strided and indirect>', '<contiguous and direct>', '<contiguous and indirect>')
    """
    return (
        repr(cython.view.generic),
        repr(cython.view.strided),
        repr(cython.view.indirect),
        repr(cython.view.contiguous),
        repr(cython.view.indirect_contiguous),
    )


def test_user_types_and_cfuncs():
    """
    >>> test_user_types_and_cfuncs()
    (7, 8, 'ok', 10, 20)
    """
    a = array(7)
    m = memoryview(8)
    e = Enum('ok')
    return (a.value, m.tag, e.label, _err_ValueError(), copy_strided_to_strided())
