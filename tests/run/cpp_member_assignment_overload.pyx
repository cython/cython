# mode: run
# tag: cpp, werror, no-cpp-locals

cdef extern from *:
    """
    #include <stdexcept>

    class Source {
    public:
        int value;
        Source(int v = 0) : value(v) {}
    };

    class AssignOnly {
    public:
        int value;
        AssignOnly() : value(0) {}
        AssignOnly& operator=(const Source& other) {
            value = other.value;
            return *this;
        }
    };

    class TrackAssign {
    public:
        int value;
        int ctor_calls;
        int assign_calls;
        TrackAssign() : value(0), ctor_calls(0), assign_calls(0) {}
        TrackAssign(const Source& other) : value(other.value), ctor_calls(1), assign_calls(0) {}
        TrackAssign& operator=(const Source& other) {
            value = other.value;
            ++assign_calls;
            return *this;
        }
    };

    class ThrowingAssign {
    public:
        int value;
        ThrowingAssign() : value(0) {}
        ThrowingAssign& operator=(const Source& other) {
            if (other.value < 0) {
                throw std::runtime_error("negative value");
            }
            value = other.value;
            return *this;
        }
    };
    """
    cdef cppclass Source:
        int value
        Source()
        Source(int)

    cdef cppclass AssignOnly:
        int value
        AssignOnly()
        AssignOnly& operator=(const Source&)

    cdef cppclass TrackAssign:
        int value
        int ctor_calls
        int assign_calls
        TrackAssign()
        TrackAssign& operator=(const Source&)

    cdef cppclass ThrowingAssign:
        int value
        ThrowingAssign()
        ThrowingAssign& operator=(const Source&) except +ValueError


cdef Source make_source(int v):
    return Source(v)


cdef cppclass Holder:
    AssignOnly assign_only
    TrackAssign track_assign
    ThrowingAssign throwing_assign


def test_member_assign_without_converting_ctor():
    """
    >>> test_member_assign_without_converting_ctor()
    (3, 7)
    """
    cdef Holder h
    h.assign_only = Source(3)
    cdef int first = h.assign_only.value
    h.assign_only = make_source(7)
    return first, h.assign_only.value


def test_member_assign_uses_operator_not_ctor():
    """
    >>> test_member_assign_uses_operator_not_ctor()
    (11, 0, 1, 23, 0, 2)
    """
    cdef Holder h
    h.track_assign = Source(11)
    cdef int v1 = h.track_assign.value
    cdef int c1 = h.track_assign.ctor_calls
    cdef int a1 = h.track_assign.assign_calls
    h.track_assign = make_source(23)
    return (v1, c1, a1,
            h.track_assign.value, h.track_assign.ctor_calls, h.track_assign.assign_calls)


def test_member_assign_cascaded():
    """
    >>> test_member_assign_cascaded()
    (42, 42)
    """
    cdef Holder h1, h2
    h1.assign_only = h2.assign_only = make_source(42)
    return h1.assign_only.value, h2.assign_only.value


def test_member_assign_except_plus():
    """
    >>> test_member_assign_except_plus()
    5
    """
    cdef Holder h
    h.throwing_assign = make_source(5)
    try:
        h.throwing_assign = make_source(-1)
    except ValueError:
        pass
    else:
        raise AssertionError("expected ValueError")
    return h.throwing_assign.value


def test_member_assign_except_plus_nogil():
    """
    >>> test_member_assign_except_plus_nogil()
    9
    """
    cdef Holder h
    cdef Source s = make_source(9)
    cdef Source bad = make_source(-2)
    with nogil:
        h.throwing_assign = s
    try:
        with nogil:
            h.throwing_assign = bad
    except ValueError:
        pass
    else:
        raise AssertionError("expected ValueError")
    return h.throwing_assign.value
