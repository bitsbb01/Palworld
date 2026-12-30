-- Original elemental appearance controller. No external PAK; only per-mesh private MIDs.
-- Element assignment is species-wide and loaded at game startup, not a new individual species.
local M={}
local palette={
 Fire={1,.24,.07,"Fire"},Water={.06,.35,1,"Water"},Leaf={.12,.76,.22,"Grass"},
 Electricity={1,.78,.05,"Electric"},Ice={.42,.85,1,"Ice"},Earth={.55,.29,.12,"Ground"},
 Dragon={.58,.18,.90,"Dragon"},Dark={.20,.08,.35,"Dark"},Normal={1,.91,.73,"Neutral"}}
local names={["basecolor"]=true,["basecolour"]=true,["basecolormultiplier"]=true,["basecolortint"]=true,["bodycolor"]=true,["bodycolour"]=true,["bodytint"]=true,["albedotint"]=true,["diffusecolor"]=true,["diffusetint"]=true}
local function try(fn,...) if type(fn)~="function" then return nil end;local ok,r=pcall(fn,...);if ok then return r end;return nil end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function same(a,b)local x,y=addr(a),addr(b);return x~=nil and y~=nil and x==y end
local function name(o)return valid(o) and (call(o,"GetFullName") or "") or "" end
local function equal(a,b)
 for _,k in ipairs({"R","G","B","A"}) do local x,y=get(a,k),get(b,k);if type(x)~="number" or type(y)~="number" or math.abs(x-y)>.003 then return false end end
 return true
end
local function characterId(p)
 local c=get(p,"CharacterParameterComponent");local ip=call(c,"GetIndividualParameter")
 if not valid(ip) then return nil end
 local id=call(get(get(ip,"SaveParameter"),"CharacterID"),"ToString")
 return type(id)=="string" and id or nil,ip
end
local function nativeType(ip)
 for _,k in ipairs({"GetElementType1","GetElementType"}) do
  local v=call(ip,k)
  local n=type(v)=="string" and v or call(v,"ToString")
  if type(n)=="string" then n=n:match("([^:]+)$");if palette[n] then return n end end
 end
end
local function tintParam(m)
 local node=m
 for _=1,6 do
  if not valid(node) then break end
  local arr=get(node,"VectorParameterValues");local found
  if arr then call(arr,"ForEach",function(_,v)
   local e=call(v,"get") or v;local info=get(e,"ParameterInfo")
   local n=call(get(info,"Name"),"ToString")
   if type(n)=="string" and names[n:lower():gsub("[^a-z]","")] and get(info,"Index")==-1 then found=n;return true end
   return false
  end)end
  if found then return found end
  node=get(node,"Parent")
 end
end
local function body(m)
 local n=name(m):lower()
 if not n:find("/game/pal/model/character/monster/",1,true) then return false end
 for _,bad in ipairs({"eye","mouth","tooth","teeth","tongue","effect","weapon","accessory","emissive"}) do if n:find(bad,1,true) then return false end end
 return n:find("body",1,true) or n:find("skin",1,true) or n:find("fur",1,true) or n:find("wool",1,true)
end
local function pos(o)local p=call(o,"K2_GetActorLocation");local x,y,z=get(p,"X"),get(p,"Y"),get(p,"Z");if type(x)=="number" and type(y)=="number" and type(z)=="number" then return {x,y,z} end end
local function distance(a,b)if not a or not b then return math.huge end;return (a[1]-b[1])^2+(a[2]-b[2])^2+(a[3]-b[3])^2 end
local function player()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"IsLocalController")~=true then return nil end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return nil end
 local net=call(pc,"GetNetMode");local lib=try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
 if net~=0 and net~="Standalone" and net~="NM_Standalone" and (net~=nil or call(lib,"IsStandalone",p)~=true) then return nil end
 return p
