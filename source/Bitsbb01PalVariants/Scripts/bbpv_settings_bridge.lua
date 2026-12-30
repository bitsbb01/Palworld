-- Self-contained Workshop settings. Nothing reads or edits other gameplay mods.
local M={}
function M.new(gates,caution)
 local self={}
 function self.status()
  return {drops=gates.loot.status(),merchant=gates.merchant.status(),fast=gates.fast.status(),
   caution=caution.status(),world=gates.world.status(),tools=gates.tools.status(),ranch=gates.ranch.status(),elements=gates.elements.status(),fruits=gates.fruits.status(),crusher=gates.crusher.status(),builder=gates.builder.status(),structures=gates.structures.status()}
 end
 function self.allStatus()
  local all=true
  for _,k in ipairs({"loot","merchant","world","ranch","tools","fast","elements"}) do local s=gates[k].status();if not s.available then return "Repair files",false end;if s.selected~="ON" then all=false end end
  return all and "ON" or "Not all ON",true
 end
 function self.action(key)
  if key=="all_data_toggle" then
   local status,ok=self.allStatus();if not ok then return false,status end
   local target=status=="ON" and "OFF" or "ON"
   local changed={}
   for _,name in ipairs({"loot","merchant","world","ranch","tools","fast","elements"}) do
    local g=gates[name];local before=g.status().selected
    local success,msg=g.set(target)
    if not success then
     local restored=true
     for i=#changed,1,-1 do if not changed[i][1].set(changed[i][2]) then restored=false end end
     return false,(restored and "Reverted selection: " or "Repair data files: ")..msg
    end
    if before~=target then changed[#changed+1]={g,before} end
   end
   return true,"All 7 selected "..target.."; startup-only options still need restart"
  end
  if key=="caution_toggle" then return caution.toggle() end
  local name=key:match("^(.*)_toggle$")
  if name and gates[name] then return gates[name].toggle() end
  return false,"Not implemented; no files changed"
 end
 return self
end
return M
