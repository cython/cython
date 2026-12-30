INF = float('inf')


def fmod(double a, double b):
    """
    >>> fmod(7, 1.25)
    0.75
    >>> fmod(-7, 1.25), fmod(7, -1.25), fmod(-7, -1.25)
    (0.5, -0.5, -0.75)
    >>> fmod(7, INF), fmod(-7, -INF), fmod(0, INF)
    (7.0, -7.0, 0.0)
    >>> fmod(-7, INF), fmod(7, -INF)
    (inf, -inf)
    >>> fmod(4, 2), fmod(-4, 2), fmod(4, -2), fmod(-4, -2)
    (0.0, 0.0, -0.0, -0.0)
    >>> fmod(INF, 2), fmod(7, float('nan'))
    (nan, nan)
    >>> fmod(7, 0)
    Traceback (most recent call last):
    ZeroDivisionError: float divmod()
    """
    return a % b


def fmodf(float a, float b):
    """
    >>> fmodf(7, 1.25), fmodf(-7, 1.25)
    (0.75, 0.5)
    >>> fmodf(7, INF), fmodf(-7, INF)
    (7.0, inf)
    """
    return a % b


def fmodl(long double a, long double b):
    """
    >>> fmodl(7, 1.25), fmodl(-7, 1.25)
    (0.75, 0.5)
    >>> fmodl(7, INF), fmodl(-7, INF)
    (7.0, inf)
    """
    return a % b
