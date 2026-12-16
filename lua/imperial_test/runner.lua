local T = {}
T.version = "0.1.0"
local unpack = unpack or table.unpack
function T.equal(actual, expected, message)
    if actual ~= expected then
        error(message or ("expected "..tostring(expected)..", got "..tostring(actual)), 2)
    end
end
function T.truthy(value, message) if not value then error(message or "expected truthy value", 2) end end
function T.raises(fn)
    local ok, err = pcall(fn)
    if ok then error("expected an error", 2) end
    return err
end
function T.mock(fn)
    local mock = {calls = {}}
    mock.invoke = function(...)
        mock.calls[#mock.calls+1] = {n=select("#",...), ...}
        if fn then return fn(...) end
    end
    return mock
end
function T.suite(name)
    local s = {name=name, cases={}}
    function s:test(label, fn) assert(type(fn)=="function"); self.cases[#self.cases+1]={name=label,fn=fn}; return self end
    function s:run()
        local result={name=self.name, passed=0, failed=0, cases={}}
        for _,case in ipairs(self.cases) do
            local context={}
            local ok, err=pcall(function()
                if self.beforeEach then self.beforeEach(context) end
                case.fn(context)
            end)
            local clean, cleanErr=pcall(function() if self.afterEach then self.afterEach(context) end end)
            local pass=ok and clean
            local message
            if not ok then message=tostring(err) end
            if not clean then message=(message and message.."; " or "").."teardown: "..tostring(cleanErr) end
            result.cases[#result.cases+1]={name=case.name,passed=pass,error=message}
            if pass then result.passed=result.passed+1 else result.failed=result.failed+1 end
        end
        return result
    end
    return s
end
function T.report(result, write)
    write=write or print
    for _,c in ipairs(result.cases) do write((c.passed and "PASS " or "FAIL ")..c.name..(c.error and ": "..c.error or "")) end
    write(string.format("%s: %d passed, %d failed",result.name,result.passed,result.failed))
    return result.failed==0
end
return T
