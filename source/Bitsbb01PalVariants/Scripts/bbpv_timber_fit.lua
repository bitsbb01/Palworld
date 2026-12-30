-- Original timber kit. Native identity and local bounds must match before
-- a cosmetic geometry payload is fitted. No native build records are written.
local M={}
local function str(v,A)
 if type(v)=="string"then return v end
 local s=A.call(v,"ToString");return type(s)=="string"and s or nil
end
local axes={"X","Y","Z"}
local function number(x)return type(x)=="number"and x==x and math.abs(x)<2000 end
local aliases={FloorTriangle="FloorTryangle",WallTriangle="WallTryangle",WallTriangleReverse="WallTryangleReverse",SlopeRoofCorner="SlopedRoofCorner",SlopeRoofCornerReverse="SlopedRoofCornerReverse",TriangleStairsCorner="RoofCorner",Stairs="Stair",DoorBase="Doorbase"}
function M.match(mesh,owner,kit,A)
 if not kit or not kit.styles or not A.valid(mesh) or not A.valid(owner)then return end
 local path=A.name(mesh)
 local folder,stem,suf,asset=path:match("^StaticMesh /Game/Pal/Model/Prop/Architecture/Architecture_(Wood%a*)/SM_([%w_]+)_(Wood%a*)%.(SM_[%w_]+)$")
 if (folder~="Wood"and folder~="Wooden")or(suf~="Wood"and suf~="Wooden")or asset~="SM_"..stem.."_"..suf then return end
 local spec=kit.styles[aliases[stem]or stem];if not spec then return end
 local model=A.call(owner,"GetModel")
 if not A.valid(model)then return end
 local id=str(A.get(model,"BuildObjectId"),A)
 local mid=str(A.get(model,"MapObjectMasterDataId"),A)
 if not ((id and id:lower()==spec.row:lower())or(mid and mid:lower()==spec.row:lower()))then return end
 local b=A.call(mesh,"GetBounds");local o,e=A.get(b,"Origin"),A.get(b,"BoxExtent")
 local scale,shift={},{}
 for i,k in ipairs(axes)do
  local center,extent=A.get(o,k),A.get(e,k)
  if not number(center)or not number(extent)or extent<=1 then return nil,"native bounds unavailable" end
  local low,hi=spec.bounds[1][i],spec.bounds[2][i]
  local size=hi-low;local ratio=extent*2/size
  -- Only analogous envelopes; avoid fitting rotated or unrelated meshes.
  if size<=1 or ratio<.23 or ratio>2.1 or math.abs(center-(hi+low)/2)>math.max(60,size*.52)then return nil,"native envelope rejected"end
  scale[k]=ratio;shift[k]=center-ratio*(hi+low)/2
 end
 return spec,{scale=scale,shift=shift}
end
local function norm(v)
 local len=math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)
 assert(len>.00001 and len==len)
 return {X=v.X/len,Y=v.Y/len,Z=v.Z/len}
end
function M.fit(sections,t)
 local out={}
 for _,sec in ipairs(sections)do
  local q={};for k,v in pairs(sec)do q[k]=v end
  q.vertices={};q.normals={};q.tangents={}
  for i,v in ipairs(sec.vertices)do
   local p,n,u={}, {},{}
   local oldN=sec.normals[i];local oldT=sec.tangents[i].TangentX
   for _,k in ipairs(axes)do p[k]=v[k]*t.scale[k]+t.shift[k];n[k]=oldN[k]/t.scale[k];u[k]=oldT[k]*t.scale[k]end
   n=norm(n);local dot=u.X*n.X+u.Y*n.Y+u.Z*n.Z
   for _,k in ipairs(axes)do u[k]=u[k]-dot*n[k]end
   assert(math.abs(p.X)<=800 and math.abs(p.Y)<=800 and math.abs(p.Z)<=800)
   q.vertices[i]=p;q.normals[i]=n;q.tangents[i]={TangentX=norm(u),bFlipTangentY=sec.tangents[i].bFlipTangentY}
  end
  out[#out+1]=q
 end
 return out
end
return M
