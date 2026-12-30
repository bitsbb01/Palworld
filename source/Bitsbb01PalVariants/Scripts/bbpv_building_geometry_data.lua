-- BBA1: standalone static building mesh payload. No mesh collision or save edits.
local M={}
local function finite(x,lim) return x==x and math.abs(x)<=lim end
function M.read(path)
 local f=assert(io.open(path,"rb"));local size=f:seek("end");if not size or size>32*1024*1024 or size<20 then f:close();error("invalid building geometry size") end
 f:seek("set",0);local d=f:read("a");f:close()
 assert(#d==size and d:sub(1,4)=="BBA1","invalid building magic")
 local nv,ni,nu,nm,p=string.unpack("<I4I4I4I4",d,5)
 assert(nv>0 and nv<=100000 and ni>0 and ni<=300000 and ni%3==0 and nu>=1 and nu<=4 and nm>=1 and nm<=32,"invalid building counts")
 assert(#d==20+72*nv+4*ni+ni/3,"building payload length")
 local vs,ix,slots={},{},{}
 for i=1,nv do
  local x,y,z,nx,ny,nz,tx,ty,tz,sign,u0,v0,u1,v1,u2,v2,u3,v3
  x,y,z,nx,ny,nz,tx,ty,tz,sign,u0,v0,u1,v1,u2,v2,u3,v3,p=string.unpack("<ffffffffffffffffff",d,p)
  assert(finite(x,800) and finite(y,800) and finite(z,800),"building bounds")
  for _,a in ipairs({nx,ny,nz,tx,ty,tz}) do assert(finite(a,1.01),"building normal/tangent")end
  assert(math.abs(nx*nx+ny*ny+nz*nz-1)<.05 and math.abs(tx*tx+ty*ty+tz*tz-1)<.05 and math.abs(nx*tx+ny*ty+nz*tz)<.02,"building tangent basis")
  assert(sign==1 or sign==-1,"invalid tangent sign")
  for _,a in ipairs({u0,v0,u1,v1,u2,v2,u3,v3}) do assert(finite(a,32),"building uv bounds")end
  vs[i]={position={X=x,Y=y,Z=z},normal={X=nx,Y=ny,Z=nz},tangent={TangentX={X=tx,Y=ty,Z=tz},bFlipTangentY=sign<0},uv={{X=u0,Y=v0},{X=u1,Y=v1},{X=u2,Y=v2},{X=u3,Y=v3}}}
 end
 for i=1,ni do local j;j,p=string.unpack("<I4",d,p);assert(j<nv,"building index outside vertex array");ix[i]=j+1 end
 for i=1,ni/3 do local j;j,p=string.unpack("<I1",d,p);assert(j<nm,"building material slot invalid");slots[i]=j+1 end
 assert(p==#d+1)
 return {vertices=vs,indices=ix,slots=slots,uvcount=nu,materialcount=nm}
end
-- Per-section batching respects the confirmed procedural mesh argument caps.
function M.sections(model,maxv,maxi)
 maxv,maxi=maxv or 1024,maxi or 6000
 assert(maxv>=3 and maxi>=3 and maxv<=1024 and maxi<=6000)
 local groups={}
 for i=1,model.materialcount do groups[i]={} end
 for i=1,#model.slots do
  local g=groups[model.slots[i]]
  for j=3*i-2,3*i do g[#g+1]=model.indices[j] end
 end
 local sections={}
 for slot,g in ipairs(groups)do
  local map,s
  local function fresh()
   s={vertices={},indices={},normals={},tangents={},uv={},uv1={},uv2={},uv3={},surface=tostring(slot-1),slot=slot-1}
   map={};sections[#sections+1]=s
  end
  for i=1,#g,3 do
   if not s then fresh() end
   local extra=0;for j=i,i+2 do if map[g[j]]==nil then extra=extra+1 end end
   if #s.vertices+extra>maxv or #s.indices+3>maxi then fresh() end
   for j=i,i+2 do
    local id=g[j];local idx=map[id]
    if idx==nil then
     local v=model.vertices[id];idx=#s.vertices;map[id]=idx
     s.vertices[idx+1]=v.position;s.normals[idx+1]=v.normal;s.tangents[idx+1]=v.tangent;s.uv[idx+1]=v.uv[1]
     if model.uvcount>=2 then s.uv1[idx+1]=v.uv[2]end
     if model.uvcount>=3 then s.uv2[idx+1]=v.uv[3]end
     if model.uvcount>=4 then s.uv3[idx+1]=v.uv[4]end
    end
    s.indices[#s.indices+1]=idx
   end
  end
 end
 return sections
end
return M
