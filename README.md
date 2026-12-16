# Imperial Test

[![CI](https://github.com/KylesWilliams/imperial-test/actions/workflows/tests.yml/badge.svg)](https://github.com/KylesWilliams/imperial-test/actions)

**v0.3.0 development preview · MIT · Lua 5.1 / GLua**

Small dependency-free test runner with assertions, per-case fixtures, function spies and structured results.

Run from the repository root: `lua5.1 tests/test_runner.lua` or `lua5.1 examples/basic.lua`.

```lua
local T = dofile("lua/imperial_test/runner.lua")
local suite = T.suite("example")
suite.beforeEach = function(ctx) ctx.value = 2 end
suite:test("double", function(ctx) T.equal(ctx.value * 2, 4) end)
os.exit(T.report(suite:run()) and 0 or 1)
```

For GMod, place the repository in garrysmod/addons/imperial-test; the autorun file exposes ImperialTest. Do not use os.exit in GMod. Use report or inspect the result table instead.

Limitations: synchronous tests only; no automatic engine mocks, sandboxing or game integration verification. CI is configured; consult Actions for actual results. See ROADMAP.md for future scope.

Independent project; no private Imperial server code included.

## Extended API

Use `T.deepEqual(a,b)` for plain tables (table keys are compared by identity), `T.near(a,b,tolerance)` for floating point values, and `mock.reset()` to clear captured calls. `T.json(suite:run())` returns a JSON report with names, pass/fail counts, and errors. Ensure test names and error strings are UTF-8; review logs for secrets before sharing.

## Scoped mocks and spies

`T.withMock(table,key,replacement,callback,...)` replaces one raw table member during a synchronous callback, restores it on success or error, and preserves multiple return values. Avoid using this on live engine globals, asynchronous work or yielding callbacks. `T.spy(fn)` provides `invoke(...)`, `count()`, `calledWith(...)` (exact argument count and identity/value matching), and `reset()`. These helpers are not a sandbox and cannot undo other side effects of a test.
