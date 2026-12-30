-- Original Workshop blueprint prototype. Explicit opt-in only, standalone only.
-- Does not alter save arrays, delete existing structures, or call actor SpawnActor.
local M={}
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function same(a,b)local x,y=addr(a),addr(b);return x~=nil and x==y end
local function name(o)return valid(o) and call(o,"GetFullName") or "" end
local function find(p)return try(StaticFindObject,p) end
local function str(v)return call(v,"ToString")end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1e7 end
local function xyz(v)local x,y,z=get(v,"X"),get(v,"Y"),get(v,"Z");if finite(x) and finite(y) and finite(z) then return {X=x,Y=y,Z=z}end end
local function guid(g)
 local p={};for _,k in ipairs({"A","B","C","D"})do local n=get(g,k);if type(n)~="number" or n%1~=0 then return end;p[#p+1]=n end
 if p[1]==0 and p[2]==0 and p[3]==0 and p[4]==0 then return end
 return table.concat(p,":")
end
local function context()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or (call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true) or call(pc,"HasAuthority")~=true then return end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return end
 local n=call(pc,"GetNetMode");local sys=find("/Script/Engine.Default__KismetSystemLibrary")
 if n~=0 and n~="Standalone" and n~="NM_Standalone" and (n~=nil or call(sys,"IsStandalone",p)~=true) then return end
 local u=find("/Script/Pal.Default__PalUtility");if not valid(u) then return end
 local uid=call(u,"GetPlayerUIDByActor",p);local uidstr=guid(uid)
 if not uidstr or guid(call(u,"GetLocalPlayerUID",p))~=uidstr then return end
 local mgr=call(u,"GetMapObjectManager",p);local camps=call(u,"GetBaseCampManager",p)
 if not valid(mgr) or not valid(camps) or not valid(find("/Script/Pal.PalMapObjectManager:RequestSpawnMapObjectByPlayer_Server")) then return end
 local pos=xyz(call(p,"K2_GetActorLocation"));local w=call(p,"GetWorld")
 if not pos or not valid(w) then return end
 return {pc=pc,p=p,pos=pos,world=w,mgr=mgr,camps=camps,uid=uid,uidstr=uidstr,sys=sys}
end
local function inspect(o,c)
 if not valid(o) or not same(call(o,"GetWorld"),c.world) or not name(o):match("^BP_BuildObject_[%w_]+_C ") then return end
 local model=call(o,"GetModel");if not valid(model) then return end
 local pos=xyz(call(o,"K2_GetActorLocation"));if not pos then return end
 local rot=call(o,"K2_GetActorRotation");local yaw=get(rot,"Yaw")
 return {actor=o,model=model,pos=pos,yaw=finite(yaw)and yaw or nil,objectId=str(get(model,"MapObjectMasterDataId")),buildId=str(get(model,"BuildObjectId")),owner=guid(call(model,"GetBuildPlayerUId_BP")),base=guid(get(model,"BaseCampIdBelongTo"))}
end
local function objects(c)
 local all=try(FindAllOf,"PalBuildObject")
 if type(all)~="table" or #all>15000 then return nil end
 local out={};for _,o in ipairs(all)do local r=inspect(o,c);if r then out[#out+1]=r end end;return out
end
local function rowOK(c,id,key)
 local tbl=get(c.mgr,key);local lib=find("/Script/Engine.Default__DataTableFunctionLibrary")
 return valid(tbl) and valid(lib) and call(lib,"DoesDataTableRowExist",tbl,FName(id))==true
end
local function baseOK(c,t,base)
 for _,d in ipairs({{0,0},{200,200},{-200,200},{200,-200},{-200,-200}})do
  local a=math.rad(t.Yaw);local point={X=t.X+math.cos(a)*d[1]-math.sin(a)*d[2],Y=t.Y+math.sin(a)*d[1]+math.cos(a)*d[2],Z=t.Z}
  local model=call(c.camps,"GetInRangedBaseCamp",point,0)
  if not valid(model) or guid(call(model,"GetId"))~=base then return false end
 end
 return true
end
local function ground(c,target)
 if not valid(c.sys) then return false,"trace missing" end
 local clear={R=0,G=0,B=0,A=0}
 for _,d in ipairs({{0,0},{145,145},{-145,145},{145,-145},{-145,-145}}) do
  local a=math.rad(target.Yaw);local from={X=target.X+math.cos(a)*d[1]-math.sin(a)*d[2],Y=target.Y+math.sin(a)*d[1]+math.cos(a)*d[2],Z=target.Z+100}
  local to={X=from.X,Y=from.Y,Z=target.Z-190}
  local out={}
  local hit=call(c.sys,"LineTraceSingle",c.p,from,to,0,false,{},0,out,true,clear,clear,0.0)
  local at=xyz(get(out,"ImpactPoint"));local norm=xyz(get(out,"ImpactNormal"))
  local comp=get(out,"Component");local component=call(comp,"get") or comp
  if not valid(component) then component=call(comp,"Get")end
  local cname=name(component)
  if hit~=true or not at or not norm or norm.Z<.85 or at.Z>target.Z+15 or at.Z<target.Z-175 or not cname:find("Landscape",1,true) then
   return false,"ground not verified: "..tostring(cname)
  end
 end
 return true
end
local function draw(c,rows)
 -- Debug drawing may be compiled out in shipping builds; no actors are created.
 local color={R=.15,G=.9,B=1,A=1}
 for _,t in ipairs(rows)do call(c.sys,"DrawDebugBox",c.p,{X=t.X,Y=t.Y,Z=t.Z-35},{X=196,Y=196,Z=35},color,{Pitch=0,Yaw=t.Yaw,Roll=0},12,4)end
end
function M.new(folder,log,A)
 local P=dofile(folder.."bbpv_blueprint_planner.lua")
 A=A or {context=context,objects=objects,ground=ground,draw=draw,rowOK=rowOK,baseOK=baseOK}
 local self={};local index,turn=1,0;local anchor,plan,job;local message="Choose a plan and stand on your foundation"
 local function report(s)message=s;log("BLUEPRINT "..s);return false,s end
 local function invalidate()anchor=nil;plan=nil end
 local function blocked(rows,t)
  for _,r in ipairs(rows)do if P.near(r.pos,t,230,180) then return true end end
  return false
 end
 function self.status()
  local d=P.designs[index]
  return {design=d.name,detail=d.desc,rotation=tostring(turn).." degrees",material=anchor and anchor.material or "Stand on native foundation",cost=anchor and P.cost(anchor.material,#d.offsets) or tostring(#d.offsets).." new pieces",state=job and ("Building "..job.verified.."/"..#job.rows) or message,armed=plan~=nil and not job}
 end
 function self.next()
  if job then return report("Cancel active build before changing plan")end
  index=index%#P.designs+1;invalidate();message="Select preview";return true,P.designs[index].name
 end
 function self.rotate()
  if job then return report("Cancel active build before rotating")end
  turn=(turn+90)%360;invalidate();message="Select preview";return true,tostring(turn).." degrees"
 end
 function self.preview()
  if job then return report("Cancel active build before preview")end
  invalidate()
  local c=A.context();if not c then return report("Standalone placement API unavailable")end
  local rows=A.objects(c);if not rows then return report("Native building scan unavailable")end
  local list={}
  for _,r in ipairs(rows)do
   local mat=type(r.buildId)=="string" and P.allowed[r.buildId:lower()]
   if mat and type(r.objectId)=="string" and r.objectId:lower()==r.buildId:lower() and r.owner==c.uidstr and r.base and P.near(r.pos,c.pos,155,300) then
    local rot=call(r.actor,"K2_GetActorRotation");local yaw,pitch,roll=get(rot,"Yaw"),get(rot,"Pitch"),get(rot,"Roll")
    local off=xyz(get(r.actor,"SpawnLocationOffset"))
    if finite(yaw) and finite(pitch) and finite(roll) and math.abs(pitch)<1 and math.abs(roll)<1 and off and math.abs(off.X)+math.abs(off.Y)+math.abs(off.Z)<1 then
     list[#list+1]={row=r,material=mat,Yaw=yaw}
    end
   end
  end
  if #list~=1 then
   local n=0
   for _,r in ipairs(rows)do if P.near(r.pos,c.pos,500,500) and n<12 then n=n+1;log("BLUEPRINT nearby "..tostring(r.buildId).." map="..tostring(r.objectId).." owner_match="..tostring(r.owner==c.uidstr).." in_base="..tostring(r.base~=nil).." actor="..name(r.actor))end end
   return report("Stand centrally on one owned level foundation inside your base")end
  local pick=list[1];local r=pick.row
  if not A.rowOK(c,r.buildId,"BuildObjectDataTable") then return report("Native build row not verified")end
  local pos={X=r.pos.X,Y=r.pos.Y,Z=r.pos.Z,Yaw=pick.Yaw}
  local p=P.plan(index,pos,turn,400)
  for i,t in ipairs(p)do
   if blocked(rows,t) then return report("Occupied target "..i.."; rotate or choose another anchor")end
   if not A.baseOK(c,t,r.base) then return report("Target "..i.." is outside the same base")end
   local safe,why=A.ground(c,t);if not safe then return report("Target "..i..": "..tostring(why))end
  end
  anchor={material=pick.material,owner=c.uidstr,base=r.base,id=r.objectId,buildId=r.buildId,position=pos,world=addr(c.world),actor=addr(r.actor),manager=addr(c.mgr)}
  plan=p
  A.draw(c,p)
  for i,t in ipairs(p)do log(string.format("BLUEPRINT plan %d %s xyz=%.1f,%.1f,%.1f yaw=%.1f",i,anchor.id,t.X,t.Y,t.Z,t.Yaw))end
  message="Preview checked; confirm free test";return true,message
 end
 function self.confirm()
  if job then return report("Already building")end
  if not plan or not anchor then return report("Preview a clear approved plan first")end
  job={rows=plan,verified=0,waiting=nil,polls=0};plan=nil
  message="Queued; one piece at a time";return true,message
 end
 function self.cancel()job=nil;invalidate();message="Stopped; placed pieces stay in world";return true,message end
 function self.cleanup()job=nil;invalidate();message="Session ended; preview again" end
 local function stop(s)job=nil;invalidate();return report(s)end
 function self.tick()
  if not job then return end
  local c=A.context()
  if not c or c.uidstr~=anchor.owner or addr(c.world)~=anchor.world or addr(c.mgr)~=anchor.manager or not P.near(c.pos,anchor.position,600,350) then return stop("Context changed; stopped")end
  local rows=A.objects(c);if not rows then return stop("Building scan failed; stopped")end
  local anchorOK=false
  for _,r in ipairs(rows)do if addr(r.actor)==anchor.actor and r.owner==anchor.owner and r.base==anchor.base and r.buildId==anchor.buildId and P.near(r.pos,anchor.position,5,5) then anchorOK=true;break end end
  if not anchorOK then return stop("Anchor disappeared; stopped")end
  if job.waiting then
   local t=job.waiting;local matches=0
   for _,r in ipairs(rows)do
    if r.objectId==anchor.id and r.owner==anchor.owner and r.base==anchor.base and P.near(r.pos,t,35,35) then matches=matches+1 end
   end
   if matches==1 then job.verified=job.verified+1;job.waiting=nil;job.polls=0;log("BLUEPRINT verified placed piece "..job.verified)
   elseif matches>1 or job.polls>=5 then return stop("Placement not uniquely verified; stopped without retry")
   else job.polls=job.polls+1;return end
   if job.verified==#job.rows then return stop("Completed "..job.verified.." verified pieces")end
   return -- never send two requests in a single tick
  end
  local target=job.rows[job.verified+1]
  if blocked(rows,target) then return stop("Target newly occupied; stopped")end
  if not A.baseOK(c,target,anchor.base) then return stop("Target outside verified base; stopped")end
  local safe,why=A.ground(c,target);if not safe then return stop("Ground changed; "..tostring(why))end
  if not A.rowOK(c,anchor.buildId,"BuildObjectDataTable") then return stop("Build data lost; stopped")end
  local result
  if A.spawn then result=A.spawn(c,anchor.id,target)
  else result=call(c.mgr,"RequestSpawnMapObjectByPlayer_Server",FName(anchor.id),{X=target.X,Y=target.Y,Z=target.Z},{Pitch=0,Yaw=target.Yaw,Roll=0},c.uid) end
  log("BLUEPRINT native request result="..tostring(result))
  if result~=true then return stop("Native request declined or unavailable; no retry")end
  job.waiting=target;job.polls=0
 end
 return self
end
M.native={context=context,objects=objects,ground=ground,rowOK=rowOK,baseOK=baseOK,valid=valid,addr=addr,xyz=xyz,guid=guid,call=call,get=get,name=name,find=find}
return M
