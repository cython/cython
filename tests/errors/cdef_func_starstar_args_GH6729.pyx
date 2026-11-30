# mode: error
# ticket: 6729

cdef class C:
    cpdef method(**kwargs):
        return kwargs


_ERRORS = """
5:17: cdef function cannot have starstar argument
"""
