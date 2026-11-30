# mode: error
# ticket: 6729

cdef and_(*values):
    return values


_ERRORS = """
4:10: cdef function cannot have star argument
"""
