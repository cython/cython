# mode: compile
# tag: exttype, cyclicgc
# cython: test_assert_c_code_has = /static int __pyx_tp_clear_/:/return 0;/ Py_INCREF\(Py_None\)
# cython: test_fail_if_c_code_has = /static int __pyx_tp_clear_/:/return 0;/ Py_CLEAR

# By default, tp_clear() sets the object attributes of extension types to None.
# runtests.py compiles the run tests to set them to NULL instead (see
# clear_to_null.pyx), but not the compile tests like this one, even if they
# follow a run test in the same process.  This test is in tests/run/ so that
# run tests precede it.

cdef class Fields:
    cdef object obj
