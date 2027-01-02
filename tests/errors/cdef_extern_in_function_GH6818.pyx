# mode: error
# ticket: 6818
# tag: cdef, extern

# C declarations are global, so they are only allowed outside of functions.

cdef extern from *:
    int allowed_at_module_level


cdef void cfunc():
    cdef extern void* c_function()
    cdef void* result = c_function()


def variable():
    cdef extern int counter
    return counter


def header_block(double x):
    cdef extern from "math.h":
        double sin(double)
        double cos(double)
    return sin(x) + cos(x)


cpdef verbatim_block():
    cdef extern from *:
        """
        static int three(void) { return 3; }
        """
        int three()
    return three()


def extern_block():
    cdef extern:
        int counter
        int c_function()
    return counter


def inside_cdef_block():
    cdef:
        int allowed = 1
        extern int counter
    return counter + allowed


def import_block(double x):
    cdef import from "math.h":
        double sin(double)
    return sin(x)


def closure():
    def inner():
        cdef extern int counter
        return counter
    return inner


cdef class ExtensionType:
    def method(self):
        cdef extern int counter
        return counter


_ERRORS = """
12:4: C extern declaration not allowed here
17:4: C extern declaration not allowed here
22:4: C extern declaration not allowed here
29:4: C extern declaration not allowed here
38:4: C extern declaration not allowed here
47:8: C extern declaration not allowed here
52:4: C extern declaration not allowed here
59:8: C extern declaration not allowed here
66:8: C extern declaration not allowed here
"""
