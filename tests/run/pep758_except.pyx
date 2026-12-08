# mode: run
# cython: language_level=3

# PEP 758 (Python 3.14): "except A, B:" means "except (A, B):".


try:
    raise TypeError("module level")
except ValueError, TypeError:
    caught_at_module_level = True


def module_level():
    """
    >>> module_level()
    (True, True)
    """
    # The Python 2 meaning would have rebound the name TypeError.
    return caught_at_module_level, isinstance(TypeError, type)


def two_types(exc):
    """
    >>> two_types(ValueError)
    'caught ValueError'
    >>> two_types(TypeError)
    'caught TypeError'
    >>> two_types(KeyError)
    'not caught KeyError'
    """
    try:
        raise exc
    except ValueError, TypeError:
        return f"caught {exc.__name__}"
    except Exception:
        return f"not caught {exc.__name__}"


class Types:
    first = ValueError
    second = TypeError


def attribute_types(exc):
    """
    >>> attribute_types(ValueError)
    'caught ValueError'
    >>> attribute_types(TypeError)
    'caught TypeError'
    >>> attribute_types(KeyError)
    'not caught KeyError'
    >>> Types.second is TypeError
    True
    """
    try:
        raise exc
    except Types.first, Types.second:
        return f"caught {exc.__name__}"
    except Exception:
        return f"not caught {exc.__name__}"


def item_types(exc, types):
    """
    >>> types = [ValueError, TypeError]
    >>> item_types(ValueError, types)
    'caught ValueError'
    >>> item_types(TypeError, types)
    'caught TypeError'
    >>> item_types(KeyError, types)
    'not caught KeyError'
    >>> types == [ValueError, TypeError]
    True
    """
    try:
        raise exc
    except types[0], types[1]:
        return f"caught {exc.__name__}"
    except Exception:
        return f"not caught {exc.__name__}"


def three_types(exc):
    """
    >>> three_types(ValueError)
    'caught ValueError'
    >>> three_types(TypeError)
    'caught TypeError'
    >>> three_types(KeyError)
    'caught KeyError'
    >>> three_types(IndexError)
    'not caught IndexError'
    """
    try:
        raise exc
    except ValueError, TypeError, KeyError:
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
