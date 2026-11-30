# mode: error
# ticket: 6729

cdef int (*ptr):
    return 0


_ERRORS = """
4:0: Suite attached to non-function declaration
"""
