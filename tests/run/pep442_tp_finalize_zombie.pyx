# mode: run

from __future__ import print_function

import gc

# Resurrection from __del__ of a class that is not GC tracked, which gets
# __del__ called more than once.  CPython keeps the "already finalized" bit in
# the GC header, so a type without Py_TPFLAGS_HAVE_GC has nowhere to hold it
# and tp_finalize runs again on each deallocation; PEP 442 calls this out as
# the one way a non-GC finalizer can run twice, and the C-API docs now describe
# the de-duplication as GC-only and subject to change.  This lives in its own
# file because PyPy cannot do it at all, see pypy_bugs.txt.  The GC tracked
# version of the same test, which only resurrects once, is
# test_gc_zombie_object in pep442_tp_finalize.


cdef class zombie_object:
    def __del__(self):
        global global_zombie_object
        print("del")
        global_zombie_object = self

    def __dealloc__(self):
        print("dealloc")

def test_zombie_object():
    """
    >>> test_zombie_object()
    start
    del
    del global
    del
    finish
    """
    global global_zombie_object
    print("start")
    i = zombie_object()
    i = None
    print("del global")
    del global_zombie_object
    gc.collect()
    print("finish")
