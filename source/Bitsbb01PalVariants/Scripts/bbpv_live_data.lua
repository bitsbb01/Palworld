-- Existing numeric rows only. No native arrays, IDs, row additions, or saved-game writes.
local M={}
local function safe(f,...)local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return safe(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return safe(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o)and call(o,"GetAddress")or nil end
local function equal(a,b)return type(a)=="number"and type(b)=="number"and a==a and b==b and math.abs(a-b)<0.00001 end
local function finite(x)return type(x)=="number" and x==x and math.abs(x)<1e9 end
local function context()
 local h=safe(require,"UEHelpers");local pc=h and safe(h.GetPlayerController)
 if not valid(pc)or call(pc,"HasAuthority")~=true or (call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true)then return nil end
 local pawn=call(pc,"K2_GetPawn");if not valid(pawn)then return nil end
 local n=call(pc,"GetNetMode")
 if n~=0 and n~="Standalone"and n~="NM_Standalone"and(n~=nil or call(safe(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pawn)~=true)then return nil end
 return addr(call(pawn,"GetWorld"))
end
local function tableFor(name)
 local list=safe(FindAllOf,"DataTable");local chosen
 for _,o in ipairs(type(list)=="table"and list or {})do
  local full=call(o,"GetFullName")
  if addr(o)and type(full)=="string"and full:match("^DataTable /Game/")and full:sub(-#name-1)=="."..name then
   if chosen and addr(chosen)~=addr(o)then return nil end
   chosen=o
  end
 end
 return chosen
end
local function read(path)local f=io.open(path,"rb");if not f then return nil end;local v=f:read(32);f:close();return v end
local function save(path,v)
 local prev=read(path)
 local f=io.open(path,"wb");if not f then return false end
 local ok=f:write(v);local closed=f:close()
 if ok and closed and read(path)==v then return true end
 if prev then local old=io.open(path,"wb");if old then old:write(prev);old:close()end end
 return false
end
function M.new(key,plan,disk,folder,log,api)
 local self={};local path=folder.."bbpv-live-"..key..".txt"
 local choose=read(path);local initial=disk.status();local migration=false;local blocked
 if initial.available and initial.selected=="ON" then
  -- PalSchema may already have applied it during this process. Never baseline
  -- these rows until a subsequent process starts with the JSON disabled.
  if choose~="ON"and choose~="OFF"then choose="ON"end
  if save(path,choose)then local ok,msg=disk.set("OFF");if ok then migration=true else blocked=msg end
  else blocked="Preference write failed"end
 elseif not initial.available then blocked=initial.selected
 elseif choose~="ON"and choose~="OFF"then choose="OFF";if not save(path,choose)then blocked="Preference write failed"end end
 if choose~="ON"then choose="OFF"end
 local state=migration and "restart once"or blocked or (choose=="ON"and "waiting for world"or "original")
 local lease,tableId,world={},nil,nil
 local fault=false
 local function report(s)if state~=s then state=s;log("LIVE DATA "..key.." "..s)end end
 local function find()return api and api.tableFor(plan.tableName)or tableFor(plan.tableName)end
 local function currentWorld()return api and api.context()or context()end
 local function row(t,n)return call(t,"FindRow",n)end
 local function write(t,e,v)
  local r=row(t,e.row);if not r then return false end
  local ok=pcall(function()r[e.field]=v end)
  return ok and equal(get(row(t,e.row),e.field),v)
 end
 local function restore(t)
  if #lease==0 then tableId=nil;world=nil;return true end
  if not t or addr(t)~=tableId then report("restore unverified; restart");fault=true;return false end
  local pending,conflict={},false
  for i=#lease,1,-1 do
   local e=lease[i];local val=get(row(t,e.row),e.field)
   if equal(val,e.applied) then
    if not write(t,e,e.old)then pending[#pending+1]=e end
   elseif not equal(val,e.old)then conflict=true end
  end
  lease=pending
  if #lease>0 then report("restore unverified; restart");fault=true;return false end
  tableId=nil;world=nil
  if conflict then report("external change preserved");fault=true;return false end
  return true
 end
 function self.tick()
  if blocked or migration or fault then return end
  local w=currentWorld()
  if not w then
   if #lease>0 then restore(find())end
   if not fault then report(choose=="ON"and "waiting for world"or "original")end
   return
  end
  if #lease>0 and w~=world then if not restore(find())then return end end
  if choose=="OFF" then if restore(#lease>0 and find()or nil)then report("original")end;return end
  if #lease>0 then return end
  local t=find()
  if not addr(t)then report("waiting for exact table");return end
  local pending={}
  for n,fields in pairs(plan.rows)do
   local r=row(t,n)
   for field,target in pairs(fields)do
    local v=get(r,field)
    if not finite(v)or not finite(target)then report("missing native field; not applied");fault=true;return end
    pending[#pending+1]={row=n,field=field,old=v,applied=target}
   end
  end
  if #pending==0 or #pending>5000 then report("invalid plan");fault=true;return end
  tableId=addr(t);world=w
  for _,e in ipairs(pending)do
   lease[#lease+1]=e
   if not write(t,e,e.applied)then
    local restored=restore(t);fault=true
    if restored then report("write failed; restored")end
    return
   end
  end
  report("live rows verified")
 end
 function self.status()return {selected=choose,available=not blocked,display=choose.." | "..state,mode="Live numeric rows",canImport=false}end
 function self.set(wanted)
  if blocked then return false,blocked end
  if wanted~="ON" and wanted~="OFF"then return false,"Invalid selection"end
  if not save(path,wanted)then return false,"Preference save failed"end
  choose=wanted
  if not migration and not fault then self.tick()end
  return true,self.status().display
 end
 function self.toggle()return self.set(choose=="ON"and "OFF"or "ON")end
 function self.cleanup()if #lease>0 then restore(find())end;if not fault and not migration and not blocked then report(choose=="ON"and "waiting for world"or "original")end end
 return self
end
function M.retire(disk,log)
 local s=disk.status();local state="Disabled for building repair"
 if not s.available then state="Repair conflicting files"
 elseif s.selected=="ON"then local ok,msg=disk.set("OFF");state=ok and "OFF | restart once to repair"or msg;log("BUILDING SAFETY "..state)end
 return {status=function()return {selected="OFF",available=false,display=state}end,set=function()return false,state end,toggle=function()return false,state end}
end
return M
