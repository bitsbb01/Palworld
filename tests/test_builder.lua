local root="source/Bitsbb01PalVariants/Scripts/"
local C=dofile(root.."bbpv_builder_catalog.lua")
local P=dofile(root.."bbpv_builder_projection.lua")
local R=dofile(root.."bbpv_builder_runtime.lua")
assert(loadfile(root.."bbpv_builder_menu.lua"))
assert(#C.designs==30)
local withWindows=0
for i,d in ipairs(C.designs)do
 local mats={}
 for m=1,3 do
  local rows=C.plan(i,m,{X=100,Y=200,Z=300},90)
  assert(#rows>=1 and #rows<=64)
  local count,prior={},0
  for _,r in ipairs(rows)do
   assert(type(r.id)=="string"and r.id==C.materials[m][r.kind])
   local stage=r.kind=="foundation"and 1 or r.kind=="roof"and 3 or 2
   assert(stage>=prior);prior=stage
   count[r.kind]=(count[r.kind]or 0)+1
   assert(r.Yaw>=0 and r.Yaw<360)
  end
  assert((count.foundation or 0)>0)
  if m==1 and (count.window or 0)>0 then withWindows=withWindows+1 end
  local s,max=P.segments(rows,256);assert(#s>0 and #s<=256 and #s<=max)
  local seen={}
  for _,e in ipairs(s)do
   local a,b=P.pointKey(e.a),P.pointKey(e.b)
   assert(a~=b);if a>b then a,b=b,a end
   assert(not seen[a.."|"..b]);seen[a.."|"..b]=true
  end
  if d.windows then assert((count.window or 0)>0)end
  mats[m]=#rows
 end
 assert(mats[1]==mats[2] and mats[1]==mats[3])
end
assert(withWindows==6)
print("PASS: 30 designs × 3 materials; order, exact IDs, <=64 pieces, six glazed designs, projection deduplication and cap")

local function mock()
 local clock=0;local scans=0;local groundCalls=0;local spawns={};local pending=nil
 local allowContext=true;local allowGround=true;local allowRows=true;local allowBase=true
 local owner="owner1";local base="base1"
 local ctx={world={key=101},mgr={key=202},uidstr=owner,pos={X=0,Y=0,Z=0}}
 local aim={X=1000,Y=0,Z=0}
 local rows={{actor={key=1},pos={X=-5000,Y=-5000,Z=0},owner=owner,base=base,objectId="anchor",yaw=0}}
 local serial=10
 local a={
  now=function()return clock end,
  context=function()return allowContext and ctx or nil end,
  addr=function(o)return o and o.key end,
  aim=function()return aim end,
  objects=function()scans=scans+1;return rows end,
  ownedBase=function()return allowBase and base or nil end,
  baseOK=function(_,_,b)return allowBase and b==base end,
  ground=function()groundCalls=groundCalls+1;return allowGround,"mock terrain" end,
  rowOK=function(_,id)return allowRows and type(id)=="string" end,
  draw=function(_,r,ok)assert(type(r)=="table" and type(ok)=="boolean")end,
  spawn=function(_,target)
   spawns[#spawns+1]=target;pending=target;return true
  end
 }
 local function add(t,who,b,yaw)
  serial=serial+1
  local r={actor={key=serial},pos={X=t.X,Y=t.Y,Z=t.Z},owner=who or owner,base=b or base,objectId=t.id,yaw=yaw or t.Yaw}
  rows[#rows+1]=r;return r
 end
 return {
  app=R.new(root,function()end,a),rows=rows,ctx=ctx,spawns=spawns,add=add,
  setAim=function(x)aim={X=x,Y=0,Z=0}end,
  advance=function(n)clock=clock+(n or 2)end,
  scans=function()return scans end,groundCalls=function()return groundCalls end,
  finish=function()assert(pending);local v=add(pending);pending=nil;return v end,
  ground=function(v)allowGround=v end,allowRows=function(v)allowRows=v end,
  base=function(v)allowBase=v end,context=function(v)allowContext=v end
 }
end
-- Initial aim may update; pin freezes coordinates, no spawn.
local m=mock();local b=m.app
assert(b.choose(2,1));b.aimTick();local first=b.status().preview[1]
local n=m.scans();b.aimTick();assert(m.scans()==n,"aim should reuse short read-only scan")
assert(b.commit());assert(b.status().phase=="pinned"and #m.spawns==0 and m.scans()>n)
local pinned=b.status().preview[1];assert(first.X==pinned.X)
m.setAim(2000);m.advance();b.aimTick()
assert(b.status().preview[1].X==pinned.X)
assert(not b.rotate(90)and not b.raise(25))
-- Exactly one native match (proper owner, base, ID and yaw) disappears;
-- second F7 must re-scan and build only unmatched rows.
local manually=m.add(pinned)
m.advance();b.aimTick();assert(b.status().done==1 and b.status().total==4 and #b.status().preview==3)
local scansBefore=m.scans();assert(b.commit());assert(m.scans()>scansBefore and b.status().phase=="build")
assert(#m.spawns==0)
for i=1,3 do
 b.tick();assert(#m.spawns==i and b.status().done==i)
 m.finish();b.tick()
 assert(b.status().done==i+1)
end
assert(b.status().phase=="idle"and b.status().done==4 and #m.spawns==3)
print("PASS: two-step pin, fixed aim, manual progress, fresh checks, only missing pieces placed, completion count")
-- A changed base, obstructed terrain, or unmatched manually placed object
-- prevents confirmation. Cancel does not spawn or automatically clear objects.
m=mock();b=m.app;assert(b.choose(1,1));assert(b.commit())
m.ground(false);assert(not b.commit());assert(#m.spawns==0 and b.status().phase=="pinned")
m.ground(true);m.base(false);assert(not b.commit());assert(#m.spawns==0)
m.base(true);local t=b.status().preview and b.status().preview[1];b.aimTick();t=b.status().preview[1]
m.add(t,"other-owner");assert(not b.commit()and #m.spawns==0);b.cancel()
m=mock();b=m.app;assert(b.choose(1,1));assert(b.commit());b.aimTick();t=b.status().preview[1]
m.add(t,nil,nil,t.Yaw+25);assert(not b.commit()and #m.spawns==0)
b.cancel();assert(b.status().phase=="idle")
-- Once a requested piece is waiting, no request repeats on missing/ambiguous readback.
m=mock();b=m.app;assert(b.choose(1,1));assert(b.commit());assert(b.commit());b.tick()
for i=1,15 do b.tick()end
assert(#m.spawns==1 and b.status().phase=="idle")
-- If an already verified piece disappears, stop without another request.
m=mock();b=m.app;assert(b.choose(2,1));assert(b.commit());assert(b.commit());b.tick();m.finish();b.tick()
assert(b.status().done==1);table.remove(m.rows,#m.rows);b.tick();assert(#m.spawns==1 and b.status().phase=="idle")
-- Cross-world transition after pin invalidates the plan.
m=mock();b=m.app;assert(b.choose(1,1));assert(b.commit());m.ctx.world={key=999}
assert(not b.commit()and #m.spawns==0);b.cleanup();assert(not b.status().pinned and b.status().phase=="idle")
-- Native row missing prevents a new glazed blueprint before any placement.
m=mock();b=m.app;assert(b.choose(19,2));m.allowRows(false);assert(not b.commit());assert(#m.spawns==0)
print("PASS: obstruction/terrain/base/row/rotation/ownership refusal, no retry, support-loss stop, map cleanup")
