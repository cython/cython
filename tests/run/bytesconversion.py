# mode: run
# tag: pure3.16

class ObjectToBytes:
    def __bytes__(self):
        return b"foo"

class BytesSubclassToBytes(bytes):
    def __bytes__(self):
        return b"foo"

class BytesSubclassToBytesSubclass(bytes):
    def __new__(cls, content=""):
        return bytes.__new__(cls, 2*content)
    def __bytes__(self):
        return self

class BadTp:
    def __bytes__(self):
        return 2

class BadExc:
    def __bytes__(self):
        raise RuntimeError

def test_conversion(self):
    """
    >>> def validate(value, expected):
    ...    assert type(value) is bytes, type(value)   # Python 3.16 behaviour that we're backporting.
    ...    assert value == expected
    >>> validate(test_conversion(ObjectToBytes()), b"foo")
    >>> validate(test_conversion(BytesSubclassToBytes()), b"foo")
    >>> validate(test_conversion(BytesSubclassToBytesSubclass(b"foo")), b"foofoo")
    >>> validate(test_conversion(5), b"\\0\\0\\0\\0\\0")
    >>> test_conversion(None)  # doctest: +IGNORE_EXCEPTION_DETAIL
    Traceback (most recent call last):
        ...
    TypeError: cannot convert 'NoneType' object to bytes
    >>> test_conversion(BadTp())  # doctest: +IGNORE_EXCEPTION_DETAIL
    Traceback (most recent call last):
        ...
    TypeError: __bytes__ returned non-bytes (type int)
    >>> test_conversion(BadExc())
    Traceback (most recent call last):
        ...
    RuntimeError
    """
    return bytes(self)
