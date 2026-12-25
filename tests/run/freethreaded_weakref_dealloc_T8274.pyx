# mode: run
# tag: threads

# cython: freethreading_compatible=True

import gc
from threading import Barrier, Thread
from weakref import ref


cdef class Weakrefable:
    cdef object __weakref__


def _drop_weakrefs(instances, start):
    refs = [ref(instance) for instance in instances]
    start.wait()
    while refs:
        refs.pop()


def race_weakref_dealloc():
    """
    >>> race_weakref_dealloc()
    """
    instances = [Weakrefable() for _ in range(10000)]
    start = Barrier(2)
    thread = Thread(target=_drop_weakrefs, args=(instances, start))
    thread.start()
    start.wait()
    # Each thread drops objects it created, with no synchronization between drops.
    while instances:
        instances.pop()
    thread.join()


def _make_weakref(callback):
    instance = Weakrefable()
    return ref(instance, callback)


def weakref_callback():
    """
    >>> weakref_callback()
    (True, 1)
    """
    calls = []
    wr = _make_weakref(calls.append)
    gc.collect()
    return wr() is None, len(calls)
