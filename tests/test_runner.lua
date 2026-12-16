local T=dofile("lua/imperial_test/runner.lua")
local s=T.suite("runner")
local cleanup=0
s.beforeEach=function(ctx) ctx.value=1 end
s.afterEach=function() cleanup=cleanup+1 end
s:test("success",function(ctx) T.equal(ctx.value,1) end)
s:test("failure",function() error("intentional") end)
s:test("mock",function() local m=T.mock(function(x) return x*2 end); T.equal(m.invoke(3,nil),6); T.equal(m.calls[1].n,2) end)
local result=s:run()
assert(result.passed==2 and result.failed==1 and cleanup==3)
assert(not T.report(result,function() end))
assert(T.raises(function() error("yes") end))
local teardown=T.suite("teardown")
teardown.afterEach=function() error("cleanup") end
teardown:test("case",function() end)
assert(teardown:run().failed==1)
print("Runner self-tests passed")

T.deepEqual({a={1,2}}, {a={1,2}})
assert(not pcall(function() T.deepEqual({a=1},{a=2}) end))
local a,b={},{}
a.self=a; b.self=b
T.deepEqual(a,b)
assert(not pcall(function() T.deepEqual(a,{self={}}) end))
T.near(0.1+0.2,0.3)
assert(not pcall(function() T.near(1,2,0.1) end))
local m=T.mock()
m.invoke("x",nil)
assert(m.calls[1].n==2)
m.reset()
assert(#m.calls==0)
local j=T.suite('quote"')
j:test("line\nbreak",function() error("oops") end)
local report=T.json(j:run())
assert(report:find('quote\\"',1,true))
assert(report:find('line\\u000abreak',1,true))
assert(report:find('"failed":1',1,true))
print("Extended test framework checks passed")
