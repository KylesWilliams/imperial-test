local T = {}
T.version = "0.3.0"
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
    function mock.reset() mock.calls = {} end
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
-- Structural comparison for plain Lua tables, including cyclic references.
function T.deepEqual(actual, expected, message)
    local left,right={},{}
    local function compare(a,b)
        if type(a)~=type(b) then return false end
        if type(a)~="table" then return rawequal(a,b) end
        if left[a] or right[b] then return left[a]==b and right[b]==a end
        left[a],right[b]=b,a
        for k,v in pairs(a) do
            if not compare(v,rawget(b,k)) then return false end
        end
        for k in pairs(b) do if rawget(a,k)==nil then return false end end
        return true
    end
    if not compare(actual,expected) then error(message or "tables differ",2) end
end
function T.near(actual, expected, tolerance)
    tolerance=tolerance or 1e-9
    assert(type(actual)=="number" and type(expected)=="number" and type(tolerance)=="number" and tolerance>=0 and tolerance<math.huge,"expected numbers and finite tolerance")
    if not (math.abs(actual-expected)<=tolerance) then error("values differ beyond tolerance",2) end
end
-- JSON encoder for runner results only; no external dependency.
local function jsonString(s)
    return '"'..tostring(s):gsub('[%z\1-\31\\"]',function(c)
        if c=='"' or c=='\\' then return '\\'..c end
        return string.format("\\u%04x",string.byte(c))
    end)..'"'
end
function T.json(result)
    local rows={}
    for _,c in ipairs(result.cases) do
        rows[#rows+1]='{"name":'..jsonString(c.name)..',"passed":'..tostring(c.passed)..',"error":'..(c.error and jsonString(c.error) or "null")..'}'
    end
    return '{"name":'..jsonString(result.name)..',"passed":'..result.passed..',"failed":'..result.failed..',"cases":['..table.concat(rows,",")..']}'
end


-- Scoped replacement of table members, restored even when the callback errors.
function T.withMock(target,key,replacement,callback,...)
    assert(type(target)=="table" and key~=nil and type(callback)=="function","invalid mock arguments")
    local original=rawget(target,key)
    rawset(target,key,replacement)
    local function pack(...) return {n=select("#",...),...} end
    local result=pack(pcall(callback,...))
    rawset(target,key,original)
    if not result[1] then error(result[2],0) end
    return unpack(result,2,result.n)
end

function T.spy(fn)
    assert(fn==nil or type(fn)=="function","invalid spy callback")
    local mock=T.mock(fn)
    function mock.count() return #mock.calls end
    function mock.calledWith(...)
        local args={n=select("#",...),...}
        for _,call in ipairs(mock.calls) do
            if call.n==args.n then
                local same=true
                for i=1,args.n do if not rawequal(call[i],args[i]) then same=false break end end
                if same then return true end
            end
        end
        return false
    end
    return mock
end

return T
