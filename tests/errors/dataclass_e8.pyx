# mode: error
# ticket: 7111

import dataclasses

dataclass_args = ()

@dataclasses.dataclass(*dataclass_args)
cdef class UnpackedPositionalArgs:
    a: int

_ERRORS = """
8:22: Compile-time keyword arguments must be explicit.
"""