end
function M.new(folder,gate,log)
 local assigned=dofile(folder.."bbpv_element_assignments.lua")
 local startup=gate.status().selected=="ON"
 local forms=dofile(folder.."bbpv_wild_forms_data.lua").elements
 local path=folder.."bbpv-pal-color-state.txt";local f=io.open(path,"rb");local enabled=not f or f:read(8)~="off";if f then f:close() end
 local self={};local leases,attempted,textures={}, {}, {};local reports={};local activeCount=0
 local fallbackPath=folder.."bbpv-pal-fallback-state.txt";local ff=io.open(fallbackPath,"rb");local fallback=not ff or ff:read(8)~="off";if ff then ff:close()end
 function self.fallbackStatus()return fallback and "ON / original patterns" or "OFF / native tint only" end
 function self.toggleFallback()
  local f=io.open(fallbackPath,"wb");if not f then return false,"Cannot save fallback" end
  local ok=f:write(fallback and "off" or "on");local c=f:close();if not ok or not c then return false,"Cannot save fallback" end
  fallback=not fallback;self.cleanup();return true,self.fallbackStatus()
 end
 local function restore(l)
  if not valid(l.mesh) or not same(call(l.mesh,"GetMaterial",l.slot),l.mid) then return true end
  if not valid(l.old) then return false end
  call(l.mesh,"SetMaterial",l.slot,l.old);return same(call(l.mesh,"GetMaterial",l.slot),l.old)
 end
 function self.cleanup()
  local pending={};for _,l in ipairs(leases) do if not restore(l) then pending[#pending+1]=l end end
  leases=pending;attempted={};textures={};reports={};activeCount=#leases
 end
 function self.status()return {selected=enabled and (startup and ("ON / "..activeCount.." slots") or ("ON / "..activeCount.." slots")) or "OFF",startup=startup} end
 function self.toggle()
  local next=not enabled;local f=io.open(path,"wb");if not f then return false,"Cannot save appearance setting" end
  local ok=f:write(next and "on" or "off");local close=f:close();if not ok or not close then return false,"Cannot save appearance setting" end
  enabled=next;self.cleanup();return true,enabled and "Automatic colors ON; matching supported materials" or "Original colors restored (runtime only)"
 end
 local function wool(p,t,kind)
  kind=kind or "SheepBall";local key=kind.."/"..t
  if valid(textures[key]) then return textures[key] end
  local root=folder:match("^(.*[/\\])Scripts[/\\]$") or folder.."../";local path=root.."Textures/"..kind.."/"..t..".png";local f=io.open(path,"rb");if not f then log("PAL COLOR asset missing "..kind.."/"..t);return nil end;local h=f:read(24);f:close()
  if not h or h:sub(1,8)~="\137PNG\13\10\26\10" then return nil end
  local lib=try(StaticFindObject,"/Script/Engine.Default__KismetRenderingLibrary")
  local tex=call(lib,"ImportFileAsTexture2D",p,path)
  local cls=try(StaticFindObject,"/Script/Engine.Texture2D")
  if valid(tex) and valid(cls) and call(tex,"IsA",cls)==true then textures[key]=tex;return tex end
  log("PAL COLOR texture import/readback rejected "..kind.."/"..t)
 end
 local function apply(p,id,t,previewMesh)
  local c=palette[t];if not c or (t=="Normal" and not forms[id]) then return 0 end
  local mesh=previewMesh or call(p,"GetMainMesh");if not valid(mesh) then mesh=get(p,"Mesh") end
  local n=call(mesh,"GetNumMaterials");if not valid(mesh) or type(n)~="number" or n<1 or n>24 then return nil end
  local lib=try(StaticFindObject,"/Script/Engine.Default__KismetMaterialLibrary")
  if not valid(lib) then return nil end
  local count=0
  for slot=0,n-1 do
   local old=call(mesh,"GetMaterial",slot);local origin=old
   local leased=false;for _,r in ipairs(leases) do if same(r.mesh,mesh) and r.slot==slot and same(old,r.mid) then leased=true;break end end
   if not leased then
   -- Resolve material chain only for eligibility; create a private MID from actual slot.
   local isBody=false;local mainBody=false;local exactOrigin=nil;local probe=origin
   local isArian=type(id)=="string" and id:match("^BBW_LunabiPal_")~=nil
   local exactArianBody=false
   for _=1,6 do
    if not valid(probe) then break end
    if body(probe) then isBody=true;exactOrigin=exactOrigin or probe end
    if isArian and name(probe)=="MaterialInstanceConstant /Game/Mods/LunabiPal/MI_LunabiPal_Koerper.MI_LunabiPal_Koerper" then
     isBody=true;exactArianBody=true;exactOrigin=exactOrigin or probe
    end
    if name(probe)=="MaterialInstanceConstant /Game/Pal/Material/Character/Common/MI_PalLit_CharacterBodyBase.MI_PalLit_CharacterBodyBase" then mainBody=true end
    probe=get(probe,"Parent")
   end
   origin=exactOrigin or old
   -- Body shader confirmed by parent chain; reject eyes, mouth, effects, and foreign textures.
   local nativeTexture=call(old,"K2_GetTextureParameterValue",FName("Base Texture"))
   if not valid(nativeTexture) then
    local q=old
    for _=1,6 do
     if not valid(q) then break end
     call(get(q,"TextureParameterValues"),"ForEach",function(_,v)
      local e=call(v,"get") or v;local key=call(get(get(e,"ParameterInfo"),"Name"),"ToString")
      if key=="Base Texture" and valid(get(e,"ParameterValue")) then nativeTexture=get(e,"ParameterValue");return true end
      return false
     end)
     if valid(nativeTexture) then break end;q=get(q,"Parent")
    end
   end
   local nativePath=name(nativeTexture):lower()
   local usableBase=mainBody and (nativePath:find("/game/pal/model/character/monster/",1,true)~=nil or
      (exactArianBody and nativePath=="texture2d /game/mods/lunabipal/t_lunabipal_koerper_b.t_lunabipal_koerper_b"))
   for _,bad in ipairs({"eye","mouth","tooth","teeth","tongue","effect","weapon","accessory","emissive"}) do if nativePath:find(bad,1,true) then usableBase=false end end
   if isBody or usableBase then
    local param=tintParam(old)
    local lamb=(id=="SheepBall" or id:match("^BBW_SheepBall_")) and name(origin)=="MaterialInstanceConstant /Game/Pal/Model/Character/Monster/SheepBall/MI_Sheepball_Body.MI_Sheepball_Body"
    if param or lamb or (fallback and usableBase) then
     -- A live dynamic slot is often not a legal parent for a new MID.
     -- Use its exact species material instance as the independent parent.
     local mid=call(lib,"CreateDynamicMaterialInstance",mesh,origin,FName("None"),0)
     if not valid(mid) then log("PAL COLOR MID creation rejected "..id.." slot="..slot) end
     local pass=false;local appearance
     if valid(mid) and not same(mid,old) then
      if lamb then
       local key=FName("Base Texture")
       local current=call(mid,"K2_GetTextureParameterValue",key)
       if name(current)=="Texture2D /Game/Pal/Model/Character/Monster/SheepBall/T_Sheepball_Body_B.T_Sheepball_Body_B" then
        local tex=wool(p,c[4]);if valid(tex) then call(mid,"SetTextureParameterValue",key,tex);pass=same(call(mid,"K2_GetTextureParameterValue",key),tex);appearance="SheepBall/"..c[4]..".png" end
       end
      elseif param then
       local k=FName(param);local shade=.84+(tonumber(addr(p)) or 3)%13/100
       local wanted={R=c[1]*shade,G=c[2]*shade,B=c[3]*shade,A=1}
       call(mid,"SetVectorParameterValue",k,wanted);pass=equal(call(mid,"K2_GetVectorParameterValue",k),wanted);appearance=string.format("tint %s RGB %.2f %.2f %.2f",param,wanted.R,wanted.G,wanted.B)
      elseif fallback and usableBase then
       local key=FName("Base Texture");local original=call(mid,"K2_GetTextureParameterValue",key)
       if same(original,nativeTexture) or (valid(original) and name(original)==name(nativeTexture)) then
        local tex=wool(p,c[4],"ElementBody")
        if valid(tex) then call(mid,"SetTextureParameterValue",key,tex);pass=same(call(mid,"K2_GetTextureParameterValue",key),tex);if not pass then log("PAL COLOR texture parameter readback failed "..id.." slot="..slot) end end
        if pass then appearance="ElementBody/"..c[4]..".png";log("PAL COLORS original patterned body applied "..id.." "..t) end
       else log("PAL COLOR native base readback mismatch "..id.." slot="..slot) end
      end
      if pass and same(call(mesh,"GetMaterial",slot),old) then
       call(mesh,"SetMaterial",slot,mid)
       if same(call(mesh,"GetMaterial",slot),mid) then
        leases[#leases+1]={mesh=mesh,slot=slot,old=old,mid=mid,actor=addr(p),preview=previewMesh and id or nil,id=id,element=t,appearance=appearance}
        count=count+1
        local key=id.."/"..t.."/slot"..slot.."/"..tostring(appearance)
        if not reports[key] then reports[key]=true;log("PAL COLOR APPEARANCE "..id.." element="..t.." slot="..slot.." source="..tostring(appearance).." parent="..name(origin)) end
       end
      end
     end
    end
   end
   end
  end
  return count
 end
 -- Read-only, nearest-variant report for identifying unexpected shades.
 -- Group by identity and current element, include a representative applied
 -- texture/tint. No changes to Pals, inventory, spawns, or save data.
 function self.scanNearby()
  local p=player();local loc=pos(p)
  if not loc then log("PAL COLOR SCAN no standalone player");return 0 end
  local list=try(FindAllOf,"PalMonsterCharacter") or {}
  if type(list)~="table" then return 0 end
  local nearest={}
  for _,a in ipairs(list) do
   local d=distance(loc,pos(a))
   if d<12000^2 then
    local id,ip=characterId(a)
    local planned=id and (forms[id] or (startup and assigned[id]))
    if planned then nearest[#nearest+1]={a=a,id=id,planned=planned,live=nativeType(ip),distance=d} end
   end
  end
  table.sort(nearest,function(a,b)return a.distance<b.distance end)
  local groups,order={},{}
  for _,v in ipairs(nearest) do
   local element=v.live or v.planned
   local key=v.id.."/"..element
   local row=groups[key]
   if row then row.count=row.count+1
   elseif #order<32 then
    row={id=v.id,planned=v.planned,live=v.live,element=element,count=1,nearest=math.sqrt(v.distance)/100}
    groups[key]=row;order[#order+1]=row
   end
   if row and not row.sample then
    local mesh=call(v.a,"GetMainMesh");if not valid(mesh) then mesh=get(v.a,"Mesh") end
    for _,l in ipairs(leases) do
     if not l.preview and same(l.mesh,mesh) and same(call(mesh,"GetMaterial",l.slot),l.mid) then
      row.sample=l.appearance or "(leased)";break
     end
    end
   end
  end
  log("PAL COLOR SCAN nearby variants="..#nearest.." distinct reported="..#order.." radius=120m")
  for _,r in ipairs(order) do
   log(string.format("PAL COLOR SCAN id=%s planned=%s live=%s count=%d nearest=%.1fm appearance=%s",
    r.id,r.planned,r.live or "unavailable",r.count,r.nearest,r.sample or "no verified override"))
  end
  return #order
 end
 local captureClass="BP_PalMonsterCaptureSet_C"
 local capturePath="/Game/Pal/Blueprint/UI/SceneCaptureWidget/BP_PalMonsterCaptureSet.BP_PalMonsterCaptureSet_C"
 local previewReports,previewIds={},{}
 local function updatePreview(o)
  if not enabled or not valid(o) or not name(o):find(captureClass.." ",1,true) or not player() then return end
  local id=call(get(o,"NowDisplayingPalID"),"ToString")
  local mesh=get(o,"SkeletalMesh")
  if type(id)~="string" or id=="" or id=="None" or not valid(mesh) then return end
  local key=addr(o);if not key then return end
  -- A reused capture component needs its previous private MID released on selection change.
  local kept={}
  for _,l in ipairs(leases) do
   if l.preview and same(l.mesh,mesh) and l.preview~=id then
    if not restore(l) then kept[#kept+1]=l end
   elseif not l.preview or (valid(l.mesh) and same(call(l.mesh,"GetMaterial",l.slot),l.mid)) then kept[#kept+1]=l end
  end
  leases=kept
  local t=forms[id] or (startup and assigned[id])
  if not t then previewIds[key]={id=id};return end
  local current=previewIds[key]
  if not current or current.id~=id then
   previewIds[key]={id=id,wait=true};return -- allow native mesh setup to settle
  end
  local hasLease=false
  for _,l in ipairs(leases) do if l.preview==id and same(l.mesh,mesh) then hasLease=true;break end end
  if hasLease or #leases>=512 then return end
  if current.next and os.time()<current.next then return end
  local ok,n=pcall(apply,o,id,t,mesh)
  current.next=os.time()+(ok and n and n>0 and 1 or 3)
  local result=id.."/"..t.."/"..tostring(n)
  if not previewReports[result] then
   previewReports[result]=true
   log("PAL PREVIEW "..id.." "..t.." verified slots="..tostring(ok and n or 0)..(ok and "" or " error="..tostring(n)))
  end
 end
 local previewHook=false
 function self.previewTick()
  if not enabled then previewIds={};return end
  if not previewHook and valid(try(StaticFindObject,capturePath..":SetupDelayHandle")) and type(RegisterHook)=="function" and type(ExecuteInGameThreadWithDelay)=="function" then
   previewHook=pcall(RegisterHook,capturePath..":SetupDelayHandle",function(ctx)
    local o=call(ctx,"get") or ctx
    if valid(o) then
     -- Never import textures inline in the async mesh-load callback.
     local k=addr(o);if k then previewIds[k]=nil end
     for _,ms in ipairs({100,250}) do
      pcall(ExecuteInGameThreadWithDelay,ms,function()pcall(updatePreview,o)end)
     end
    end
   end)
   if previewHook then log("PAL PREVIEW hook ready") end
  end
  local seen={}
  for _,o in ipairs(try(FindAllOf,captureClass) or {}) do
   local k=addr(o)
   if k and name(o):find(captureClass.." ",1,true) then
    seen[k]=true;local ok,e=pcall(updatePreview,o)
    if not ok and not previewReports[tostring(e)] then previewReports[tostring(e)]=true;log("PAL PREVIEW error "..tostring(e)) end
   end
  end
  for k in pairs(previewIds) do if not seen[k] then previewIds[k]=nil end end
 end
 function self.tick()
  if not enabled then return end
  local p=player();local loc=pos(p);if not loc then return end
  local kept={};for _,l in ipairs(leases) do if valid(l.mesh) and same(call(l.mesh,"GetMaterial",l.slot),l.mid) then kept[#kept+1]=l elseif l.actor then attempted[l.actor]=nil end end;leases=kept
  local list=try(FindAllOf,"PalMonsterCharacter");if type(list)~="table" then return end
  local processed,seen=0,{}
  for _,a in ipairs(list) do
   local k=addr(a);if k then seen[k]=true end
   if k and (not attempted[k] or type(attempted[k])=="number" and os.time()>=attempted[k]) and processed<24 and #leases<512 and distance(loc,pos(a))<12000^2 then
    local id,ip=characterId(a);local t=id and (forms[id] or (startup and assigned[id]))
    if t then
     -- Read-only evidence that native Lucky and elemental identity can coexist.
     if forms[id] and (call(ip,"IsRarePal")==true or get(get(ip,"SaveParameter"),"IsRarePal")==true) and not reports[id..":lucky"] then
      reports[id..":lucky"]=true;log("PAL COLORS native Lucky elemental observed "..id)
     end
     local actual=nativeType(ip);if actual and actual~=t then
      if not reports[id..":mismatch"] then reports[id..":mismatch"]=true;log("PAL COLORS "..id.." live type differs from planned "..t.."; using live "..actual) end
      t=actual
     end
     local ok,n=pcall(apply,a,id,t);if ok and n~=nil then
      attempted[k]=n>0 and true or os.time()+30;processed=processed+1
      local result=id.."/"..t.."/"..n
      if not reports[result] then
       reports[result]=true;log("PAL COLORS "..id.." "..t.." verified slots="..n..(n==0 and " (no confirmed compatible body tint)" or ""))
       if n==0 and t~="Normal" then
        local mesh=call(a,"GetMainMesh");if not valid(mesh) then mesh=get(a,"Mesh") end
        local slots=call(mesh,"GetNumMaterials")
        if type(slots)=="number" and slots>=1 and slots<=24 then
         for i=0,slots-1 do
          local material=call(mesh,"GetMaterial",i)
          for depth=1,5 do
           if not valid(material) then break end
           log("PAL COLOR EVIDENCE "..id.." slot="..i.." "..name(material))
           for _,kind in ipairs({"VectorParameterValues","TextureParameterValues"}) do
            local arr=get(material,kind);local count=0
            if arr then call(arr,"ForEach",function(_,v)
             count=count+1;if count>16 then return true end
             local e=call(v,"get") or v;local key=call(get(get(e,"ParameterInfo"),"Name"),"ToString")
             if type(key)=="string" then
              local value=get(e,"ParameterValue")
              log("PAL COLOR EVIDENCE "..kind.." "..key..(kind=="TextureParameterValues" and (" = "..name(value)) or ""))
             end
             return false
            end) end
           end
           material=get(material,"Parent")
          end
         end
        end
       end
      end
     elseif not ok then attempted[k]=true;log("PAL COLORS refused "..id..": "..tostring(n)) end
    end
   end
  end
  for k in pairs(attempted) do if not seen[k] then attempted[k]=nil end end
  activeCount=#leases
 end
 log("PAL COLORS startup: "..(startup and "shuffle ON" or "shuffle OFF; restart required after enabling"))
 return self
end
return M
