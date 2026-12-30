-- Read-only evidence for technology discovery. Do not edit FastArray save records.
local M={}
function M.summarize(counts,forms,gear)
 local out={}
 for base,variants in pairs(forms.byBase) do
  if gear[base] and (counts[base] or 0)==0 then
   local acquired={}
   for _,id in ipairs(variants) do
    if (counts[id] or 0)>0 then acquired[#acquired+1]=id end
   end
   if #acquired>0 then out[#out+1]={base=base,variants=acquired,items=gear[base]} end
  end
 end
 table.sort(out,function(a,b)return a.base<b.base end)
 return out
end
local function try(f,...)if type(f)~="function" then return end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
function M.scan(folder,log)
 local helper=try(require,"UEHelpers");local pc=helper and try(helper.GetPlayerController)
 if not valid(pc) or call(pc,"IsLocalPlayerController")~=true then log("VARIANT GEAR local controller unavailable");return false end
 local pawn=call(pc,"K2_GetPawn");local lib=try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
 if not valid(pawn) or call(pawn,"HasAuthority")~=true or (call(pc,"GetNetMode")~=0 and call(lib,"IsStandalone",pawn)~=true) then log("VARIANT GEAR standalone context not verified");return false end
 local ps=call(pc,"GetPalPlayerState")
 if not valid(ps) then ps=get(pc,"PlayerState") end
 local record=call(ps,"GetRecordData")
 if not valid(record) then log("VARIANT GEAR record unavailable");return false end
 local items=get(get(record,"PalCaptureCount"),"Items");if not items then log("VARIANT GEAR capture array unavailable");return false end
 local counts={}
 local ok=pcall(function()
  assert(#items<=10000,"capture array too large")
  for i=1,#items do
   local e=items[i]
   local id=call(get(e,"Key"),"ToString")
   local value=get(e,"Value")
   if type(id)=="string" and type(value)=="number" and value>=0 then counts[id]=value end
  end
 end)
 if not ok then log("VARIANT GEAR capture array read rejected");return false end
 local forms=dofile(folder.."bbpv_wild_forms_data.lua")
 local gear=dofile(folder.."bbpv_variant_gear_data.lua")
 local matches=M.summarize(counts,forms,gear)
 for _,r in ipairs(matches) do
  log("VARIANT GEAR missing base capture "..r.base.." variants="..table.concat(r.variants,",").." native items="..table.concat(r.items,","))
 end
 log("VARIANT GEAR read-only: "..#matches.." variant-only species with native partner gear; no unlock/save writes")
 return true,#matches
end
return M
