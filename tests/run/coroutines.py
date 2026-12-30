# cython: language_level=3
# mode: run
# tag: pep492, pure3.5, gh1462, async, await, gh7448

import cython

def skip_in_limited_api(f):
    # CYTHON_COMPILING_IN_LIMITED_API is cdef extern in pxd file
    if not cython.compiled or not CYTHON_COMPILING_IN_LIMITED_API:
        return f

# Limited API isn't able to return useful frames for coroutines
@skip_in_limited_api
async def test_coroutine_frame(awaitable):
    """
    >>> class Awaitable(object):
    ...     def __await__(self):
    ...         return iter([2])

    >>> coro = test_coroutine_frame(Awaitable())
    >>> import types
    >>> isinstance(coro.cr_frame, types.FrameType) or coro.cr_frame
    True
    >>> coro.cr_frame is coro.cr_frame  # assert that it's cached
    True
    >>> coro.cr_frame.f_code is not None
    True
    >>> code_obj = coro.cr_frame.f_code
    >>> code_obj.co_argcount
    1
    >>> code_obj.co_varnames
    ('awaitable', 'b')

    >>> next(coro.__await__())  # avoid "not awaited" warning
    2
    """
    b = await awaitable
    return b


@skip_in_limited_api
def test_inspect_states():
    """
    >>> test_inspect_states()
    """
    import inspect
    import sys

    if sys.version_info < (3, 11):
        return

    def gen():
        yield
        assert not g.gi_suspended
        yield inspect.getgeneratorstate(g)

    g = gen()
    assert inspect.getgeneratorstate(g) == inspect.GEN_CREATED
    next(g)
    assert inspect.getgeneratorstate(g) == inspect.GEN_SUSPENDED
    assert next(g) == inspect.GEN_RUNNING
    g.close()
    assert inspect.getgeneratorstate(g) == inspect.GEN_CLOSED

    class Pause:
        def __await__(self):
            yield

    async def coro():
        await Pause()
        assert not c.cr_suspended
        assert inspect.getcoroutinestate(c) == inspect.CORO_RUNNING
        await Pause()

    c = coro()
    assert inspect.getcoroutinestate(c) == inspect.CORO_CREATED
    c.send(None)
    assert inspect.getcoroutinestate(c) == inspect.CORO_SUSPENDED
    c.send(None)
    c.close()
    assert inspect.getcoroutinestate(c) == inspect.CORO_CLOSED

    if hasattr(inspect, 'getasyncgenstate'):
        import asyncio

        async def agen():
            yield
            assert not ag.ag_suspended
            yield inspect.getasyncgenstate(ag)

        async def run():
            assert ag.ag_frame.f_code is ag.ag_code
            assert inspect.getasyncgenstate(ag) == inspect.AGEN_CREATED
            await ag.__anext__()
            assert inspect.getasyncgenstate(ag) == inspect.AGEN_SUSPENDED
            assert await ag.__anext__() == inspect.AGEN_RUNNING
            await ag.aclose()
            assert inspect.getasyncgenstate(ag) == inspect.AGEN_CLOSED

        ag = agen()
        asyncio.run(run())


# gh1462: Using decorators on coroutines.

def pass_through(func):
    return func


@pass_through
async def test_pass_through():
    """
    >>> t = test_pass_through()
    >>> try: t.send(None)
    ... except StopIteration as ex:
    ...     print(ex.args[0] if ex.args else None)
    ... else: print("NOT STOPPED!")
    None
    """


@pass_through(pass_through)
async def test_pass_through_with_args():
    """
    >>> t = test_pass_through_with_args()
    >>> try: t.send(None)
    ... except StopIteration as ex:
    ...     print(ex.args[0] if ex.args else None)
    ... else: print("NOT STOPPED!")
    None
    """
