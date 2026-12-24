# mode: run
# ticket: t470


def func(**kwargs):
    """
    >>> func(**{'a' : 7})
    True
    >>> func(**SubDict())
    True
    >>> func(**NonDict())
    True
    """
    return type(kwargs) is dict and kwargs['a'] == 7


class NonDict(object):
   def __getitem__(self, k):
       assert k == 'a'
       return 7
   def keys(self):
       return ['a']

def call_non_dict_test():
    """
    >>> call_non_dict_test()
    True
    """
    return func(**NonDict())

def call_non_dict_test_kw():
    """
    >>> call_non_dict_test_kw()
    True
    """
    return func(b=5, **NonDict())


class SubDict(dict):
    def __init__(self):
        self['a'] = 7

def call_sub_dict_test():
    """
    >>> call_sub_dict_test()
    True
    """
    return func(**SubDict())

def call_sub_dict_test_kw():
    """
    >>> call_sub_dict_test_kw()
    True
    """
    return func(b=5, **SubDict())


class MultiDict(object):
    """
    Like multidict.MultiDict: items() returns every value of a key, [key] the first one.
    """
    def keys(self):
        return ['a']
    def items(self):
        return [('a', 7), ('a', 8)]
    def __getitem__(self, k):
        assert k == 'a'
        return 7

def call_multi_dict_test_kw():
    """
    >>> call_multi_dict_test_kw()
    True
    """
    return func(b=5, **MultiDict())


class DuplicateKeys(NonDict):
    def keys(self):
        return ['a', 'a']

def call_duplicate_keys_test(**kwargs):
    """
    >>> call_duplicate_keys_test()  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...got multiple values for keyword argument 'a'
    >>> call_duplicate_keys_test(b=5)  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...got multiple values for keyword argument 'a'
    """
    if kwargs:
        return func(b=5, **DuplicateKeys())
    return func(**DuplicateKeys(), **{})


def call_non_mapping_test(x):
    """
    >>> call_non_mapping_test([('a', 7)])  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...list...
    """
    return func(**x)

def call_non_mapping_test_kw(x):
    """
    >>> call_non_mapping_test_kw([('a', 7)])  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...list...
    """
    return func(b=5, **x)

def display_non_mapping_test(x):
    """
    >>> display_non_mapping_test([('a', 7)])
    Traceback (most recent call last):
    TypeError: 'list' object is not a mapping
    """
    return {**x}
