# tag: cpp

cimport cython
from libcpp.vector cimport vector
from libcpp.map cimport map
from libcpp.typeinfo cimport type_info
from cython.operator cimport typeid

def test_cpp_specialization(cython.floating element):
    """
    >>> import cython
    >>> test_cpp_specialization[cython.float](10.0)
    vector[float] * float 10.0
    >>> test_cpp_specialization[cython.double](10.0)
    vector[double] * double 10.0
    """
    cdef vector[cython.floating] *v = new vector[cython.floating]()
    v.push_back(element)
    print cython.typeof(v), cython.typeof(element), v.at(0)

cdef fused C:
   int
   object

cdef const type_info* tidint = &typeid(int)
def typeid_call(C x):
    """
    For GH issue 3203
    >>> typeid_call(1)
    True
    """
    cdef const type_info* a = &typeid(C)
    return a[0] == tidint[0]

cimport cython

def typeid_call2(cython.integral x):
    """
    For GH issue 3203
    >>> typeid_call2[int](1)
    True
    """
    cdef const type_info* a = &typeid(cython.integral)
    return a[0] == tidint[0]

cdef fused_ref(cython.integral& x):
    return x*2

def test_fused_ref(int x):
    """
    >>> test_fused_ref(5)
    (10, 10)
    """
    return fused_ref(x), fused_ref[int](x)

ctypedef fused nested_fused:
    vector[cython.integral]

cdef vec_of_fused(nested_fused v):
    x = v[0]
    return cython.typeof(x)

def test_nested_fused():
    """
    >>> test_nested_fused()
    int
    long
    """
    cdef vector[int] vi = [0,1]
    cdef vector[long] vl = [0,1]
    print vec_of_fused(vi)
    print vec_of_fused(vl)

ctypedef fused nested_fused2:
    map[cython.integral, cython.floating]

cdef map_of_fused(nested_fused2 m):
    for pair in m:
        return cython.typeof(pair.first), cython.typeof(pair.second)

def test_nested_fused2():
    """
    >>> test_nested_fused2()
    ('int', 'float')
    ('long', 'double')
    """
    cdef map[int, float] mif = { 0: 0.0 }
    cdef map[long, double] mld = { 0: 0.0 }
    print map_of_fused(mif)
    print map_of_fused(mld)


cdef extern from *:
    """
    template <typename T> T fused_cpp_default() { return T(); }
    template <typename T> T fused_cpp_identity(T value) { return value; }
    template <typename T, typename U> U fused_cpp_second(T a, U b) { return b; }
    """
    T fused_cpp_default[T]()
    T fused_cpp_identity[T](T)
    U fused_cpp_second[T, U](T, U)

cdef template_func_no_args(cython.numeric x):
    return cython.typeof(fused_cpp_default[cython.numeric]()), x + fused_cpp_default[cython.numeric]()

cdef template_func_with_arg(cython.numeric x):
    return cython.typeof(fused_cpp_identity[cython.numeric](x)), fused_cpp_identity[cython.numeric](x)

cdef template_func_two_fused(cython.integral x, cython.floating y):
    return cython.typeof(fused_cpp_second[cython.integral, cython.floating](x, y))

cdef class TemplateFuncInMethod:
    cdef meth(self, cython.numeric x):
        return cython.typeof(fused_cpp_identity[cython.numeric](x))

def test_fused_template_func_args():
    """
    GH issues 6648, 7534, 7535
    >>> test_fused_template_func_args()
    ('int', 3)
    ('double', 2.5)
    ('int', 3)
    ('double', 2.5)
    double
    float
    int
    double
    """
    cdef int i = 3
    cdef long l = 3
    cdef float f = 2.5
    cdef double d = 2.5
    print template_func_no_args(i)
    print template_func_no_args(d)
    print template_func_with_arg(i)
    print template_func_with_arg(d)
    print template_func_two_fused(i, d)
    print template_func_two_fused(l, f)
    print TemplateFuncInMethod().meth(i)
    print TemplateFuncInMethod().meth(d)
