# ticket: 1427
# mode: compile

# Modules compare the C signatures of cimported functions. Changing the C name of a ctuple
# would break the import of modules that were compiled separately.
# cython: test_assert_c_code_has = __pyx_ctuple_int__and_int \(\*__pyx_f_14ctuple_cimport_get_a_bint_ctuple\)\(void\)

cimport ctuple_cimport

# Verify same tuple defined in multiple pxd not redeclared
ctypedef (int, double) int_double

ctuple_cimport.get_a_ctuple()

# Verify that similar tuples from another module can be assigned
cdef (int, int) ints = ctuple_cimport.get_a_bint_ctuple()
cdef (bint, int) bints = ctuple_cimport.get_a_ctuple()
