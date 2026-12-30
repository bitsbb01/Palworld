-- Original faceted crystal prisms. Geometry is authored from mathematical
-- shapes, not extracted/reconstructed from any game mesh.
local G={}
local function v(x,y,z)return {X=x,Y=y,Z=z}end
local function add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local function sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
local function mul(a,s)return v(a.X*s,a.Y*s,a.Z*s)end
local function cross(a,b)return v(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X)end
local function unit(a)
 local l=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)
 if l<1e-8 then return v(0,0,1)end
 return mul(a,1/l)
end
local function finite(n)return type(n)=="number"and n==n and math.abs(n)<1e5 end
local function rng(seed)
 local s=math.floor(math.abs(seed or 1))%2147483647;if s==0 then s=1 end
 return function()s=s*48271%2147483647;return s/2147483647 end
end
local function section()return {vertices={},indices={},normals={},uv={},tangents={}}end
local function tri(s,a,b,c,ua,ub,uc)
 local n=unit(cross(sub(b,a),sub(c,a)));local t=unit(sub(b,a))
 for i,p in ipairs({a,b,c})do
  s.indices[#s.indices+1]=#s.vertices;s.vertices[#s.vertices+1]=p;s.normals[#s.normals+1]=n
  s.uv[#s.uv+1]=({ua,ub,uc})[i];s.tangents[#s.tangents+1]={TangentX=t,bFlipTangentY=false}
 end
end
local function crystal(s,p,h,r,yaw,leanX,leanY,sides,variant)
 -- Slightly asymmetric hexagonal body and pointed termination. Basis aligned
 -- to deliberate outward lean; normals are independently faceted.
 local axis=unit(v(leanX,leanY,1));local x=unit(cross(v(0,1,0),axis));local y=unit(cross(axis,x))
 local low,high={},{};local top=add(p,mul(axis,h));local shoulder=add(p,mul(axis,h*.73))
 for i=1,sides do
  local angle=yaw+(i-1)*2*math.pi/sides;local rr=r*(.89+.11*math.sin(i*1.9+variant))
  local radial=add(mul(x,math.cos(angle)*rr),mul(y,math.sin(angle)*rr))
  low[i]=add(p,mul(radial,.86));high[i]=add(shoulder,radial)
 end
 for i=1,sides do
  local j=i%sides+1
  -- Use one continuous vertical gradient and stagger U by facet.
  local u0=((i-1)%6)/6+.02;local u1=math.min(.98,u0+.12)
  local a,b,c,d={X=u0,Y=.98},{X=u1,Y=.98},{X=u1,Y=.28},{X=u0,Y=.28}
  tri(s,low[i],low[j],high[j],a,b,c);tri(s,low[i],high[j],high[i],a,c,d)
  tri(s,high[i],high[j],top,d,c,{X=(u0+u1)/2,Y=.02})
  tri(s,p,low[j],low[i],{X=.5,Y=.98},b,a)
 end
end
-- Original angular, irregular ore outcrops, with shortened, offset shoulders
-- and sloping tops. Not a copy of the underlying rock or a regular crystal.
local function nugget(s,p,h,r,yaw,leanX,leanY,sides,random)
 local axis=unit(v(leanX,leanY,1));local x=unit(cross(v(0,1,0),axis));local y=unit(cross(axis,x))
 local low,mid,top={},{},{}
 local peak=add(add(p,mul(axis,h)),mul(x,r*(random()-.5)*.50))
 for i=1,sides do
  local a=yaw+(i-1)*2*math.pi/sides+(random()-.5)*.18
  local radial=add(mul(x,math.cos(a)),mul(y,math.sin(a)))
  local rr=r*(.77+random()*.43)
  low[i]=add(p,mul(radial,rr*.76))
  mid[i]=add(add(p,mul(axis,h*(.38+random()*.22))),mul(radial,rr))
  top[i]=add(add(peak,mul(axis,h*(random()-.5)*.20)),mul(radial,rr*(.36+random()*.23)))
 end
 for i=1,sides do
  local j=i%sides+1
  local u=(i-1)/sides+.02;local w=math.min(.98,u+.12)
  local a,b={X=u,Y=.98},{X=w,Y=.98}
  local c,d={X=u,Y=.52},{X=w,Y=.52}
  local e,f={X=u,Y=.15},{X=w,Y=.15}
  tri(s,low[i],low[j],mid[j],a,b,d);tri(s,low[i],mid[j],mid[i],a,d,c)
  tri(s,mid[i],mid[j],top[j],c,d,f);tri(s,mid[i],top[j],top[i],c,f,e)
  tri(s,top[i],top[j],peak,e,f,{X=(u+w)*.5,Y=.02})
  tri(s,p,low[j],low[i],{X=.5,Y=.98},b,a)
 end
end
local function ore(s,o,e,kind,random,angle)
 local span=math.min(e.X,e.Y)
 local chunky=kind=="oreSteel" or kind=="oreCoal"
 local count=kind=="oreCoal" and 7 or 6
 for i=1,count do
  local theta=angle+(i-1)*2*math.pi/(count-1)+(random()-.5)*.45
  -- One tall deposit grows near the crown; other deposits emerge around
  -- the sides and lean out, leaving the original host rock visible.
  local spread=i==1 and .05 or (.24+random()*.28)
  local x=o.X+math.cos(theta)*e.X*spread
  local y=o.Y+math.sin(theta)*e.Y*spread
  local z=o.Z+e.Z*(i==1 and .12 or (-.04+random()*.24))
  local h=math.min(e.Z*(i==1 and 1.24 or (.93+random()*.31)),span*(chunky and 1.28 or 1.48),220)
  -- The crown must break the original bounding-box silhouette even if
  -- the host rock is unusually tall and narrow.
  if i==1 then h=math.max(h,math.min(e.Z*1.03,220))end
  local r=math.min(span*(chunky and (.26+random()*.13) or (.14+random()*.09)),h*(chunky and .78 or .34))
  local lean=i==1 and .12 or (.27+random()*.23)
  if chunky then
   nugget(s,v(x,y,z),h,r,theta,math.cos(theta)*lean,math.sin(theta)*lean,5,random)
  else
   crystal(s,v(x,y,z),h,r,theta,math.cos(theta)*lean,math.sin(theta)*lean,kind=="oreQuartz" and 6 or 5,i)
  end
 end
end
function G.make(bounds,kind,seed)
 local o,e=bounds.origin,bounds.extent
 for _,k in ipairs({"X","Y","Z"})do assert(finite(o[k])and finite(e[k])and e[k]>=2 and e[k]<=1800,"invalid mesh bounds")end
 local random=rng(seed);local s=section();local angle=random()*2*math.pi
 if kind:match("^ore")then
  ore(s,o,e,kind,random,angle)
  assert(#s.vertices>0 and #s.vertices<=1000 and #s.indices==#s.vertices)
  return s
 end
 local clusters
 local count=kind=="wildL"and 6 or kind=="wildM"and 5 or kind=="wildS"and 3 or 4
 if kind=="mineII" then
  -- Three modest deposit groups inside the large platform, rather than
  -- covering walkable space with a single huge crystal.
  clusters={{-.40,.22,3},{.34,.18,3},{.02,-.30,3}}
 else clusters={{0,0,count}} end
 for _,group in ipairs(clusters)do
  local span=math.min(e.X,e.Y)
  local cap=kind=="mineII"and math.min(span*.33,e.Z*1.35,150)or math.min(e.Z*1.70,span*1.55,190)
  local rootZ=kind=="mineII"and(o.Z+e.Z*.06)or(o.Z+e.Z*.15)
  for i=1,group[3]do
   local theta=angle+(i-1)*2*math.pi/group[3]+(random()-.5)*.45
   local spread=i==1 and .08 or (.20+random()*.27)
   local div=kind=="mineII"and .40 or 1
   local px=o.X+e.X*(group[1]+math.cos(theta)*spread*div)
   local py=o.Y+e.Y*(group[2]+math.sin(theta)*spread*div)
   local pz=rootZ+(random()-.5)*math.min(e.Z*.24,14)
   local height=cap*(i==1 and 1.10 or(.62+random()*.37))
   local radius=math.min(height*(.15+random()*.08),span*(kind=="mineII"and .085 or .19))
   crystal(s,v(px,py,pz),height,radius,theta+random()*.6,math.cos(theta)*(.10+random()*.23),math.sin(theta)*(.10+random()*.23),6,i)
  end
 end
 assert(#s.vertices>0 and #s.vertices<=1000 and #s.indices==#s.vertices)
 return s
end
return G
