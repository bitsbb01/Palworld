-- Original blueprint layouts, not imported designs. Dimensions calibrated from
-- MapPal's MIT documentation: 400 cm pitch / edges +/-200 / 325 cm rise.
local M={}
M.materials={
 {name="Wood",foundation="Wooden_foundation",wall="Wooden_wall",door="Wooden_DoorWall",window="Wood_WindowWall",roof="Wooden_roof"},
 {name="Stone",foundation="Stone_Foundation",wall="Stone_wall",door="Stone_DoorWall",window="Stone_WindowWall",roof="Stone_Roof"},
 {name="Metal",foundation="Metal_Foundation",wall="Metal_wall",door="Metal_DoorWall",window="Metal_WindowWall",roof="Metal_Roof"}
}
local function rect(w,h)
 local t={};for y=0,h-1 do for x=0,w-1 do t[#t+1]={x,y} end end;return t
end
local function shape(rows)
 local t={};for y,row in ipairs(rows)do for x=1,#row do if row:sub(x,x)=="#" then t[#t+1]={x-1,y-1}end end end;return t
end
M.designs={
 {name="Single tile",desc="Placement calibration",tiles=rect(1,1),kind="deck"},
 {name="Starter deck",desc="2 x 2 platform",tiles=rect(2,2),kind="deck"},
 {name="Workshop apron",desc="3 x 2 platform",tiles=rect(3,2),kind="deck"},
 {name="Farm terrace",desc="4 x 3 platform",tiles=rect(4,3),kind="deck"},
 {name="L-shaped patio",desc="Five tile corner",tiles=shape({"###","#..","#.."}),kind="deck"},
 {name="Sun court",desc="Open central courtyard",tiles=shape({"###","#.#","###"}),kind="deck"},
 {name="Crossroads",desc="Five tile intersection",tiles=shape({".#.","###",".#."}),kind="deck"},
 {name="Long walkway",desc="Five tiles in a line",tiles=rect(5,1),kind="deck"},
 {name="U-shaped pier",desc="Open courtyard terrace",tiles=shape({"#.#","#.#","###"}),kind="deck"},
 {name="Stepped plaza",desc="Three widening steps",tiles=shape({"#..","##.","###"}),kind="deck"},
 {name="Watchman's shelter",desc="Compact roofed room",tiles=rect(1,1),kind="cabin"},
 {name="Trail cabin",desc="Two tile roofed room",tiles=rect(2,1),kind="cabin"},
 {name="Hearth cottage",desc="2 x 2 cabin",tiles=rect(2,2),kind="cabin"},
 {name="Craft hall",desc="3 x 2 roofed room",tiles=rect(3,2),kind="cabin"},
 {name="Ranch lodge",desc="3 x 3 spacious hall",tiles=rect(3,3),kind="cabin"},
 {name="Garden enclosure",desc="3 x 3 walled yard",tiles=rect(3,3),kind="yard"},
 {name="Twin-wing pavilion",desc="L-shaped roofed hall",tiles=shape({"###","##.","##."}),kind="cabin"},
 {name="Trading court",desc="4 x 3 walled yard",tiles=rect(4,3),kind="yard"},
 -- Keep IDs 1–18 stable; append original single-storey layouts.
 {name="Glass garden cabin",desc="2 x 2 glazed cottage",tiles=rect(2,2),kind="cabin",windows=true},
 {name="Riverside workshop",desc="4 x 2 glazed craft hall",tiles=rect(4,2),kind="cabin",windows=true},
 {name="Longhouse",desc="5 x 2 glazed living hall",tiles=rect(5,2),kind="cabin",windows=true},
 {name="Courtyard lodge",desc="Horseshoe glazed lodge",tiles=shape({"####","#...","####"}),kind="cabin",windows=true},
 {name="Garden pavilion",desc="3 x 3 open deck",tiles=rect(3,3),kind="deck"},
 {name="Mountain overlook",desc="Wide stepped terrace",tiles=shape({"..##.","#####",".###."}),kind="deck"},
 {name="Twin camp courts",desc="Joined patio wings",tiles=shape({"##.##","#####","##.##"}),kind="deck"},
 {name="Harvest hall",desc="4 x 3 glazed production hall",tiles=rect(4,3),kind="cabin",windows=true},
 {name="Storage annexe",desc="3 x 2 enclosed utility hall",tiles=rect(3,2),kind="cabin"},
 {name="Market arcade",desc="Five-wide courtyard yard",tiles=shape({"#####","#.#.#","#####"}),kind="yard"},
 {name="Sanctuary",desc="Cross-shaped glazed hall",tiles=shape({".#.","###",".#."}),kind="cabin",windows=true},
 {name="Fort courtyard",desc="5 x 4 defensive yard",tiles=rect(5,4),kind="yard"}
}
local function key(x,y)return x..":"..y end
local function finite(x)return type(x)=="number" and x==x and math.abs(x)<1e7 end
function M.plan(index,material,origin,turn)
 local d=assert(M.designs[index]);local m=assert(M.materials[material])
 assert(finite(origin.X)and finite(origin.Y)and finite(origin.Z) and finite(turn))
 local tiles,rows={},{}
 if d.custom then
  local a=math.rad(turn);local cs,sn=math.cos(a),math.sin(a)
  for _,v in ipairs(d.custom)do
   rows[#rows+1]={kind=v.kind,id=m[v.kind],X=origin.X+cs*v.x-sn*v.y,Y=origin.Y+sn*v.x+cs*v.y,Z=origin.Z+v.z,Yaw=(turn+v.yaw)%360}
  end
  return rows
 end
 -- aim at the geometric centre of the footprint, not one corner.
 local maxx,maxy=0,0;for _,p in ipairs(d.tiles)do tiles[key(p[1],p[2])]=true;maxx=math.max(maxx,p[1]);maxy=math.max(maxy,p[2])end
 local a=math.rad(turn);local cs,sn=math.cos(a),math.sin(a)
 local function append(kind,x,y,z,relativeYaw)
  x=(x-maxx/2)*400;y=(y-maxy/2)*400
  local t={kind=kind,id=m[kind],X=origin.X+cs*x-sn*y,Y=origin.Y+sn*x+cs*y,Z=origin.Z+z,Yaw=(turn+relativeYaw)%360}
  rows[#rows+1]=t
 end
 for _,p in ipairs(d.tiles)do append("foundation",p[1],p[2],0,0)end
 if d.kind~="deck" then
  local entrance=false;local edgeIndex=0
  for _,p in ipairs(d.tiles)do
   local x,y=p[1],p[2]
   for _,edge in ipairs({{0,-1,0},{1,0,90},{0,1,180},{-1,0,270}})do
    local dx,dy,ry=table.unpack(edge)
    if not tiles[key(x+dx,y+dy)]then
     edgeIndex=edgeIndex+1
     local kind=not entrance and "door" or (d.windows and edgeIndex%2==0 and "window" or "wall");entrance=true
     append(kind,x+dx*.5,y+dy*.5,0,ry)
    end
   end
  end
  if d.kind=="cabin"then for _,p in ipairs(d.tiles)do append("roof",p[1],p[2],325,0)end end
 end
 assert(#rows>0 and #rows<=64)
 return rows
end
function M.count(index)return #M.plan(index,1,{X=0,Y=0,Z=0},0)end
-- Import original/authorized single-storey structures only. Text data, not
-- executable Lua and not a save file. Reject malformed or oversized plans.
function M.load(folder,log)
 local f=io.open(folder.."../BuilderPlans/Custom.tsv","rb");if not f then return 0 end
 local data=f:read(128*1024+1);f:close()
 if not data or #data>128*1024 then log("F6 BUILDER import rejected: size");return 0 end
 local pending=nil;local added=0;local ok=true
 local validKinds={foundation=true,wall=true,door=true,window=true,roof=true}
 local function append()
  if not pending or #pending.custom<1 or #pending.custom>64 then return false end
  local counts,used,foundation={},{},{}
  for _,v in ipairs(pending.custom)do
   local k=string.format("%s:%.1f:%.1f:%.1f",(v.kind=="door"or v.kind=="window")and "wall"or v.kind,v.x,v.y,v.z)
   if used[k]then return false end;used[k]=true
   counts[v.kind]=(counts[v.kind]or 0)+1
   if v.kind=="foundation"then if math.abs(v.z)>5 then return false end;foundation[#foundation+1]=v end
  end
  if #foundation==0 then return false end
  for _,v in ipairs(pending.custom)do
   if v.kind~="foundation"then
    if v.kind=="roof"and math.abs(v.z-325)>15 or v.kind~="roof"and math.abs(v.z)>15 then return false end
    local support=false
    for _,a in ipairs(foundation)do
     if (a.x-v.x)^2+(a.y-v.y)^2<(v.kind=="roof"and 20^2 or 220^2)then support=true;break end
    end
    if not support then return false end
   end
  end
  table.sort(pending.custom,function(a,b)local order={foundation=1,wall=2,door=2,window=2,roof=3};return order[a.kind]<order[b.kind] end)
  M.designs[#M.designs+1]=pending;added=added+1;pending=nil;return true
 end
 for line in data:gmatch("[^\r\n]+")do
  local a={};for field in line:gmatch("[^\t]+")do a[#a+1]=field end
  if a[1]=="PLAN"and #a==3 and not pending and added<12 and #a[2]<=48 and a[3]:match("^custom_[0-9][0-9]%.png$")then
   pending={name=a[2],desc="Imported single-storey plan",preview=a[3],custom={}}
  elseif a[1]=="PIECE"and #a==6 and pending and validKinds[a[2]]and #pending.custom<64 then
   local x,y,z,yaw=tonumber(a[3]),tonumber(a[4]),tonumber(a[5]),tonumber(a[6])
   if not finite(x)or not finite(y)or not finite(z)or not finite(yaw)or math.abs(x)>2400 or math.abs(y)>2400 or z< -10 or z>350 then ok=false;break end
   pending.custom[#pending.custom+1]={kind=a[2],x=x,y=y,z=z,yaw=yaw%360}
  elseif a[1]=="END"and #a==1 and pending then if not append()then ok=false;break end
  else ok=false;break end
 end
 if not ok or pending then for i=1,added do table.remove(M.designs)end;log("F6 BUILDER import rejected: invalid plan");return 0 end
 log("F6 BUILDER imported "..added.." custom plan(s)");return added
end
return M
