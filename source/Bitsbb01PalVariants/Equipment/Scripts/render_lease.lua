-- Only render properties of a known original component are leased.
-- Never set visibility/hidden state on the original: the game owns those.
local M={}
local fields={{"bRenderInMainPass","SetRenderInMainPass"},{"bRenderInDepthPass","SetRenderInDepthPass"},{"bRenderCustomDepth","SetRenderCustomDepth"},{"CastShadow","SetCastShadow"}}
function M.new(api,parent,owner,log)
 local self={saved=nil}
 local function validParent()
  local v,ok=api.call(parent,"IsValid")
  return v,ok
 end
 local function read(k)
  local v=api.get(parent,k)
  if type(v)=="boolean" then return v end
 end
 local function set(k,fn,v)
  local _,ok=api.call(parent,fn,v)
  return ok and read(k)==v
 end
 function self.restore()
  if not self.saved then return true end
  local v,ok=validParent()
  if ok and v==false then self.saved=nil;return true end
  if v~=true or not ok then return false end
  local complete=true
  for i=#fields,1,-1 do
   local k,fn=table.unpack(fields[i]);local old=self.saved[k]
   if old~=nil then
    if read(k)==old or set(k,fn,old) then self.saved[k]=nil else complete=false end
   end
  end
  if complete then self.saved=nil;log("ORIGINAL RENDER RESTORED");return true end
  log("ORIGINAL RENDER RESTORE PENDING");return false
 end
 function self.hide()
  if self.saved then
   for _,f in ipairs(fields) do if read(f[1])~=false then return false end end
   return true
  end
  if not api.valid(parent) or not api.same(api.call(parent,"GetOwner"),owner) then return false end
  local old={}
  for _,f in ipairs(fields) do local v=read(f[1]);if v==nil then return false end;old[f[1]]=v end
  if old.bRenderInMainPass~=true then return false end
  self.saved={}
  for _,f in ipairs(fields) do
   local k,fn=table.unpack(f)
   -- Only change true flags; record before native invocation in case it partly succeeds.
   if old[k] then
    self.saved[k]=true
    if not set(k,fn,false) then self.restore();return false end
   end
  end
  for _,f in ipairs(fields) do if read(f[1])~=false then self.restore();return false end end
  log("ORIGINAL RENDER SUPPRESSED (readback verified)");return true
 end
 return self
end
return M
