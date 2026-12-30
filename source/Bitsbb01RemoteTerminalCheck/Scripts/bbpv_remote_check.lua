-- Read-only diagnostic for the native buildable Palbox Control Device.
-- Never edits camp IDs, creates actors, opens UI, or changes any rows.
local M={}
local rowID="BaseCampWorkerExtraStation"
function M.check(A,pc)
 local out={state="waiting for standalone player"}
 if not A.valid(pc)or A.call(pc,"HasAuthority")~=true or
  (A.call(pc,"IsLocalController")~=true and A.call(pc,"IsLocalPlayerController")~=true)then return out end
 local pawn=A.call(pc,"K2_GetPawn");if not A.valid(pawn)then return out end
 local net=A.call(pc,"GetNetMode")
 if net~=0 and net~="Standalone"and net~="NM_Standalone"then
  if A.call(A.find("/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pawn)~=true then return out end
 end
 out.context=true
 local matches={}
 for _,t in ipairs(A.tables() or {})do
  local n=A.call(t,"GetFullName")
  if A.valid(t) and type(n)=="string" and n:match("^DataTable /Game/") then
   local key=n:match("%.([^%.]+)$")
   if key=="DT_BuildObjectDataTable"or key=="DT_BuildObjectDataTable_Common"then
    local r=A.call(t,"FindRow",rowID)
    local hub=A.get(r,"bIsInstallOnlyHubAround")
    local base=A.get(r,"bIsInstallOnlyOnBase")
    if type(hub)=="boolean"and type(base)=="boolean" then
     local addr=A.call(t,"GetAddress")
     local id=addr or t
     matches[id]={hub=hub,base=base,name=key}
    end
   end
  end
 end
 local count=0;local hit
 for _,r in pairs(matches)do count=count+1;hit=r end
 if count~=1 then out.state=count==0 and "native flags unavailable"or "ambiguous native tables";return out end
 out.hub=hit.hub;out.base=hit.base;out.table=hit.name
 out.state=(not hit.hub and not hit.base) and "placement flags verified OFF; interaction still requires gameplay test"or "placement restriction remains ON"
 return out
end
function M.summary(r)
 return rowID..": "..r.state.."; table="..tostring(r.table or "unverified").."; HubAround="..tostring(r.hub).."; OnlyOnBase="..tostring(r.base)
end
return M
