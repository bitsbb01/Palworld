-- Original blueprint screen-projection geometry; no UE calls or game meshes.
-- Coordinates use the existing catalogue convention, not native geometry.
local M={}
local function world(row,x,y,z)
 local a=math.rad(row.Yaw);local c,s=math.cos(a),math.sin(a)
 return {X=row.X+c*x-s*y,Y=row.Y+s*x+c*y,Z=row.Z+z}
end
local function pointKey(p)
 return string.format("%.1f:%.1f:%.1f",p.X,p.Y,p.Z)
end
function M.pointKey(p)return pointKey(p)end
function M.segments(rows,limit)
 limit=math.max(1,math.min(256,limit or 256))
 local core,details,seen={}, {},{}
 local function segment(r,a,b,priority)
  local p=world(r,table.unpack(a));local q=world(r,table.unpack(b))
  local k,l=pointKey(p),pointKey(q);if k>l then k,l=l,k end
  if k==l then return end
  local id=k.."|"..l
  if not seen[id]then
   local list=priority and core or details
   local seg={a=p,b=q,kind=r.kind,detail=not priority}
   seen[id]=seg;list[#list+1]=seg
  end
 end
 local function loop(r,points,priority)
  for i=1,#points do segment(r,points[i],points[i%#points+1],priority)end
 end
 for _,r in ipairs(rows)do
  if r.kind=="wall" or r.kind=="door" or r.kind=="window" then
   loop(r,{{-200,0,0},{200,0,0},{200,0,325},{-200,0,325}},true)
   if r.kind=="door"then
    -- Door opening emphasized with three lines.
    segment(r,{-60,0,0},{-60,0,230},true)
    segment(r,{-60,0,230},{60,0,230},true)
    segment(r,{60,0,230},{60,0,0},true)
   elseif r.kind=="window"then
    -- Window opening plus cross-bar like a glazing schematic.
    loop(r,{{-130,0,93},{130,0,93},{130,0,260},{-130,0,260}},true)
    segment(r,{-130,0,176},{130,0,176},false)
    segment(r,{0,0,93},{0,0,260},false)
   end
  else
   local top={{-200,-200,0},{200,-200,0},{200,200,0},{-200,200,0}}
   loop(r,top,true)
   -- Shallow thickness outline, lower-priority so a big plan still gets
   -- its full primary footprint. Original schematic; not a mesh replica.
   local z=r.kind=="foundation"and -40 or -15
   local bottom={{-200,-200,z},{200,-200,z},{200,200,z},{-200,200,z}}
   loop(r,bottom,false)
   for i=1,4 do segment(r,top[i],bottom[i],false)end
  end
 end
 local result={}
 for _,q in ipairs({core,details})do
  for _,s in ipairs(q)do
   if #result>=limit then return result,#core+#details end
   result[#result+1]=s
  end
 end
 return result,#core+#details
end
return M
