-- Independent aim/place engine. No save writes, actor deletion or resource clearing.
local M={}
local function near(a,b,xy,z)return (a.X-b.X)^2+(a.Y-b.Y)^2<=xy^2 and math.abs(a.Z-b.Z)<=z end
local function sameID(a,b)return type(a)=="string" and type(b)=="string" and a:lower()==b:lower()end
function M.new(folder,log,A)
 local P=dofile(folder.."bbpv_builder_catalog.lua")
 P.load(folder,log)
 local N=dofile(folder.."bbpv_blueprints.lua").native
 A=A or N
 local self={catalog=P.designs,materials=P.materials}
 local chosen,mat,yaw,height=1,1,0,0
 local phase,reason,preview,job="idle","Choose a blueprint with F6",nil,nil
 local pin,lastDone,lastTotal=nil,0,0
 local cache=nil
 local now=A.now or os.time
 local function scanFor(c,full)
  local w,m=A.addr(c.world),A.addr(c.mgr)
  if not w or not m then return end
  local t=now()
  if not full and cache and cache.world==w and cache.mgr==m and cache.owner==c.uidstr and t>=cache.time and t-cache.time<2 then return cache.rows end
  local rows=A.objects(c)
  if rows then for _,r in ipairs(rows)do r.key=A.addr(r.actor)end end
  cache=rows and {time=t,world=w,mgr=m,owner=c.uidstr,rows=rows}or nil
  return rows
 end
 local function wallKind(k)return k=="wall"or k=="door"or k=="window"end
 local function rotationOK(r,t,required)
  if type(r.yaw)~="number" or r.yaw~=r.yaw then return not required end
  local period=wallKind(t.kind)and 360 or 90
  local delta=(r.yaw-t.Yaw+period/2)%period-period/2
  return math.abs(delta)<=8
 end
 local function note(msg)if reason~=msg then reason=msg;log("F6 BUILDER "..msg)end end
 local function camera(c)
  if A.aim then return A.aim(c)end
  local cm=N.get(c.pc,"PlayerCameraManager")
  local o=N.xyz(N.call(cm,"GetCameraLocation"));local rot=N.call(cm,"GetCameraRotation")
  local p,y=N.get(rot,"Pitch"),N.get(rot,"Yaw")
  if not o or type(p)~="number"or type(y)~="number"then return end
  p,y=math.rad(p),math.rad(y)
  local d=2600;local to={X=o.X+d*math.cos(p)*math.cos(y),Y=o.Y+d*math.cos(p)*math.sin(y),Z=o.Z+d*math.sin(p)}
  local out={};local cl={R=0,G=0,B=0,A=0}
  if N.call(c.sys,"LineTraceSingle",c.p,o,to,0,false,{},0,out,true,cl,cl,0.0)~=true then return end
  local at=N.xyz(N.get(out,"ImpactPoint"));local normal=N.xyz(N.get(out,"ImpactNormal"))
  local comp=N.get(out,"Component");comp=N.call(comp,"get")or comp;if not N.valid(comp)then comp=N.call(comp,"Get")end
  if not at or not normal or normal.Z<.85 or not N.name(comp):find("Landscape",1,true) then return end
  return at
 end
 local function ownedBase(c,o,scan)
  if A.ownedBase then return A.ownedBase(c,o,scan) end
  local camp=N.call(c.camps,"GetInRangedBaseCamp",o,0);local uid=N.valid(camp)and N.guid(N.call(camp,"GetId"))
  if not uid then return end
  for _,r in ipairs(scan)do if r.base==uid and r.owner==c.uidstr then return uid end end
 end
 local function draw(c,rows,ok)
  if A.draw then A.draw(c,rows,ok);return end
  local color=ok and {R=.1,G=.85,B=.75,A=1}or{R=1,G=.2,B=.2,A=1}
  for _,t in ipairs(rows)do
   local wall=wallKind(t.kind)
   local half=wall and {X=198,Y=12,Z=162.5}or {X=198,Y=198,Z=15}
   local pos={X=t.X,Y=t.Y,Z=t.Z+(wall and 162.5 or -15)}
   N.call(c.sys,"DrawDebugBox",c.p,pos,half,color,{Pitch=0,Yaw=t.Yaw,Roll=0},.85,3)
  end
 end
 local function context()return A.context()end
 local function foundationOverlap(r,t)
  if math.abs(r.pos.Z-t.Z)>325 then return false end
  if not near(r.pos,t,570,325)then return false end
  if type(r.yaw)~="number"then return true end -- unknown orientation: conservative
  local a,b=math.rad(t.Yaw),math.rad(r.yaw)
  local ax,ay,bx,by=math.cos(a),math.sin(a),math.cos(b),math.sin(b)
  local dx,dy=r.pos.X-t.X,r.pos.Y-t.Y
  for _,q in ipairs({{ax,ay},{-ay,ax},{bx,by},{-by,bx}})do
   local x,y=q[1],q[2]
   local span=197*(math.abs(x*ax+y*ay)+math.abs(-x*ay+y*ax)+math.abs(x*bx+y*by)+math.abs(-x*by+y*bx))
   if math.abs(dx*x+dy*y)>=span then return false end
  end
  return true
 end
 local function blocked(scan,t,own)
  for _,r in ipairs(scan)do
   if not (own and r.key and own[r.key])and r.pos then
    if t.kind=="foundation"and type(r.objectId)=="string"and r.objectId:lower():find("foundation",1,true)then
     if foundationOverlap(r,t)then return true end
    elseif near(r.pos,t,t.kind=="foundation"and 290 or 180,t.kind=="foundation"and 325 or 160)then return true end
   end
  end
  return false
 end
 local function allcheck(c,rows,scan,base,own)
  local seen={}
  for i,t in ipairs(rows)do
   if not seen[t.id] then if not A.rowOK(c,t.id,"BuildObjectDataTable")then return false,"Unavailable native row: "..t.id end;seen[t.id]=true end
   if not A.baseOK(c,t,base)then return false,"Piece "..i.." is outside the owned base"end
   if blocked(scan,t,own)then return false,"Existing structure near piece "..i end
   if t.kind=="foundation"then local ok,why=A.ground(c,t);if not ok then return false,"Foundation "..i..": "..tostring(why)end end
  end
  return true
 end
 -- Confirm manual progress from exact native row, same owner/base, nearby
 -- location AND matching rotation; never snap or mutate a native object.
 local function matchProgress(rows,scan,owner,base)
  local remaining,owned,verified={}, {},{}
  for _,t in ipairs(rows)do
   local match,n=nil,0
   for _,r in ipairs(scan)do
    local key=r.key
    if key and not owned[key]and r.pos and sameID(r.objectId,t.id)and r.owner==owner and r.base==base and near(r.pos,t,45,45)and rotationOK(r,t,true)then
     match=key;n=n+1
    end
   end
   if n>1 then return nil,nil,nil,"Multiple native pieces match; check the pinned area"end
   if n==1 then owned[match]=true;verified[match]=t
   else remaining[#remaining+1]=t end
  end
  return remaining,owned,verified
 end
 local function progressMessage(done,total)
  return tostring(done).." / "..tostring(total).." verified pieces"
 end
 function self.status()
  local remaining
  if job then remaining={};for i=job.done+1,#job.rows do remaining[#remaining+1]=job.rows[i]end end
  local sizeRows=P.plan(chosen,mat,{X=0,Y=0,Z=0},yaw)
  local minx,maxx,miny,maxy,high=math.huge,-math.huge,math.huge,-math.huge,0
  local counts={foundation=0,wall=0,door=0,window=0,roof=0}
  for _,v in ipairs(sizeRows)do
   counts[v.kind]=(counts[v.kind]or 0)+1
   if v.kind=="foundation"then
    local a=math.rad(v.Yaw);local spread=200*(math.abs(math.cos(a))+math.abs(math.sin(a)))
    minx=math.min(minx,v.X-spread);maxx=math.max(maxx,v.X+spread);miny=math.min(miny,v.Y-spread);maxy=math.max(maxy,v.Y+spread)
   else high=math.max(high,325)end
  end
  local done=job and job.initialDone+job.done or preview and preview.verifiedCount or lastDone
  local total=job and job.total or phase=="idle"and lastTotal>0 and lastTotal or #sizeRows
  return {phase=phase,reason=reason,design=chosen,material=mat,rotation=yaw,height=height,count=#sizeRows,counts=counts,preview=remaining or preview and preview.remaining or nil,valid=job~=nil or preview and preview.ok or false,done=done,total=total,pinned=pin~=nil,size=string.format("%.1f x %.1f m%s",(maxx-minx)/100,(maxy-miny)/100,high>0 and " / 3.25 m rise" or "")}
 end
 function self.describe(index,material)
  if not P.designs[index]or not P.materials[material]then return end
  return #P.plan(index,material,{X=0,Y=0,Z=0},0)
 end
 function self.choose(index,material)
  if job then return false,"Finish or cancel current build"end
  if not P.designs[index]or not P.materials[material]then return false,"Invalid blueprint"end
  chosen,mat=index,material;phase="aim";preview=nil;pin=nil;cache=nil;yaw=0;height=0;lastDone,lastTotal=0,0
  note("Aim at clear ground inside your own base; F7 pins the checked plan");return true
 end
 function self.rotate(delta)
  if phase~="aim" then return false end
  yaw=(yaw+delta)%360;preview=nil;return true
 end
 function self.raise(delta)
  if phase~="aim"then return false end
  height=math.max(-25,math.min(100,height+delta));preview=nil;return true
 end
 local function stop(msg)
  if job then lastDone,lastTotal=job.initialDone+job.done,job.total
  elseif preview then lastDone,lastTotal=preview.verifiedCount or 0,#preview.rows end
  job=nil;pin=nil;phase="idle";preview=nil;cache=nil;note(msg)
 end
 function self.cancel()
  local pending=job and job.wait~=nil
  stop(pending and "Stopped; requested piece may still finish" or "Cancelled; already placed pieces remain");return true
 end
 function self.cleanup()job=nil;preview=nil;pin=nil;cache=nil;phase="idle";reason="Choose a blueprint with F6";lastDone,lastTotal=0,0 end
 local function current(full)
  local c=context();if not c then return nil,"Standalone world not verified"end
  local world,mgr=A.addr(c.world),A.addr(c.mgr)
  if not world or not mgr then return nil,"World identity unavailable"end
  local o,rows
  if pin then
   if c.uidstr~=pin.owner or world~=pin.world or mgr~=pin.mgr then return nil,"Pinned world changed; F8 cancel"end
   o=pin.origin;rows=pin.rows
   if not near(c.pos,o,3200,1900)then return nil,"Return near the pinned plan"end
  else
   local at=camera(c);if not at then return nil,"Aim at level, clear landscape"end
   if not near(c.pos,at,2600,1800)then return nil,"Aim closer"end
   o={X=at.X,Y=at.Y,Z=at.Z+40+height}
   rows=P.plan(chosen,mat,o,yaw)
  end
  local scan=scanFor(c,full);if not scan then return nil,"Native building scan unavailable"end
  local base=ownedBase(c,o,scan);if not base or pin and base~=pin.base then return nil,"Plan must stay inside a base you own"end
  local remaining,owned,verified=rows,{},{}
  if pin then
   local why;remaining,owned,verified,why=matchProgress(rows,scan,c.uidstr,base)
   if not remaining then return nil,why end
  end
  local ok,why
  if full then ok,why=allcheck(c,remaining,scan,base,owned)
  else
   ok,why=true,pin and "Pinned; F7 checks again and builds remaining"or "F7 checks all pieces and pins"
   -- Preview is preliminary: sample base checks, then run every check
   -- afresh on either F7 press. Avoid hundreds of native calls per HUD tick.
   local step=math.max(1,math.ceil(#remaining/12))
   for i,t in ipairs(remaining)do
    if ((i==1 or i==#remaining or (i-1)%step==0)and not A.baseOK(c,t,base))or blocked(scan,t,owned)then ok=false;why="Overlap or base edge";break end
   end
  end
  return {c=c,rows=rows,remaining=remaining,owned=owned,verified=verified,verifiedCount=#rows-#remaining,ok=ok,why=why or "Placement verified",base=base,origin=o,owner=c.uidstr,world=world,mgr=mgr}
 end
 function self.aimTick()
  if phase~="aim"and phase~="pinned"then return end
  local p,why=current(false);preview=p
  if not p then note(why);return end
  draw(p.c,p.remaining,p.ok);note(p.why)
 end
 function self.commit()
  if (phase~="aim"and phase~="pinned")or job then return false,"Select blueprint first"end
  local p,why=current(true);preview=p -- fresh native scan, row, terrain, base and overlap checks
  if not p or not p.ok then note(p and p.why or why);return false,reason end
  if phase=="aim"then
   pin={origin=p.origin,rows=p.rows,base=p.base,owner=p.owner,world=p.world,mgr=p.mgr}
   phase="pinned";cache=nil
   note("Plan pinned. Walk around or build manually; F7 builds remaining");return true
  end
  if #p.remaining==0 then stop("Completed "..progressMessage(p.verifiedCount,#p.rows));return true end
  -- Only the exact unmatched rows are queued. Earlier manually matched pieces
  -- must remain verified for every native placement request.
  job={rows=p.remaining,total=#p.rows,initialDone=p.verifiedCount,owner=p.owner,base=p.base,world=p.world,mgr=p.mgr,origin=p.origin,done=0,seen=p.owned,verified=p.verified,wait=nil,polls=0}
  preview=nil;pin=nil;cache=nil;phase="build";note("Building free test "..progressMessage(job.initialDone,job.total));return true
 end
 function self.tick()
  if not job then return end
  local c=context()
  if not c or c.uidstr~=job.owner or A.addr(c.world)~=job.world or A.addr(c.mgr)~=job.mgr or not near(c.pos,job.origin,3200,1900)then return stop("World/player changed; stopped")end
  local scan=A.objects(c);if not scan then return stop("Building scan unavailable; stopped")end
  local byKey={};for _,r in ipairs(scan)do local key=A.addr(r.actor);r.key=key;if key then byKey[key]=r end end
  for key,t in pairs(job.verified)do
   local r=byKey[key]
   if not r or not r.pos or not sameID(r.objectId,t.id)or r.owner~=job.owner or r.base~=job.base or not near(r.pos,t,45,45)or not rotationOK(r,t,wallKind(t.kind))then
    return stop("Previously verified piece changed; stopped")
   end
  end
  local remaining={};for i=job.done+1,#job.rows do remaining[#remaining+1]=job.rows[i]end;draw(c,remaining,true)
  if job.wait then
   local t=job.wait;local matches={}
   for _,r in ipairs(scan)do if r.pos and sameID(r.objectId,t.id)and r.owner==job.owner and r.base==job.base and near(r.pos,t,45,45)and rotationOK(r,t,wallKind(t.kind))and r.key and not job.seen[r.key]then matches[#matches+1]=r end end
   if #matches==1 then
    local a=matches[1].key;if not a then return stop("Spawn identity unavailable; stopped")end
    job.seen[a]=true;job.verified[a]=t;job.done=job.done+1;job.wait=nil;job.polls=0
    if job.done==#job.rows then return stop("Completed "..progressMessage(job.initialDone+job.done,job.total))end
    note("Building "..progressMessage(job.initialDone+job.done,job.total));return
   elseif #matches>1 or job.polls>=8 then return stop("Native placement not verified; stopped without retry")end
   job.polls=job.polls+1;return
  end
  local t=job.rows[job.done+1]
  if not A.baseOK(c,t,job.base)or blocked(scan,t,job.seen)then return stop("Area changed; stopped")end
  if t.kind=="foundation"then local ok,why=A.ground(c,t);if not ok then return stop("Ground changed: "..tostring(why))end end
  if not A.rowOK(c,t.id,"BuildObjectDataTable")then return stop("Native row lost; stopped")end
  local v
  if A.spawn then v=A.spawn(c,t)else v=N.call(c.mgr,"RequestSpawnMapObjectByPlayer_Server",FName(t.id),{X=t.X,Y=t.Y,Z=t.Z},{Pitch=0,Yaw=t.Yaw,Roll=0},c.uid)end
  if v~=true then return stop("Native request rejected: "..t.id)end
  log("F6 BUILDER requested "..t.id);job.wait=t;job.polls=0
 end
 return self
end
return M
