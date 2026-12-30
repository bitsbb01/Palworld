-- Independent, standalone live world-setting lease. Not a title-menu preset.
-- No save-file edits, no global time dilation, no per-Pal stat stacking.
local M={}
local function try(f,...)local ok,r=pcall(f,...);if ok then return r end;return nil end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
local function addr(o)return valid(o)and call(o,"GetAddress")or nil end
local function near(a,b)return type(a)=="number"and type(b)=="number"and a==a and math.abs(a-b)<.00001 end
local function reasonable(v)return type(v)=="number"and v==v and v>=.001 and v<=1000 end
local function list(cls)local a=try(FindAllOf,cls);return type(a)=="table"and a or {}end
local function context()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc)or call(pc,"HasAuthority")~=true or (call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true)then return end
 local p=call(pc,"K2_GetPawn");if not valid(p)then return end
 local n=call(pc,"GetNetMode")
 if n~=0 and n~="Standalone"and n~="NM_Standalone"and(n~=nil or call(try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",p)~=true)then return end
 local w=call(p,"GetWorld");if not addr(w)then return end
 local gi=call(try(StaticFindObject,"/Script/Engine.Default__GameplayStatics"),"GetGameInstance",p)
 if not valid(gi)then gi=call(w,"GetGameInstance")end
 return {world=w,gi=gi,pawn=p}
end
local function exact(o,cls)
 local full=call(o,"GetFullName")
 return addr(o)and type(full)=="string"and full:sub(1,#cls+1)==cls.." "and not full:find("Default__",1,true)
end
function M.new(folder,log,kind)
 local isWeight=kind=="weight"
 local option=isWeight and "ItemWeightRate"or "WorkSpeedRate"
 local path=folder..(isWeight and "bbpv-phase2-weight.txt"or "bbpv-phase2-work.txt")
 local prefix=isWeight and "ITEM WEIGHT "or "PAL WORK "
 local values=isWeight and {[1]=.1,[.1]=.01,[.01]=.001,[.001]=1}or {[1]=2,[2]=5,[5]=10,[10]=1}
 local f=io.open(path,"r");local str=f and f:read(16);if f then f:close()end
 local selected=not isWeight and str=="on"and 2 or tonumber(str)or 1
 if not values[selected]then selected=1 end
 local function label(v)return v==1 and "Original"or (isWeight and string.format("%s",v)or v.."x")end
 local function read(o,field)return get(get(o,field),option)end
 local function write(o,field,value)
  local ok=pcall(function()o[field][option]=value end)
  return ok and near(read(o,field),value)
 end
 local function plausible(v)return reasonable(v)or (isWeight and v==0)end
 local self={};local lease={};local world,paused;local state=selected==1 and "Original"or label(selected).." | waiting for world"
 local function report(s)if state~=s then state=s;log(prefix..s)end end
 local function restore()
  local pending={};local conflict=false
  for _,l in ipairs(lease)do
   if valid(l.o)then
    local v=read(l.o,l.field)
    if near(v,l.applied)then if not write(l.o,l.field,l.old)then pending[#pending+1]=l end
    elseif not near(v,l.old)then conflict=true end
   end
  end
  lease=pending;world=nil
  if conflict then log(prefix.."external change preserved")end
  if #lease>0 then paused=true;report("Restore pending; paused");return false end
  return true
 end
 local function discover(c)
  local worlds,legacy,seen,evidence={},{},{},{}
  local worldId,giId=addr(c.world),addr(c.gi)
  local function offer(o,via,currentContext)
   local a=addr(o)
   if not a or seen[a] then return end
   local outer=call(o,"GetOuter")
   local full=call(o,"GetFullName")
   local outerId=addr(outer)
   if #evidence<6 then evidence[#evidence+1]=via.." "..tostring(full).." outer="..tostring(call(outer,"GetFullName")) end
   -- UE4SS(10).log proves this exact Blueprint class is outered to
   -- the active World, not the GameInstance. Accept only that identity
   -- or the corresponding exact native class, and only the active owner.
   local bp=exact(o,"BP_PalOptionSubsystem_C")
   local native=exact(o,"PalOptionSubsystem")
   if (bp or native) and worldId and outerId==worldId then
    seen[a]=true;worlds[#worlds+1]=o
   elseif native and (currentContext or (giId and outerId==giId))then
    seen[a]=true;legacy[#legacy+1]=o
   end
  end
  -- The BASE class enumeration returned the actual BP instance in the
  -- supplied game log; direct BP enumeration is a deduplicated fallback.
  local raw=list("PalOptionSubsystem")
  for _,o in ipairs(raw)do offer(o,"FindAllOf",false)end
  local blueprints=list("BP_PalOptionSubsystem_C")
  for _,o in ipairs(blueprints)do offer(o,"Blueprint enumeration",false)end
  for _,o in ipairs(list("/Script/Pal.PalOptionSubsystem"))do offer(o,"full path",false)end
  -- Preserve the old, context-bound fallback for older builds only;
  -- never invoke the GameInstance getter when a world instance exists.
  local cls,lib,direct
  if #worlds==0 and #legacy==0 then
   cls=try(StaticFindObject,"/Script/Pal.PalOptionSubsystem")
   lib=try(StaticFindObject,"/Script/Engine.Default__SubsystemBlueprintLibrary")
   if valid(cls)and valid(lib)then
    direct=call(lib,"GetGameInstanceSubsystem",c.pawn,cls)
    offer(direct,"context getter",true)
   end
  end
  local found=#worlds>0 and worlds or legacy
  if #found~=1 then
   return nil,"world subsystems="..#worlds.." legacy="..#legacy.." raw="..#raw.." blueprint="..#blueprints.." getter="..tostring(valid(direct)).." world="..tostring(call(c.world,"GetFullName")).." ["..table.concat(evidence,"; ").."]"
  end
  local o=found[1];local live,cache=read(o,"OptionWorldSettings"),read(o,"OptionWorldSettingsCache")
  if not plausible(live)or not plausible(cache)or not near(live,cache)then return nil,"target="..tostring(call(o,"GetFullName")).." option="..option.." live="..tostring(live).." cache="..tostring(cache) end
  local fields={{o=o,field="OptionWorldSettings",old=live},{o=o,field="OptionWorldSettingsCache",old=cache}}
  local target=tostring(call(o,"GetFullName")).." outer="..tostring(call(call(o,"GetOuter"),"GetFullName"))
  if self.lastTarget~=target then self.lastTarget=target;log(prefix.."verified target "..target.." option="..option.." live="..tostring(live).." cache="..tostring(cache))end
  -- Mirror only a uniquely identified replicator in this exact game world.
  local reps,rs={},{}
  for _,r in ipairs(list("PalOptionReplicator"))do
   local a=addr(r)
   if a and not rs[a] and exact(r,"PalOptionReplicator")and addr(call(r,"GetWorld"))==addr(c.world)then
    rs[a]=true;reps[#reps+1]=r
   end
  end
  if #reps==1 then
   local v=read(reps[1],"OptionWorldSettings")
   if plausible(v)and near(v,live)then fields[#fields+1]={o=reps[1],field="OptionWorldSettings",old=v}
   else log(prefix.."replicator not mirrored: value "..tostring(v))end
  end
  return fields
 end
 function self.status()return state end
 function self.value()return selected end
 function self.tick()
  if paused then if #lease>0 then restore()end;return end
  if selected==1 then if #lease>0 then restore()end;return end
  local c=context()
  if not c then if #lease>0 and not restore()then return end;report(label(selected).." | waiting for world");return end
  if world and world~=addr(c.world)then if not restore()then return end end
  if #lease>0 then
   for _,l in ipairs(lease)do
    if not valid(l.o)or not near(read(l.o,l.field),l.applied)then
     paused=true;restore();report(label(selected).." | native changed; paused");return
    end
   end
   report(label(selected).." | live + cache verified");return
  end
  local fields,why=discover(c)
  if not fields then report(label(selected).." | saved; not applied");if self.lastWhy~=why then self.lastWhy=why;log(prefix.."discovery "..tostring(why))end;return end
  world=addr(c.world)
  for _,l in ipairs(fields)do
   l.applied=selected;lease[#lease+1]=l
   if not write(l.o,l.field,selected)then paused=true;restore();report(label(selected).." | write rejected");return end
   log(prefix..l.field.." "..l.old.." -> "..selected.." readback")
  end
  report(label(selected).." | live + cache verified")
 end
 function self.next()
  if not restore()then return false,state end
  local v=values[selected]
  local f=io.open(path,"w");if not f then paused=false;return false,"Cannot save "..option end
  local w=f:write(tostring(v));local closed=f:close();if not w or not closed then paused=false;return false,"Cannot save "..option end
  local check=io.open(path,"r");local persisted=check and tonumber(check:read(16));if check then check:close()end
  if persisted~=v then paused=false;return false,"Could not verify saved "..option end
  selected=v;paused=false;self.lastWhy=nil
  report(v==1 and "Original"or label(v).." | verifying")
  self.tick();return true,state
 end
 function self.cleanup()restore();if #lease==0 then paused=false;report(selected==1 and "Original"or label(selected).." | waiting for world")end end
 function self.scan()
  local c=context();if not c then log(prefix.."no standalone context");return end
  local fields,why=discover(c);log(prefix.."SCAN "..(fields and ("verified fields="..#fields)or tostring(why)))
  for _,cls in ipairs({"PalOptionSubsystem","BP_PalOptionSubsystem_C","PalOptionReplicator"})do
   for i,o in ipairs(list(cls))do if i<=12 and valid(o)then log(prefix.."SCAN "..tostring(call(o,"GetFullName")).." live="..tostring(read(o,"OptionWorldSettings")).." cache="..tostring(read(o,"OptionWorldSettingsCache")))end end
  end
 end
 return self
end
return M
