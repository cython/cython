# mode: run
# cython: language_level=3

# PEP 758 (Python 3.14): "except A, B:" means "except (A, B):".


def three_types_trailing_comma(exc):
    """
    >>> three_types_trailing_comma(ValueError)
    'caught ValueError'
    >>> three_types_trailing_comma(TypeError)
    'caught TypeError'
    >>> three_types_trailing_comma(KeyError)
    'caught KeyError'
    >>> three_types_trailing_comma(IndexError)
    'not caught IndexError'
    """
    try:
        raise exc
    except ValueError, TypeError, KeyError,:
        return f"caught {exc.__name__}"
    except Exception:
        return f"not caught {exc.__name__}"


def trailing_comma(exc):
    """
    >>> trailing_comma(ValueError)
    'caught ValueError'
    >>> trailing_comma(TypeError)
    'not caught TypeError'
    """
    try:
        raise exc
    except ValueError,:
        return f"caught {exc.__name__}"
    except Exception:
        return f"not caught {exc.__name__}"


def two_types_trailing_comma(exc):
    """
    >>> two_types_trailing_comma(ValueError)
    'caught ValueError'
    >>> two_types_trailing_comma(TypeError)
    'caught TypeError'
    >>> two_types_trailing_comma(KeyError)
    'not caught KeyError'
    """
    try:
        raise exc
    except ValueError, TypeError,:
        return f"caught {exc.__name__}"
    except Exception:
        return f"not caught {exc.__name__}"
