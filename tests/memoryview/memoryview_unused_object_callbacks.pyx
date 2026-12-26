# mode: compile
# tag: gh7470

# The conversion callbacks may be generated even when the function only uses
# the typed slice directly. Reject unused non-inline helper declarations.
# cython: test_fail_if_c_code_has = static PyObject \*__pyx_memview_get_object\(
# cython: test_fail_if_c_code_has = static int __pyx_memview_set_object\(

def read_objects(obj_memview: object[:]):
    for i in range(len(obj_memview)):
        print(obj_memview[i])
