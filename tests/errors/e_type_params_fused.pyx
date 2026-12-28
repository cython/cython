# mode: error

ctypedef fused F:
    int
    double

def f[A](F x):
    pass

_ERRORS = """
7:0: Type parameters cannot be used on fused functions.
"""
