# mode: error
# ticket: 7111

import dataclasses

dataclass_kwargs = {"order": True}

@dataclasses.dataclass(**dataclass_kwargs)
cdef class UnpackedKeywordArgs:
    a: int

_ERRORS = """
8:22: Compile-time keyword arguments must be explicit.
"""
