-- Original Workshop terminal controller. Standalone cosmetic component only.
local M={}
M.theme="Designer" -- Fixed original terminal finish; equipment collections remain independent.
local function try(f,...) local ok,r=pcall(f,...);if ok then return r,true end;return nil,false,tostring(r) end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function same(a,b)local x,y=addr(a),addr(b);return x~=nil and y~=nil and x==y end
local function name(o)local v=valid(o) and call(o,"GetFullName");return type(v)=="string" and v or "invalid" end
local function find(path)return try(StaticFindObject,path) end
local api={get=get,call=call,valid=valid,same=same,name=name,find=find,none=function()return FName("None")end,
 class=function()local c=find("/Script/ProceduralMeshComponent.ProceduralMeshComponent");if valid(c) then return c end end}
local function localPawn()
 local ok,h=pcall(require,"UEHelpers");if not ok then return end
 local pc=try(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true then return end
 if call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true then return end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return end
 local n=call(pc,"GetNetMode")
 local lib=find("/Script/Engine.Default__KismetSystemLibrary")
 if n~=nil and n~=0 and n~="Standalone" and n~="NM_Standalone" then return end
 if n~=0 and n~="Standalone" and n~="NM_Standalone" and call(lib,"IsStandalone",p)~=true then
  local util=find("/Script/Pal.Default__PalUtility");local r=call(util,"GetNetMode",p)
  if r~="Standalone" and r~="NM_Standalone" and call(r,"ToString")~="Standalone" then return end
 end
 return p
end
local function xyz(o)
 local x,y,z=get(o,"X"),get(o,"Y"),get(o,"Z")
 if type(x)=="number" and type(y)=="number" and type(z)=="number" and x==x and y==y and z==z then return x,y,z end
end
local function distance(a,b)
 local x,y,z=xyz(a);local i,j,k=xyz(b);if not x or not i then return math.huge end
 return math.sqrt((x-i)^2+(y-j)^2+(z-k)^2)
end
-- Exact stock actor + owned visible stock Palbox mesh. Getter may be unavailable in UE4SS.
local function meshOf(c,A)
 local m=A.call(c,"GetStaticMesh")
 if not A.valid(m) then m=A.get(c,"StaticMesh") end
 return m
end
local function actorOK(o,A)
 if not A.valid(o) or not A.name(o):match("^BP_BuildObject_PalBoxV2_C ") or A.name(o):find("Default__",1,true) then return false end
 local a=A.call(o,"HasAuthority")
 return a==true or (a==nil and A.call(o,"GetLocalRole")==3)
end
local function visible(c,A)
 local v=A.call(c,"IsVisible");if v==nil then v=A.get(c,"bVisible") end
 return v==true
end
local function nativeMesh(m,A)
 -- The stock SM_PalBox (reference Arcade replacement) and stock native path.
 local n=A.name(m)
 return type(n)=="string" and n:match("^StaticMesh /Game/Pal/.*/SM_PalBox%.SM_PalBox$")~=nil
end
local function candidate(o,c,A)
 if not A.valid(c) or not A.same(A.call(c,"GetOwner"),o) or not visible(c,A) then return end
 local m=meshOf(c,A)
 if not A.valid(m) or not nativeMesh(m,A) then return end
 return {owner=o,component=c,mesh=m}
end
function M.loaded(candidates,A)
 local rows={}
 for _,o in ipairs(candidates or {}) do
  if actorOK(o,A) then
   local r=candidate(o,A.get(o,"PCStaticMesh"),A)
   if not r and A.component then r=candidate(o,A.component(o),A) end
   if r then rows[#rows+1]=r end
  end
 end
 return rows
end
function M.select(candidates,position,A)
 local first,second
 for _,r in ipairs(M.loaded(candidates,A))do
  r.d=distance(position,A.call(r.owner,"K2_GetActorLocation"))
  if r.d<=400 then
   if not first or r.d<first.d then second=first;first=r elseif not second or r.d<second.d then second=r end
  end
 end
 if first and second and second.d-first.d<50 then return nil,"Two nearby Palboxes; move closer to one" end
 if not first then return nil,"No verified Palbox within 4 m" end
 return first
end
function M.new(folder,log)
 local backend=dofile(folder.."bbpv_terminal_geometry_backend.lua")
 local B=backend.new(api,log) -- nearby preview only
 local replacements={};local failedUntil={};local cachedSections
 local D=dofile(folder.."bbpv_terminal_geometry_data.lua")
 -- Ignore older terminal theme preferences; never rewrite equipment settings.
 local theme=M.theme
 local preferencePath=folder.."bbpv-terminal-appearance.txt"
 local function preference()
  local f=io.open(preferencePath,"r");if not f then return "Replacement test" end
  local v=f:read(32);f:close()
  return v=="Original" and "Original" or "Replacement test"
 end
 local wanted=preference() -- new terminal is default; an explicit original choice persists.
 if wanted~="Original" and wanted~="Preview" and wanted~="Replacement test" then wanted="Original" end
 local self={};local status=wanted=="Original" and "Original Palbox" or "Waiting for loaded Palboxes";local mode="Original";local pending=nil
 local retryAt=0
 local function releaseAll() for _,b in pairs(replacements) do b.restore() end end
 local function count() local n=0;for _,b in pairs(replacements) do if b.poll()=="live" then n=n+1 end end;return n end
 local function remember(w)
  if w~="Preview" then
   local f=io.open(preferencePath,"w");if not f then return false end
   local wrote=f:write(w);local closed=f:close();if not wrote or not closed then return false end
  end
  wanted=w;return true
 end
 local function trace(r)
  local function fmt(v)local x,y,z=xyz(v);return x and string.format("%.2f,%.2f,%.2f",x,y,z) or "unknown" end
  log("TERMINAL target "..name(r.owner).." component="..name(r.component).." mesh="..name(r.mesh))
  log("TERMINAL location="..fmt(call(r.owner,"K2_GetActorLocation")).." component position="..fmt(call(r.component,"K2_GetComponentLocation")).." scale="..fmt(call(r.component,"GetComponentScale")).." collision="..tostring(call(r.component,"GetCollisionEnabled")))
  local count=call(r.component,"GetNumMaterials")
  if type(count)=="number" and count>=0 and count<=32 then for i=0,count-1 do log("TERMINAL material "..i.." "..name(call(r.component,"GetMaterial",i))) end end
 end
 local candidateLogged={}
  api.component=function(o)
  local exact={};local visited={}
  local function visit(entry)
   local c=call(entry,"get") or entry
   local k=addr(c);if not k or visited[k] or not same(call(c,"GetOwner"),o) then return end;visited[k]=true
   local m=meshOf(c,api)
   local key=name(c).."|"..name(m)
   if not candidateLogged[key] then candidateLogged[key]=true;log("TERMINAL candidate "..name(c).." mesh="..name(m).." visible="..tostring(visible(c,api))) end
   if candidate(o,c,api) then exact[#exact+1]=c end
  end
  for _,field in ipairs({"PCStaticMesh","StaticMeshComponent","StaticMesh","Mesh","MeshComponent","MainMesh"})do visit(get(o,field)) end
  if #exact==1 then return exact[1] end
  local key=name(o)..":reject"
  if not candidateLogged[key] then candidateLogged[key]=true;log("TERMINAL no unique stock mesh; actor="..name(o).." authority="..tostring(call(o,"HasAuthority")).." matched="..#exact.." components="..tostring(get(o,"PCStaticMesh")~=nil))end
 end
 local function target()
  local p=localPawn();if not p then return nil,"Standalone local authority not verified" end
  local rows=try(FindAllOf,"BP_BuildObject_PalBoxV2_C")
  if type(rows)~="table" then return nil,"Palbox class not available" end
  return M.select(rows,call(p,"K2_GetActorLocation"),api)
 end
 local function texture(child,file)
  local path=folder.."../Terminal/Textures/"..(file or "DesignerDisplay.png")
  local f=io.open(path,"rb");if not f and not file then path=folder.."../Terminal/Textures/Designer.png";f=io.open(path,"rb")end;if not f then return end
  local h=f:read(24);local size=f:seek("end");f:close()
  if not h or #h~=24 or h:sub(1,8)~="\137PNG\13\10\26\10" or h:sub(13,16)~="IHDR" or size>8*1024*1024 then return end
  local w,h2=string.unpack(">I4I4",h,17);if w~=1024 or h2~=1024 then return end
  local lib=find("/Script/Engine.Default__KismetRenderingLibrary")
  local tex=call(lib,"ImportFileAsTexture2D",child,path);local cls=find("/Script/Engine.Texture2D")
  if valid(tex) and valid(cls) and call(tex,"IsA",cls)==true then return tex end
 end
 local function material(child,t,surface,sourceTexture)
  if t~=theme then return end
  local tex=sourceTexture or texture(child);if not valid(tex) then return end
  local lib=find("/Script/Engine.Default__KismetMaterialLibrary")
  for _,path in ipairs({
   "/Game/Pal/Model/Weapon/PalSphere/PalSphere_001/Material/MI_PalSphere_Gold.MI_PalSphere_Gold",
   "/Game/Pal/Material/Character/Common/MI_PalLit_HumanSkin.MI_PalLit_HumanSkin"}) do
   local donor=find(path);if not valid(donor) then donor=try(LoadAsset,path) end
   if valid(donor) then
    local mid=call(lib,"CreateDynamicMaterialInstance",child,donor,api.none(),0)
    local param=FName("Base Texture")
    if valid(mid) and not same(mid,donor) and valid(call(mid,"K2_GetTextureParameterValue",param)) then
     local _,ok=call(mid,"SetTextureParameterValue",param,tex)
     if ok and same(call(mid,"K2_GetTextureParameterValue",param),tex) then
      for k,v in pairs({Metallic=.24,Roughness=.56,Specular=.4}) do
       local p=FName(k);local old=call(mid,"K2_GetScalarParameterValue",p)
       if type(old)=="number" then
        local _,success=call(mid,"SetScalarParameterValue",p,v);local n=call(mid,"K2_GetScalarParameterValue",p)
        if not success or type(n)~="number" or math.abs(n-v)>.002 then call(mid,"SetScalarParameterValue",p,old) end
       end
      end
      log("TERMINAL texture verified "..theme.." donor="..name(donor));return mid
     end
    end
   end
  end
 end
 -- Retain all three atlases via native material references on the OWNED
 -- procedural mesh. Lua variables alone do not retain Unreal UObjects.
 -- Extra override slots are beyond actual sections and never rendered.
 local flickerPath=folder.."bbpv-terminal-flicker.txt"
 local ff=io.open(flickerPath,"r");local fv=ff and ff:read(16);if ff then ff:close()end
 local flicker=fv~="off"
 local pulsing={};local counter=0;local animationFailed=false;local logged=false
 local function frameValue(state,tex)
  if not valid(state.mid)or not valid(tex)then return false end
  local param=FName("Base Texture")
  if not same(call(state.mid,"K2_GetTextureParameterValue",param),state.current)then return false end
  if same(state.current,tex)then return true end
  local _,ok=call(state.mid,"SetTextureParameterValue",param,tex)
  local live=call(state.mid,"K2_GetTextureParameterValue",param)
  if same(live,tex)then state.current=tex;return ok end
  return false
 end
 local function resetFrame(st)
  if st and valid(st.base)and valid(st.mid)and same(call(st.mid,"K2_GetTextureParameterValue",FName("Base Texture")),st.current)then
   frameValue(st,st.base)
  end
 end
 local function retain(a,st)
  local n=a.sectionCount
  if type(n)~="number"or n<1 or n>128 or call(a.child,"GetNumSections")~=n then return false,"section count"end
  -- A hidden material override is a native strong reference, without rooting
  -- objects or requiring repeated slot/mesh creation. Release with overlay.
  st.keepers={};st.frames={}
  for i=0,2 do
   local slot=n+i
   if valid(call(a.child,"GetMaterial",slot))then return false,"reserve slot occupied"end
   local tex=i==0 and st.base or texture(a.child,"DesignerDisplayPulse"..i..".png")
   if not valid(tex)then return false,"frame "..i.." import"end
   local keeper=material(a.child,theme,nil,tex)
   if not valid(keeper)or same(keeper,a.mid)then return false,"frame "..i.." material"end
   local _,ok=call(a.child,"SetMaterial",slot,keeper)
   if not ok or not same(call(a.child,"GetMaterial",slot),keeper)or call(a.child,"GetNumSections")~=n then return false,"reserve slot "..slot.." readback"end
   st.keepers[i+1]={slot=slot,mid=keeper,tex=tex}
   st.frames[i+1]=tex
  end
  log("TERMINAL animation retained 3 textures in native non-rendered material slots")
  return true
 end
 local function retained(st)
  for _,k in ipairs(st.keepers or {})do
   if not valid(k.tex)or not same(call(st.child,"GetMaterial",k.slot),k.mid)or not same(call(k.mid,"K2_GetTextureParameterValue",FName("Base Texture")),k.tex)then return false end
  end
  return st.keepers and #st.keepers==3
 end
 function self.flickerStatus()
  if not flicker then return "OFF / static"end
  return animationFailed and "Static fallback"or logged and "ON / edge pulse verified"or "ON / waiting for terminal"
 end
 function self.toggleFlicker()
  local f=io.open(flickerPath,"w");if not f then return false,"Cannot save display preference"end
  local w=f:write(flicker and "off"or "on");local c=f:close()
  if not w or not c then return false,"Cannot save display preference"end
  flicker=not flicker
  if not flicker then for _,st in pairs(pulsing)do resetFrame(st)end end
  return true,self.flickerStatus()
 end
 function self.animate()
  if (not flicker and next(pulsing)==nil)or (next(replacements)==nil and not B.active)then return end
  local pawn=localPawn();if not pawn then return end
  local pos=call(pawn,"K2_GetActorLocation");counter=(counter+1)%4
  local seen={};local allocated=0
  for _ in pairs(pulsing)do allocated=allocated+1 end
  local function visit(b)
   local a=b.active
   if not a or a.phase~="live"or a.parked or not valid(a.owner)or not valid(a.parent)or not valid(a.child)then return end
   if not same(call(a.child,"GetOwner"),a.owner)or not same(call(a.child,"GetAttachParent"),a.parent)then return end
   local nearby=distance(pos,call(a.owner,"K2_GetActorLocation"))<=2000
   local mid=a.mid;local id=addr(mid);if not id or not same(call(a.child,"GetMaterial",0),mid)then return end
   seen[id]=true
   local st=pulsing[id]
   if not nearby or not flicker then resetFrame(st);return end
   if not st then
    if allocated>=4 then return end
    local base=call(mid,"K2_GetTextureParameterValue",FName("Base Texture"))
    if not valid(base)then return end
    st={mid=mid,base=base,current=base,child=a.child};pulsing[id]=st;allocated=allocated+1
    local ok,why=retain(a,st)
    if not ok then st.failed=true;animationFailed=true;log("TERMINAL animation static fallback: "..tostring(why));return end
   end
   if st.failed then return end
   if not retained(st)then resetFrame(st);st.failed=true;animationFailed=true;log("TERMINAL animation native frame reference lost; static fallback");return end
   local t=(counter==1 and st.frames[2])or(counter==3 and st.frames[3])or st.base
   if not frameValue(st,t)then resetFrame(st);st.failed=true;animationFailed=true;log("TERMINAL display texture readback failed; static fallback");return end
   if not logged then logged=true;log("TERMINAL electronic edge animation verified (native retained texture readback)")end
  end
  if B.active then visit(B)end
  for _,b in pairs(replacements)do visit(b)end
  for id,st in pairs(pulsing)do if not seen[id]then pulsing[id]=nil end end
 end
 function self.status()
  local label=mode
  if wanted=="Original" then
   label=(next(replacements)~=nil or B.poll()~="idle") and "Original / cleanup pending" or "Original (OFF)"
  elseif wanted=="Replacement test" then label="Terminal ON / "..count().." loaded" end
  return {mode=label,theme=theme,message=status}
 end
 function self.scan()
  local r,msg=target();if not r then
   local rows=try(FindAllOf,"BP_BuildObject_PalBoxV2_C");for i,o in ipairs(type(rows)=="table" and rows or {})do if i<=20 then log("TERMINAL actor "..name(o).." authority="..tostring(call(o,"HasAuthority")).." class match="..tostring(actorOK(o,api)));if actorOK(o,api)then api.component(o)end end end
   status=msg;return false,msg end
  trace(r);status="Palbox evidence logged";return true,status
 end
 local function start(want)
  local r,msg=target();if not r then status=msg;return false,msg end
  trace(r)
  local ok,sections=pcall(function()
   local verts,indices=D.read(folder.."../Terminal/CommandTerminal.bbg")
   if want=="Preview" then for _,v in ipairs(verts) do v.position.X=v.position.X+145 end end
   return D.sections(verts,indices)
  end)
  if not ok then status="Geometry payload rejected";log(tostring(sections));return false,status end
  local applied,err=B.apply(r.component,r.owner,sections,"full",theme,material,want=="Replacement test")
  mode=applied and want or "Original";status=applied and (want=="Preview" and "Preview attached; use original Palbox" or "Visual replacement test; original interaction unchanged") or "Terminal failed; see UE4SS.log"
  if not applied then log("TERMINAL apply failed "..tostring(err)) end
  return applied,status
 end
 function self.setMode(want)
  if want~="Original" and want~="Preview" and want~="Replacement test" then return false,"Unknown mode" end
  if want~="Original" and not localPawn() then return false,"Enter a standalone world first" end
  if want==wanted and ((want=="Preview" and B.poll()=="live" and mode=="Preview") or (want=="Replacement test" and count()>0)) then
   return true,status
  end
  if not remember(want) then return false,"Cannot save terminal choice" end
  retryAt=0;pending=nil
  if want~="Replacement test" then releaseAll() end
  if B.poll()~="idle" then B.restore() end
  if want=="Original" then
   mode="Original";status="Restoring original Palbox";return true,status
  end
  if B.poll()~="idle" or (want=="Preview" and next(replacements)~=nil) then
   mode="Removing";pending=want=="Preview" and want or nil;status="Waiting for overlay cleanup";return true,status
  end
  mode="Original";status="Original Palbox"
  if want=="Replacement test" then self.tick();return true,status end
  return start(want)
 end
 function self.tick()
  if wanted=="Original" and not pending and next(replacements)==nil and B.poll()=="idle" then return end
  B.poll()
  local pawn=localPawn()
  local total=0
  for key,b in pairs(replacements) do
   local state=b.poll()
   if state=="idle" then replacements[key]=nil
   else
    total=total+1
    if wanted~="Replacement test" or not pawn or (b.active and (not valid(b.active.owner) or not valid(b.active.parent))) then
     if state=="live" or state=="fault" then b.restore() end
    end
   end
  end
  if pending=="Preview" and wanted=="Preview" and B.poll()=="idle" and next(replacements)==nil then
   pending=nil
   if pawn then start("Preview") else mode="Original";status="Enter a standalone world first" end
  end
  if wanted=="Replacement test" and pawn and B.poll()=="idle" and os.time()>=retryAt then
   retryAt=os.time()+3
   local rows=try(FindAllOf,"BP_BuildObject_PalBoxV2_C")
   if type(rows)~="table" then status="Palbox class unavailable";return end
   local candidates=M.loaded(rows,api)
   local created=0
   for _,r in ipairs(candidates) do
    local k=addr(r.owner)
    if k and not replacements[k] and (failedUntil[k] or 0)<=os.time() and created<1 and total<32 then
     if not cachedSections then
      local ok,sections=pcall(function()local verts,indices=D.read(folder.."../Terminal/CommandTerminal.bbg");return D.sections(verts,indices)end)
      if not ok then status="Geometry payload rejected";log(tostring(sections));return end
      cachedSections=sections
     end
     trace(r);local b=backend.new(api,log);replacements[k]=b;created=created+1
     local ok,err=b.apply(r.component,r.owner,cachedSections,"full",theme,material,true)
     if not ok then failedUntil[k]=os.time()+30;log("TERMINAL apply failed "..tostring(err)) end
    end
   end
   if count()>0 then status="Replacement attached to "..count().." loaded Palbox(es)"
   else
    local msg="No verified loaded Palbox (class/component/authority)"
    if status~=msg then log("TERMINAL waiting: "..msg.." actors="..#rows.." eligible="..#candidates) end;status=msg
   end
  end
 end
 function self.cleanup()pending=nil;for _,st in pairs(pulsing)do resetFrame(st)end;pulsing={};animationFailed=false;logged=false;B.restore();releaseAll();mode="Original";status="Waiting for loaded Palboxes";retryAt=os.time()+3;failedUntil={};candidateLogged={};wanted=preference() end
 return self
end
-- Read-only, bounded starter-rock diagnosis. No asset or collision writes.
function M.rockScan(log)
 local p=localPawn();if not p then return false,"Enter a standalone world first" end
 local pos=call(p,"K2_GetActorLocation")
 local list=try(FindAllOf,"StaticMeshComponent")
 if type(list)~="table" then return false,"Static mesh lookup unavailable" end
 local hits={};local count=0
 for _,c in ipairs(list) do
  count=count+1;if count>50000 then break end
  if valid(c) then
   local mesh=call(c,"GetStaticMesh")
   local point=call(c,"K2_GetComponentLocation")
   local d=distance(pos,point)
   if valid(mesh) and d<=700 then hits[#hits+1]={c=c,mesh=mesh,d=d} end
  end
 end
 table.sort(hits,function(a,b)return a.d<b.d end)
 for i=1,math.min(24,#hits) do
  local r=hits[i];log(string.format("STARTER ROCK CANDIDATE %.0f cm %s actor=%s mesh=%s collision=%s",r.d,name(r.c),name(call(r.c,"GetOwner")),name(r.mesh),tostring(call(r.c,"GetCollisionEnabled"))))
 end
 log("STARTER ROCK read-only: checked "..count.." components; nearby="..#hits.." (instanced/merged terrain may not appear)")
 return true,"Rock diagnostic written to UE4SS.log"
end
return M
