-- Native world settings UI: reconfigure only two identified rows.
-- Does not write saves, game settings or inventory. Unknown signatures fail closed.
local M={}
local MENU="/Game/Pal/Blueprint/UI/UserInterface/Title/WBP_Title_WorldSettings.WBP_Title_WorldSettings_C"
local ROW="/Game/Pal/Blueprint/UI/UserInterface/Title/WBP_Title_WorldSettings_ListContent.WBP_Title_WorldSettings_ListContent_C"
local function try(f,...)local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function fname(o)
 local n=call(call(o,"GetFName"),"ToString");if type(n)~="string" then n=call(o,"GetName")end
 if type(n)~="string" then local full=call(o,"GetFullName");n=type(full)=="string" and full:match("([^%.:/ ]+)$") end
 return n
end
local function near(a,b)return finite(a) and math.abs(a-b)<.00001 end
local targets={
 WorldSettings_ItemWeightRate="weight",WorldSettings_ItemWeight="weight",
 WorldSettings_CollectionDropRate="gather",WorldSettings_CollectionDrop="gather",
 WorldSettings_WorkSpeedRate="work",WorldSettings_WorkSpeed="work"
}
function M.plan(key,value,lo,hi)
 if not finite(value) or not finite(lo) or not finite(hi) or lo>=hi or value<lo or value>hi then return end
 if key=="work" and lo<=2 and hi>=2 then return 2,lo,hi end
 if key=="gather" and near(hi,3) then return value,lo,5 end
 if key=="weight" and lo>=0 and lo<=.1 and hi>=1 and hi<=10 and value>=.001 then return value,.001,hi end
end
function M.new(log,config)
 local self={};local reenter=false;local seen={};local installed={};local retries=0;local rowIds={}
 local function note(k,msg)if not seen[k] then seen[k]=true;log("WORLD LIMITS "..msg)end end
 function self.row(ctx,...)
  if reenter then return end
  local row=call(ctx,"get");if not valid(row) then return end
  local key=targets[fname(row)] or rowIds[call(row,"GetAddress") or false]
  if not key then return end
  if config and ((key=="work" and not config.workActive()) or (key~="work" and not config.titleActive())) then return end
  local packed=table.pack(...)
  if packed.n~=3 then note(key.."arity",key.." setup has "..packed.n.." parameters; no changes");return end
  local v,lo,hi=call(packed[1],"get"),call(packed[2],"get"),call(packed[3],"get")
  local nv,nlo,nhi=M.plan(key,v,lo,hi)
  if not nv then note(key.."skip",key.." rejected native setup values "..tostring(v)..","..tostring(lo)..","..tostring(hi));return end
  local oldFlag,oldStep=get(row,"IsOverrideSliderStep"),get(row,"OverrideSliderStepValue")
  if key=="weight" and (type(oldFlag)~="boolean" or not finite(oldStep)) then note("step","weight step fields unavailable; not changed");return end
  local method=get(row,"SetupFloatValue")
  if method==nil then return end
  reenter=true
  local ok,e=pcall(function()
   if key=="weight" then
    row.IsOverrideSliderStep=true;row.OverrideSliderStepValue=.001
    assert(get(row,"IsOverrideSliderStep")==true and near(get(row,"OverrideSliderStepValue"),.001),"step readback failed")
   end
   row:SetupFloatValue(nv,nlo,nhi)
  end)
  if not ok then
   pcall(function()
    if key=="weight" then row.IsOverrideSliderStep=oldFlag;row.OverrideSliderStepValue=oldStep end
    row:SetupFloatValue(v,lo,hi)
   end)
   note(key.."err",key.." setup failed; original range restoration attempted: "..tostring(e))
  else note(key.."ok",key.." native setup invoked value="..nv.." min="..nlo.." max="..nhi.."; verify slider and persistence in game")end
  reenter=false
 end
 function self.inspect(ctx)
  local menu=call(ctx,"get");if not valid(menu) then return end
  for field,key in pairs(targets) do
   local row=get(menu,field)
   if valid(row) then
    local address=call(row,"GetAddress");if address then rowIds[address]=key end
    note(field,"native row "..field.." found; actual name="..tostring(fname(row)).."; SetupFloatValue="..tostring(get(row,"SetupFloatValue")~=nil))
    local function evidence(o,prefix)
     local cls=call(o,"GetClass")
     call(cls,"ForEachProperty",function(p)
      local n=call(p,"GetName")
      if type(n)=="string" then
       local k=n:lower()
       if k:find("min",1,true) or k:find("max",1,true) or k:find("value",1,true) or k:find("step",1,true) or k:find("digit",1,true) then
        local x=get(o,n);if finite(x) or type(x)=="boolean" then note(field..prefix..n,field.." "..prefix..n.."="..tostring(x))end
       end
      end
     end)
    end
    evidence(row,"row.");evidence(get(row,"WBP_OptionSettings_ListContentSlider"),"slider.")
   end
  end
  local cls=call(menu,"GetClass")
  call(cls,"ForEachProperty",function(p)
   local n=call(p,"GetName")
   if type(n)=="string" and (n:lower():find("weight",1,true) or n:lower():find("collection",1,true)) then note(n,"title property "..n)end
  end)
  local panel=get(menu,"ScrollBox_DifficultySetting")
  local n=call(panel,"GetChildrenCount")
  if finite(n) and n<=150 then
   for i=0,n-1 do local row=call(panel,"GetChildAt",i);local nn=fname(row)
    if type(nn)=="string" and (nn:lower():find("weight",1,true) or nn:lower():find("collection",1,true) or nn:lower():find("gather",1,true)) then note(nn,"scroll row "..nn)end
   end
  end
 end
 function self.install()
  if type(RegisterHook)~="function" or type(StaticFindObject)~="function" then return end
  retries=retries+1
  for path,fn in pairs({[ROW..":SetupFloatValue"]=self.row,[MENU..":Setup"]=self.inspect}) do
   if not installed[path] and valid(try(StaticFindObject,path)) then
    local ok=pcall(RegisterHook,path,fn)
    if ok then installed[path]=true;note(path,"hook active "..path)end
   end
  end
  if retries==5 and not installed[ROW..":SetupFloatValue"] then note("nohook","native float setup symbol not found; no slider edits")end
 end
 return self
end
return M
