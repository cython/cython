# mode: run
# ticket: 6527

cdef class OptionalOwner:
    """
    >>> class Holder:
    ...     attr = OptionalOwner()

    >>> instance, owner = Holder().attr
    >>> isinstance(instance, Holder), owner is Holder
    (True, True)
    >>> Holder.attr[0] is None
    True

    >>> OptionalOwner().__get__(1)
    (1, None)
    >>> OptionalOwner().__get__(1, 2)
    (1, 2)
    """
    def __get__(self, instance, owner=None):
        return instance, owner


cdef class RequiredOwner:
    """
    >>> RequiredOwner().__get__(1)
    (1, None)
    >>> RequiredOwner().__get__(1, 2)
    (1, 2)
    """
    def __get__(self, instance, owner):
        return instance, owner
