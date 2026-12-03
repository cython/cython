# mode: run
# tag: openmp, threads

import sys

cimport cython
cimport cython.parallel

include "skip_limited_api_helper.pxi"
from threading import Thread

cdef cython.pymutex global_lock

def _locked_available():
    """Check if locked() is available - now available on all Python versions"""
    # With da-woods' try-acquire implementation, locked() works everywhere
    return True

def test_can_check_locked():
    """
    Test can_check_locked() capability query.
    
    >>> test_can_check_locked()
    True
    """
    cdef cython.pymutex lock
    cdef int capability = lock.can_check_locked()
    
    # locked() is now available on all Python versions via try-acquire
    # can_check_locked() should always return True (1)
    
    expected_available = _locked_available()
    
    # Verify that can_check_locked() returns the correct value
    if expected_available:
        assert capability == 1, f"can_check_locked() should return 1 when locked() is available, got {capability}"
    else:
        assert capability == 0, f"can_check_locked() should return 0 when locked() is not available, got {capability}"
    
    return True

cdef void hide_the_reduction(int *x) noexcept nogil:
    x[0] = x[0] + 1

def global_lock_with_prange():
    """
    >>> global_lock_with_prange()
    5000
    """
    cdef int count = 0
    cdef int i
    for i in cython.parallel.prange(5000, nogil=True):
        with global_lock:
            hide_the_reduction(&count)
    return count

def local_lock_with_prange():
    """
    >>> local_lock_with_prange()
    5000
    """
    cdef int count = 0
    cdef int i
    cdef cython.pymutex lock
    for i in cython.parallel.prange(5000, nogil=True):
        with lock:
            hide_the_reduction(&count)
    return count

cdef class HasLockAttribute:
    cdef cython.pymutex lock

def lock_on_attribute(HasLockAttribute has_lock):
    """
    >>> lock_on_attribute(HasLockAttribute())
    5000
    """
    cdef int count = 0
    cdef int i
    for i in cython.parallel.prange(5000, nogil=True):
        with has_lock.lock:
            hide_the_reduction(&count)
    return count

def lock_in_closure():
    """
    >>> lock_in_closure()
    5000
    """
    cdef int count = 0
    cdef int i
    # pythread_type_lock and pymutex should behave basically the same. So test them both
    cdef cython.pythread_type_lock lock

    def inner():
        with lock:
            hide_the_reduction(&count)

    for i in cython.parallel.prange(5000, nogil=True):
        with gil:
            inner()

    return count 

def manual_acquire_release():
    """
    >>> manual_acquire_release()
    5000
    """
    cdef int count = 0
    cdef int i
    cdef cython.pymutex lock

    for i in cython.parallel.prange(5000, nogil=True):
        # Test it both with and without the GIL
        if i % 2 == 0:
            with gil:
                lock.acquire()
                hide_the_reduction(&count)
                lock.release()
        else:
            lock.acquire()
            hide_the_reduction(&count)
            lock.release()
    return count

# Although forbidden to pass a copy of the lock, pointers are fine
cdef void acquire_and_hide(cython.pymutex* l, int* i) nogil noexcept:
    with l[0]:
        hide_the_reduction(i)

def pass_as_pointer():
    """
    >>> pass_as_pointer()
    5000
    """
    cdef int count = 0
    cdef int i
    cdef cython.pymutex lock
    for i in cython.parallel.prange(5000, nogil=True):
        acquire_and_hide(&lock, &count)
    return count


def test_pymutex_locked_basic():
    """
    Test basic locked() functionality for pymutex.
    
    >>> test_pymutex_locked_basic() if _locked_available() else True
    True
    """
    cdef cython.pymutex lock
    
    # Lock should not be locked initially
    if lock.locked():
        return False
    
    # After acquiring, should be locked
    lock.acquire()
    if not lock.locked():
        lock.release()
        return False
    
    # After releasing, should not be locked
    lock.release()
    if lock.locked():
        return False
    
    return True


def test_pymutex_locked_with_statement():
    """
    Test locked() with context manager (with statement).
    
    >>> test_pymutex_locked_with_statement() if _locked_available() else True
    True
    """
    cdef cython.pymutex lock
    cdef bint was_locked_inside = False
    cdef bint was_unlocked_before = False
    cdef bint was_unlocked_after = False
    
    was_unlocked_before = not lock.locked()
    
    with lock:
        was_locked_inside = lock.locked()
    
    was_unlocked_after = not lock.locked()
    
    return was_unlocked_before and was_locked_inside and was_unlocked_after


def test_pymutex_locked_nogil():
    """
    Test locked() in nogil context.
    
    >>> test_pymutex_locked_nogil() if _locked_available() else True
    True
    """
    cdef cython.pymutex lock
    cdef bint result = False
    
    with nogil:
        if not lock.locked():
            lock.acquire()
            if lock.locked():
                lock.release()
                if not lock.locked():
                    result = True
    
    return result


