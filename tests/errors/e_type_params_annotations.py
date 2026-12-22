# mode: error

def argument[T](x: (a := int)):
    pass


def star_argument[T](*args: (a := int)):
    pass


def starstar_argument[T](**kwargs: (a := int)):
    pass


def returned[T]() -> (a := int):
    pass


def yielded[T]() -> (yield):
    pass


def allowed[T](x=(a := 1), *args: (lambda: (b := int))) -> (lambda: (yield)):
    pass


_ERRORS = """
3:22: named expression cannot be used within the definition of a generic
7:31: named expression cannot be used within the definition of a generic
11:38: named expression cannot be used within the definition of a generic
15:24: named expression cannot be used within the definition of a generic
19:21: yield expression cannot be used within the definition of a generic
"""
