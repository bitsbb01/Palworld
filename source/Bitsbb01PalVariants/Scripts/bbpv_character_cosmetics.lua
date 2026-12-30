-- Local, read-only evidence for original no-PAK character cosmetics.
local M={}
local function try(f,...) if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
function M.new(log)
 local self={}
 function self.scan()
  local helper=try(require,"UEHelpers");local pc=helper and try(helper.GetPlayerController)
  if not valid(pc) or call(pc,"IsLocalController")~=true then return false,"Local player unavailable" end
  local pawn=call(pc,"K2_GetPawn") or call(pc,"GetPawn");local pa=addr(pawn)
  if not pa then return false,"Enter your world first" end
  local all=try(FindAllOf,"SkeletalMeshComponent");local count=0
  for _,c in ipairs(type(all)=="table" and all or {}) do
   if valid(c) and addr(call(c,"GetOwner"))==pa and count<40 then
    count=count+1
    local mesh=call(c,"GetSkeletalMeshAsset")
    log("CHARACTER component="..tostring(call(c,"GetFullName")).." mesh="..tostring(call(mesh,"GetFullName")))
    local n=call(c,"GetNumMaterials")
    if type(n)=="number" and n>=0 and n<=64 then
     for i=0,n-1 do
      local mat=call(c,"GetMaterial",i)
      log("CHARACTER slot="..i.." material="..tostring(call(mat,"GetFullName")))
     end
    end
   end
  end
  return true,"Logged "..count.." local mesh components; no appearance changed"
 end
 return self
end
return M
