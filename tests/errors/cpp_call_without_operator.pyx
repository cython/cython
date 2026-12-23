# tag: cpp
# mode: error

cdef extern from *:
    cdef cppclass Example:
        Example()
        Example(int)

cdef void test():
    cdef Example var = var(1)
    var()

_ERRORS = u"""
10:26: Calling non-function type 'Example'
11:7: Calling non-function type 'Example'
"""
