# tag: cpp
# mode: error

cdef extern from *:
    cdef cppclass Foo:
        Foo()
        Foo(int)

    cdef cppclass DefaultOnly:
        pass

    cdef cppclass NoDefault:
        NoDefault(int)

    cdef cppclass Incomplete

new Foo(1, 2)

def test_missing_constructors():
    DefaultOnly(1)
    NoDefault()
    Incomplete()
    cdef Incomplete *p = new Incomplete()

_ERRORS = u"""
17:7: no suitable method found (candidates: 2)
20:15: Call with wrong number of arguments (expected 0, got 1)
21:13: Call with wrong number of arguments (expected 1, got 0)
22:4: Cannot construct incomplete type 'Incomplete'
23:25: Cannot construct incomplete type 'Incomplete'
"""