def test_pymutex_locked_in_parallel():
    """
    Test locked() in parallel prange context.
    
    >>> test_pymutex_locked_in_parallel() if _locked_available() else True
    True
    """
    cdef cython.pymutex lock
    cdef int i
    cdef int failures = 0
    
    for i in cython.parallel.prange(100, nogil=True):
        # Each thread checks if unlocked, acquires, checks if locked, releases
        if not lock.locked():
            lock.acquire()
            if not lock.locked():
                failures = failures + 1
            lock.release()
    
    return failures == 0


def test_locked_on_attribute():
    """
    Test locked() on a lock stored as an attribute.
    
    >>> test_locked_on_attribute() if _locked_available() else True
    True
    """
    cdef HasLockAttribute obj = HasLockAttribute()
    
    if obj.lock.locked():
        return False
    
    obj.lock.acquire()
    result = obj.lock.locked()
    obj.lock.release()
    
    return result and not obj.lock.locked()


def test_global_lock_locked():
    """
    Test locked() on a global lock variable.
    
    >>> test_global_lock_locked() if _locked_available() else True
    True
    """
    if global_lock.locked():
        return False
    
    with global_lock:
        if not global_lock.locked():
            return False
    
    return not global_lock.locked()


# Using C is just a quick way to inject a few Python calls
# into the generator tests.  With generators and critical sections
# putting these calls between yields would definitely break.
# We don't expect the same to apply to pymutex but it makes the test
# a little more robust.
g = {}
exec(
    """
class C:
    x = 1
    def f(self):
        self.x += 1
    """, g, g)
C = g['C']
del g

def generator_local():
    """
    Really simple generator - a bit pointless because
    nothing outside it can access the lock, but it should still work.

    >>> g = generator_local()
    >>> next(g)
    1
    >>> C().f()  # inject Python "work"
    >>> next(g)
    2
    >>> try: next(g)
    ... except StopIteration: pass
    ... else: print("Fail")
    """
    cdef cython.pymutex m
    with m:
        yield 1
        yield 2

def generator_global(value_in):
    """
    >>> g = generator_global(1)
    >>> thread_func_result = None
    >>> def thread_func():
    ...    global thread_func_result
    ...    g2 = generator_global(2)
    ...    thread_func_result = [ x for x in g2 ]
    >>> next(g)
    1
    >>> from threading import Thread; t = Thread(target=thread_func); t.start()
    >>> assert thread_func_result is None  # blocked by lock
    >>> try: next(g)
    ... except StopIteration: pass
    ... else: print("Fail")
    >>> t.join(10.)
    >>> thread_func_result
    [2]
    """
    with global_lock:
        yield value_in

def make_captured_mutex_generator():
    """
    >>> gen_func = make_captured_mutex_generator()
    >>> g = gen_func('a')
    >>> thread_func_result = None
    >>> def thread_func():
    ...    global thread_func_result
    ...    thread_func_result = [ x for x in gen_func('b') ]
    >>> next(g)
    'a 0'
    >>> from threading import Thread; t = Thread(target=thread_func); t.start()
    >>> assert thread_func_result is None  # blocked by lock
    >>> C().f()  # dummy Python work
    >>> next(g)
    'a 1'
    >>> assert thread_func_result is None  # blocked by lock
    >>> try: next(g)
    ... except StopIteration: pass
    ... else: print("Fail")
    >>> t.join(10.)
    >>> thread_func_result
    ['b 0', 'b 1']
    """
    cdef cython.pymutex m
    def g(id):
        with m:
            yield f"{id} 0"
            yield f"{id} 1"
    return g

def generator_cclass(HasLockAttribute o, id):
    """
    >>> l = HasLockAttribute()
    >>> g1 = generator_cclass(l, 'a')
    >>> thread_func_result = None
    >>> def thread_func():
    ...    global thread_func_result
    ...    thread_func_result = [ x for x in generator_cclass(l, 'b') ]
    >>> next(g1)
    'a 0'
    >>> from threading import Thread; t = Thread(target=thread_func); t.start()
    >>> assert thread_func_result is None  # blocked by lock
    >>> C().f()  # dummy Python work
    >>> next(g1)
    'a 1'
    >>> assert thread_func_result is None  # blocked by lock
    >>> try: next(g1)
    ... except StopIteration: pass
    ... else: print("Fail")
    >>> t.join(10.)
    >>> thread_func_result
    ['b 0', 'b 1']
    """
    with o.lock:
        yield f"{id} 0"
        yield f"{id} 1"

