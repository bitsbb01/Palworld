-- Original, bounded platform blueprints. Coordinates are centimeters.
local M={}
M.designs={
 {name="Calibration tile",offsets={{1,0}},desc="One adjacent foundation"},
 {name="Small courtyard",offsets={{1,0},{0,1},{1,1}},desc="2 x 2 with anchor"},
 {name="Workshop platform",offsets={{1,0},{2,0},{0,1},{1,1},{2,1}},desc="3 x 2 with anchor"},
 {name="Walkway",offsets={{1,0},{2,0},{3,0}},desc="4 x 1 with anchor"},
 {name="L-shaped deck",offsets={{1,0},{2,0},{0,1},{0,2}},desc="5 foundations with anchor"}
}
M.allowed={wooden_foundation="Wood",stone_foundation="Stone",metal_foundation="Metal"}
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1e7 end
function M.plan(index,anchor,turn,spacing)
 local d=M.designs[index];assert(d,"unknown blueprint")
 assert(finite(anchor.X) and finite(anchor.Y) and finite(anchor.Z) and finite(anchor.Yaw),"invalid anchor")
 assert(turn==0 or turn==90 or turn==180 or turn==270,"invalid rotation")
 assert(spacing==400,"unverified grid")
 local theta=math.rad(anchor.Yaw+turn);local cs,sn=math.cos(theta),math.sin(theta)
 local rows={}
 for _,o in ipairs(d.offsets)do
  local x,y=o[1]*spacing,o[2]*spacing
  rows[#rows+1]={X=anchor.X+cs*x-sn*y,Y=anchor.Y+sn*x+cs*y,Z=anchor.Z,Yaw=anchor.Yaw+turn}
 end
 assert(#rows<=5);return rows
end
function M.near(a,b,xy,z)
 return (a.X-b.X)^2+(a.Y-b.Y)^2<=xy*xy and math.abs(a.Z-b.Z)<=z
end
function M.cost(material,count)
 if material=="Wood" then return tostring(count*2).." wood"
 elseif material=="Stone" then return tostring(count*3).." stone"
 elseif material=="Metal" then return tostring(count).." ingot + "..tostring(count*2).." stone" end
 return "Unknown"
end
return M
