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
