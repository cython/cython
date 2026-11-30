# mode: compile
# ticket: 7364
# cython: auto_cpdef=True

class PlainClass:
    def __init__(self, value: int):
        self.value = value

    def method(self, value: int):
        return value


def module_function(value: int):
    return value
