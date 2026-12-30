-- Workshop: independent read-only diagnostic for the buildable remote terminal.
local p=debug.getinfo(1,"S").source:gsub("^@","")
local folder=p:match("^(.*[/\\])")
if not folder then return end
local function log(s)print("[Bitsbb01RemoteTerminalCheck] "..tostring(s).."\n")end
local function try(f,...)if type(f)~="function"then return end;local ok,v=pcall(f,...);if ok then return v end end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local A={call=call,valid=function(o)return call(o,"IsValid")==true end,
 get=function(o,k)return try(function()return o[k]end)end,
 find=function(x)return try(StaticFindObject,x)end,tables=function()return try(FindAllOf,"DataTable")or{}end}
local C=dofile(folder.."bbpv_remote_check.lua")
local last,attempts="",0
local function tick()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 local result=C.check(A,pc);local msg=C.summary(result)
 if msg~=last then log(msg);last=msg end
 if result.context then attempts=attempts+1 else attempts=0 end
end
log("v0.7.26 buildable Palbox Control Device; placement validation only")
if type(LoopInGameThreadWithDelay)=="function"then
 LoopInGameThreadWithDelay(4000,function()if attempts<4 then local ok,e=pcall(tick);if not ok then log("check unavailable: "..tostring(e));attempts=4 end end end)
end
