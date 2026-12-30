local M={}
local function finite(x) return x==x and math.abs(x)<1e6 end
function M.read(path)
 local f=assert(io.open(path,"rb")); local size=f:seek("end"); assert(size and size<=32*1024*1024,"payload too large"); f:seek("set",0); local d=f:read("*a");f:close()
 assert(#d>=12 and d:sub(1,4)=="BBG1","bad magic")
 local nv,ni,p=string.unpack("<I4I4",d,5)
 assert(nv>0 and nv<=100000 and ni>0 and ni<=300000 and ni%3==0 and #d==12+48*nv+4*ni,"invalid counts/length")
 local verts,indices={},{}
 for i=1,nv do
  local x,y,z,nx,ny,nz,u,v,tx,ty,tz,s
  x,y,z,nx,ny,nz,u,v,tx,ty,tz,s,p=string.unpack("<ffffffffffff",d,p)
  for _,a in ipairs({x,y,z,nx,ny,nz,u,v,tx,ty,tz,s}) do assert(finite(a),"nonfinite vertex") end
  assert(math.max(math.abs(x),math.abs(y),math.abs(z))<=250,"bounds")
  assert(math.abs(u)<=32 and math.abs(v)<=32 and math.abs(math.abs(s)-1)<0.01,"UV/tangent sign")
  local nl=nx*nx+ny*ny+nz*nz;local tl=tx*tx+ty*ty+tz*tz
  assert(nl>.5 and nl<1.5 and tl>.5 and tl<1.5,"normal/tangent length")
  verts[i]={position={X=x,Y=y,Z=z},normal={X=nx,Y=ny,Z=nz},uv={X=u,Y=v},tangent={TangentX={X=tx,Y=ty,Z=tz},bFlipTangentY=s<0}}
 end
 for i=1,ni do local j;j,p=string.unpack("<I4",d,p);assert(j<nv,"index outside vertex array");indices[i]=j+1 end
 return verts,indices
end
function M.sections(verts,indices,maxv,maxi)
 maxv,maxi=maxv or 1024,maxi or 6000
 assert(maxv>=3 and maxi>=3 and #indices%3==0)
 local result={};local map,section
 local function fresh() map={};section={vertices={},indices={},normals={},uv={},tangents={}};result[#result+1]=section end
 fresh()
 for i=1,#indices,3 do
  local extra=0;for j=i,i+2 do if not map[indices[j]] then extra=extra+1 end end
  if #section.vertices+extra>maxv or #section.indices+3>maxi then fresh() end
  for j=i,i+2 do
   local id=indices[j];local idx=map[id]
   if idx==nil then
    local v=assert(verts[id]);idx=#section.vertices;map[id]=idx
    section.vertices[idx+1]=v.position;section.normals[idx+1]=v.normal
    section.uv[idx+1]=v.uv;section.tangents[idx+1]=v.tangent
   end
   section.indices[#section.indices+1]=idx
  end
 end
 return result
end
-- Tool UV atlas has five verified non-overlapping material strips.
-- Preserve full mesh topology and split only section membership, not geometry.
function M.toolSections(verts,indices)
 local groups={metal={},enamel={},organic={}}
 local function group(v)
  local t=math.floor(v.uv.X*5)
  assert(t>=0 and t<=4,"invalid tool UV strip")
  return (t==0 or t==3) and "metal" or t==1 and "enamel" or "organic"
 end
 for i=1,#indices,3 do
  local g=group(verts[indices[i]])
  assert(group(verts[indices[i+1]])==g and group(verts[indices[i+2]])==g,"mixed triangle material")
  for j=i,i+2 do groups[g][#groups[g]+1]=indices[j] end
 end
 local result={}
 for _,g in ipairs({"metal","enamel","organic"}) do
  if #groups[g]>0 then
   for _,s in ipairs(M.sections(verts,groups[g])) do s.surface=g;result[#result+1]=s end
  end
 end
 return result
end
-- Imported UVs are not remapped: BBM1 stores one material class per triangle.
function M.importedSections(verts,indices,path)
 local f=assert(io.open(path,"rb"));local d=f:read("*a");f:close()
 assert(d:sub(1,4)=="BBM1" and #d>=8,"bad material map")
 local n=string.unpack("<I4",d,5)
 assert(n==#indices/3 and #d==8+n,"material map mismatch")
 local groups={{},{},{}}
 for t=1,n do
  local g=assert(groups[d:byte(8+t)+1],"invalid material class")
  for j=3*t-2,3*t do g[#g+1]=indices[j] end
 end
 local result={}
 for k,g in ipairs(groups) do
  if #g>0 then for _,s in ipairs(M.sections(verts,g)) do
   s.surface=({"metal","enamel","organic"})[k];result[#result+1]=s
  end end
 end
 return result
end
function M.sample()
 -- Visible tetrahedron near the club tip; not a texture or game asset.
 local a={{-7,-7,72},{7,-7,72},{0,7,72},{0,0,86}}
 local v={}; for i,p in ipairs(a) do v[i]={X=p[1],Y=p[2],Z=p[3]} end
 return {{vertices=v,indices={0,2,1,0,1,3,1,2,3,2,0,3},normals={},uv={},tangents={}}}
end
return M
