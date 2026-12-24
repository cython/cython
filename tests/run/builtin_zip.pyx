import cython


def skip_if_no_strict(f):
    import sys
    if sys.version_info < (3, 10):
        return None
    return f


def test_missing_type(l1, l2):
    """
    >>> test_missing_type([1], [2])
    tuple[Python object,Python object] object
    """
    for l in zip(l1, l2):
        print(cython.typeof(l))

@skip_if_no_strict
def test_missing_type_strict(l1, l2):
    """
    # Note - "tuple[Python object,Python object] object" would also
    # be acceptable but we don't currently infer that.
    >>> test_missing_type_strict([1], [2])
    Python object
    >>> test_missing_type_strict([1], [])  # doctest: +ELLIPSIS
    Traceback (most recent call last):
        ...
    ValueError: ...
    """
    for l in zip(l1, l2, strict=True):
        print(cython.typeof(l))

@skip_if_no_strict
def test_missing_type_strict_object(l1, l2, strict):
    """
    # Note - "tuple[Python object,Python object] object" would also
    # be acceptable but we don't currently infer that.
    >>> test_missing_type_strict_object([1], [2], True)
    Python object
    >>> test_missing_type_strict_object([1], [2, 3], False)
    Python object
    >>> test_missing_type_strict_object([1], [], True)  # doctest: +ELLIPSIS
    Traceback (most recent call last):
        ...
    ValueError: ...
    """
    for l in zip(l1, l2, strict=strict):
        print(cython.typeof(l))

# Just to check that strict being an iterable itself doesn't end up in the output type 
@skip_if_no_strict
def test_missing_type_strict_str(l1, l2, strict: str):
    """
    # Note - "tuple[Python object,Python object] object" would also
    # be acceptable but we don't currently infer that.
    >>> test_missing_type_strict_str([1], [2], "yes")
    Python object
    >>> test_missing_type_strict_str([1], [2, 3], "")
    Python object
    >>> test_missing_type_strict_str([1], [], "yes")  # doctest: +ELLIPSIS
    Traceback (most recent call last):
        ...
    ValueError: ...
    """
    for l in zip(l1, l2, strict=strict):
        print(cython.typeof(l))

@skip_if_no_strict
def test_missing_type_strict_unknown_kwds(l1, l2, kwds):
    """
    # Note - "tuple[Python object,Python object] object" would also
    # be acceptable but we don't currently infer that.
    >>> test_missing_type_strict_unknown_kwds([1], [2], {'strict': True})
    Python object
    >>> test_missing_type_strict_unknown_kwds([1], [2, 3], {'strict': False})
    Python object
    >>> test_missing_type_strict_unknown_kwds([1], [], {'strict': True})  # doctest: +ELLIPSIS
    Traceback (most recent call last):
        ...
    ValueError: ...
    """
    for l in zip(l1, l2, **kwds):
        print(cython.typeof(l))

def test_known_missing_type(l2):
    """
    >>> test_known_missing_type([2])
    tuple[int,Python object] object
    """
    l1: list[cython.int] = [1]
    for l in zip(l1, l2):
        print(cython.typeof(l))

def test_c_type():
    # FIXME: ctuple conversion to tuple object looses information about subscripted types
    """
    >>> test_c_type()
    tuple object
    """
    l1: list[cython.int] = [1]
    l2: list[cython.int] = [1]
    for l in zip(l1, l2):
        print(cython.typeof(l))

@skip_if_no_strict
def test_c_type_strict():
    """
    >>> test_c_type_strict()
    Python object
    """
    l1: list[cython.int] = [1]
    l2: list[cython.int] = [1]
    for l in zip(l1, l2, strict=True):
        print(cython.typeof(l))

def test_list_str_type():
    """
    >>> test_list_str_type()
    tuple[str object,str object] object
    """
    l1: list[str] = ['a']
    l2: list[str] = ['b']
    for l in zip(l1, l2):
        print(cython.typeof(l))

def test_str_type():
    """
    >>> test_str_type()
    tuple object
    tuple object
    """
    s1: str = 'ab'
    s2: str = 'cd'
    for l in zip(s1, s2):
        print(cython.typeof(l))

def test_bytes_type():
    """
    >>> test_bytes_type()
    tuple object
    tuple object
    """
    s1: bytes = b'ab'
    s2: bytes = b'cd'
    for l in zip(s1, s2):
        print(cython.typeof(l))

def test_str_int_type():
    """
    >>> test_str_int_type()
    tuple[str object,int object] object
    """
    l1: list[str] = ['a']
    l2: list[int] = [1]
    for l in zip(l1, l2):
        print(cython.typeof(l))

@skip_if_no_strict
def test_str_int_type_strict():
    """
    # Note - "tuple[Python object,Python object] object" would also
    # be acceptable but we don't currently infer that.
    >>> test_str_int_type_strict()
    Python object
    """
    l1: list[str] = ['a']
    l2: list[int] = [1]
    for l in zip(l1, l2, strict=True):
        print(cython.typeof(l))

cdef class A:
    pass

cdef class B(A):
    pass

def test_common_type():
    """
    >>> test_common_type()
    tuple[A,A,B,Python object] object
    tuple[A,A,B,Python object] object
    """
    l1: tuple[A, B] = (A(), B()) # Common type: A
    l2: tuple[B, A] = (B(), A()) # Common type: A
    l3: tuple[B, B] = (B(), B()) # Common type: B
    l4: tuple[A, int] = (A(), 5) # Common type: python object
    for l in zip(l1, l2, l3, l4):
        print(cython.typeof(l))

def _zip(l1, l2):
    return "Custom zip"

def test_overriden_zip():
    """
    >>> test_overriden_zip()
    """
    l1 = []
    l2 = []
    zip = _zip
    assert zip(l1, l2) == "Custom zip", zip(l1, l2)

def test_star():
    """
    >>> test_star()
    Python object
    """
    ll = [[1], [2]]
    for l in zip(*ll):
        print(cython.typeof(l))

@skip_if_no_strict
def test_star_strict():
    """
    >>> test_star_strict()
    Python object
    """
    ll = [[1], [2]]
    for l in zip(*ll, strict=True):
        print(cython.typeof(l))