def pymutex_with_gil():
    """
    >>> pymutex_with_gil()
    4000
    """
    cdef cython.pymutex lock
    cdef int count = 0
    def thread_func():
        nonlocal count
        for i in range(1000):
            with lock:
                count += 1
    threads = [ Thread(target=thread_func) for _ in range(4) ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return count

def old_lock_with_gil():
    """
    >>> old_lock_with_gil()
    4000
    """
    cdef cython.pythread_type_lock lock
    cdef int count = 0
    def thread_func():
        nonlocal count
        for i in range(1000):
            with lock:
                count += 1
    threads = [ Thread(target=thread_func) for _ in range(4) ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return count

def pymutex_without_gil():
    """
    >>> pymutex_without_gil()
    4000
    """
    cdef cython.pymutex lock
    cdef int count = 0
    def thread_func():
        nonlocal count
        with nogil:
            for i in range(1000):
                with lock:
                    count += 1
    threads = [ Thread(target=thread_func) for _ in range(4) ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return count

def old_lock_without_gil():
    """
    >>> old_lock_without_gil()
    4000
    """
    cdef cython.pythread_type_lock lock
    cdef int count = 0
    def thread_func():
        nonlocal count
        with nogil:
            for i in range(1000):
                with lock:
                    count += 1
    threads = [ Thread(target=thread_func) for _ in range(4) ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return count

cdef void pymutex_unknown_gil_impl(cython.pymutex* lock, int* count) nogil noexcept:
    with lock[0]:
        count[0] += 1

def pymutex_unknown_gil():
    """
    >>> pymutex_unknown_gil()
    4000
    """
    cdef cython.pymutex lock
    cdef int count = 0
    def thread_func():
        for i in range(1000):
            if i % 2:
                pymutex_unknown_gil_impl(&lock, &count)
            else:
                with nogil:
                    pymutex_unknown_gil_impl(&lock, &count)
    threads = [ Thread(target=thread_func) for _ in range(4) ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return count

cdef void old_lock_unknown_gil_impl(cython.pythread_type_lock* lock, int* count) nogil noexcept:
    with lock[0]:
        count[0] += 1

def old_lock_unknown_gil():
    """
    >>> old_lock_unknown_gil()
    4000
    """
    cdef cython.pythread_type_lock lock
    cdef int count = 0
    def thread_func():
        for i in range(1000):
            if i % 2:
                old_lock_unknown_gil_impl(&lock, &count)
            else:
                with nogil:
                    old_lock_unknown_gil_impl(&lock, &count)
    threads = [ Thread(target=thread_func) for _ in range(4) ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return count


# The tests below check that "with lock:" keeps the object that contains the lock alive
# until the lock is released, and releases it then, on every way out of the block.
# The release log relies on reference counting, so on PyPy and GraalPy they only
# check that the code runs.

def skip_release_log_on_pypy_and_graalpy(f):
    import platform
    if platform.python_implementation() in ("PyPy", "GraalVM"):
        f.__doc__ = f.__doc__.split(">>> release_log")[0]
    return f

release_log = []

cdef struct LockRef:
    int other
    cython.pymutex *lock

cdef class LoggedRelease:
    cdef cython.pymutex lock
    cdef LockRef ref

    def __cinit__(self):
        self.ref.lock = &self.lock

    def __dealloc__(self):
        release_log.append("released while locked" if self.lock.locked() else "released")

@skip_release_log_on_pypy_and_graalpy
def break_from_lock():
    """
    >>> break_from_lock()
    >>> release_log
    ['released', 'after loop']
    """
    release_log.clear()
    while True:
        with LoggedRelease().lock:
            break
    release_log.append("after loop")

@skip_release_log_on_pypy_and_graalpy
def return_from_lock():
    """
    >>> return_from_lock()
    >>> release_log
    ['released']
    """
    release_log.clear()
    with LoggedRelease().lock:
        return

@skip_release_log_on_pypy_and_graalpy
def reassign_lock_owner():
    """
    >>> reassign_lock_owner()
    >>> release_log
    ['released', 'after with']
    """
    cdef LoggedRelease owner = LoggedRelease()
    release_log.clear()
    with owner.lock:
        owner = None
    release_log.append("after with")

@skip_release_log_on_pypy_and_graalpy
def reassign_lock_owner_through_struct():
    """
    >>> reassign_lock_owner_through_struct()
    >>> release_log
    ['released', 'after with']
    """
    cdef LoggedRelease owner = LoggedRelease()
    release_log.clear()
    with owner.ref.lock[0]:
        owner = None
    release_log.append("after with")

@skip_release_log_on_pypy_and_graalpy
def close_generator_in_lock():
    """
    >>> generator = close_generator_in_lock()
    >>> next(generator)
    >>> generator.close()
    >>> release_log
    ['released']
    """
    release_log.clear()
    with LoggedRelease().lock:
        yield

# The expression for a lock can hold references that the "with" statement doesn't need
# (here an argument of the call that returns the lock).  They must be released on every
# way out of the block too.

cdef cython.pymutex* select_lock(use_first, cython.pymutex *first, cython.pymutex *second) noexcept:
    return first if use_first else second

@skip_release_log_on_pypy_and_graalpy
def break_from_selected_lock():
    """
    >>> break_from_selected_lock()
    >>> release_log
    ['released', 'after loop']
    """
    cdef cython.pymutex first, second
    release_log.clear()
    while True:
        with select_lock(LoggedRelease(), &first, &second)[0]:
            break
    release_log.append("after loop")
