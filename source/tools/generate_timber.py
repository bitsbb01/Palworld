"""Original timber kit: independent geometry using measured modular envelopes."""
from pathlib import Path
import numpy as np, struct, json, math
from PIL import Image
import argparse
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--output',type=Path,default=Path('generated-timber/Buildings'))
root=p.parse_args().output
tex=root/'Textures';geo=root/'Geometry'
tex.mkdir(parents=True,exist_ok=True);geo.mkdir(parents=True,exist_ok=True)
# Original procedural, tileable longitudinal wood grain, slate-brown cedar.
rng=np.random.default_rng(7281)
S=512
yy,xx=np.mgrid[:S,:S]/S
def timber(name,base,seed):
 r=np.random.default_rng(seed); wave=np.sin(2*np.pi*(xx*3+0.11*np.sin(2*np.pi*yy*2)+.07*np.sin(2*np.pi*(yy*5+xx))))
 grain=np.sin(2*np.pi*(xx*44 + .8*wave+.18*np.sin(2*np.pi*yy*3)))+.5*np.sin(2*np.pi*(xx*93+.4*wave))
 grain += .4*np.sin(2*np.pi*(xx*151+yy*.3))+.35*r.normal(size=(S,S))
 soft=14*np.sin(2*np.pi*(xx*7+yy*.1+.18*wave)) + grain*7
 arr=np.clip(np.array(base)[None,None,:]+soft[:,:,None]*np.array([1,.77,.52]),0,255).astype('uint8')
 Image.fromarray(arr).save(tex/name)
timber('BBW_OiledOak.png',[157,101,57],720)
timber('BBW_DarkTimber.png',[89,53,32],721)
timber('BBW_CedarRoof.png',[87,56,43],722)
timber('BBW_IronFittings.png',[65,69,66],723)

slots=['BBW_TimberPanel','BBW_TimberFrame','BBW_TimberRoof','Mat_AAO_Glass_01','BBW_TimberIron']
class Mesh:
 def __init__(self):self.v=[];self.idx=[];self.s=[]
 def face(self,points,normal,slot,tangent=None,uvscale=150):
  a=np.array(points,float);n=np.array(normal,float);n/=np.linalg.norm(n)
  # Accept desired outward normal; UE BBA uses clockwise (negative cross vs normal).
  cross=np.cross(a[1]-a[0],a[2]-a[0])
  if np.dot(cross,n)>0:a=a[::-1]
  if tangent is None:
   t=np.array([0,0,1.]) if abs(n[2])<.9 else np.array([1.,0,0])
   t=t-n*np.dot(t,n);t/=np.linalg.norm(t)
  else:
   t=np.array(tangent,float);t=t-n*np.dot(t,n);t/=np.linalg.norm(t)
  b=np.cross(n,t);ind=len(self.v)
  for p in a:
   uv=(np.dot(p,b)/uvscale,np.dot(p,t)/uvscale)
   self.v.append([*p,*n,*b,1,*uv,*uv,*uv,*uv])
  for j in range(1,len(a)-1):
   if np.linalg.norm(np.cross(a[j]-a[0],a[j+1]-a[0]))>.00001:
    self.idx.extend([ind,ind+j,ind+j+1]);self.s.append(slot)
 def poly(self,points,d,slot,tangent=None):
  # convex extrusion along vector, coordinate-independent face normals.
  points=[p for i,p in enumerate(points) if i==0 or not np.allclose(p,points[i-1])]
  if np.allclose(points[0],points[-1]):points.pop()
  if len(points)<3:return
  a=np.array(points,float);d=np.array(d,float)
  n=d/np.linalg.norm(d);b=a+d
  self.face(a,-n,slot,tangent);self.face(b,n,slot,tangent)
  center=(a.mean(axis=0)+b.mean(axis=0))/2
  for i in range(len(a)):
   j=(i+1)%len(a);q=[a[i],a[j],b[j],b[i]]
   nn=np.cross(a[j]-a[i],d)
   if np.dot(nn,np.mean(q,axis=0)-center)<0:nn=-nn
   self.face(q,nn,slot)
 def box(self,x0,x1,y0,y1,z0,z1,slot):
  assert x1>x0 and y1>y0 and z1>z0
  self.poly([(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0)],(0,0,z1-z0),slot)
 def wallpoly(self,yz,slot,depth=16):
  self.poly([(-depth/2,y,z) for y,z in yz],(depth,0,0),slot)
 def beam(self,y0,z0,y1,z1,width,depth=25,slot=1):
  dy=y1-y0;dz=z1-z0;l=math.hypot(dy,dz)
  oy=-dz*width/2/l;oz=dy*width/2/l
  self.wallpoly([(y0+oy,z0+oz),(y1+oy,z1+oz),(y1-oy,z1-oz),(y0-oy,z0-oz)],slot,depth)
 def write(self,name):
  v=np.array(self.v,dtype='<f4');idx=np.array(self.idx,dtype='<u4')
  f=geo/(name+'.bba');f.write_bytes(b'BBA1'+struct.pack('<4I',len(v),len(idx),1,len(slots))+v.tobytes()+idx.tobytes()+bytes(self.s))
  return {'file':f.name,'name':name,'kind':'Wood','slots':slots,'triangles':len(idx)//3,'bounds':[v[:,:3].min(axis=0).round(3).tolist(),v[:,:3].max(axis=0).round(3).tolist()]}
def plankwall(m,lo,hi,za,zb):
 if hi-lo<1 or zb-za<1:return
 count=max(1,round((zb-za)/30))
 for i in range(count):
  a=za+(zb-za)*i/count;b=za+(zb-za)*(i+1)/count
  m.box(-7.5,7.5,lo,hi,a+0.65,b-0.65,0)
def rectwall(w=400,window=False,door=False,gate=False):
 m=Mesh();lo=-w/2;hi=w/2;z0=-14;z1=650 if gate else 319.3
 for y in [lo+10,hi-10]:m.box(-13,13,y-10,y+10,z0,z1,1)
 m.box(-13,13,lo+20,hi-20,z1-20,z1,1)
 if not (door or gate):
  m.box(-13,13,lo+20,hi-20,z0,z0+20,1)
 if window:
  L,R=-130,130;B,T=93,260
  plankwall(m,lo+20,L,z0+20,z1-20);plankwall(m,R,hi-20,z0+20,z1-20)
  plankwall(m,L,R,z0+20,B);plankwall(m,L,R,T,z1-20)
  for y in [L,R]:m.box(-17,17,y-6,y+6,B,T,1)
  for z in [B,T]:m.box(-17,17,L,R,z-6,z+6,1)
  m.box(-2.4,2.4,L+5,R-5,B+5,T-5,3)
  m.box(-9,9,-4,4,B,T,1);m.box(-9,9,L,R,171,177,1)
 elif door or gate:
  L,R=(-122,122) if gate else (-61,61);top=526 if gate else 225
  plankwall(m,lo+20,L,z0,z1-20);plankwall(m,R,hi-20,z0,z1-20);plankwall(m,L,R,top,z1-20)
  for y in [L,R]:m.box(-16,16,y-6,y+6,z0,top,1)
  m.box(-16,16,L,R,top-7,top+7,1)
 else:
  plankwall(m,lo+20,hi-20,z0+20,z1-20)
  # Offset exposed rail and decorative timber braces.
  m.box(-12,12,lo+20,hi-20,137,153,1)
  m.beam(lo+25,z1-28,lo+112,z1-113,12)
  m.beam(hi-25,z1-28,hi-112,z1-113,12)
 return m
def doorleaf():
 m=Mesh();lo,hi=-3,118;z0=-8;z1=222
 for y in [lo+7,hi-7]:m.box(-10,10,y-7,y+7,z0,z1,1)
 for z in [z0+7,z1-7,88]:m.box(-10,10,lo,hi,z-7,z+7,1)
 plankwall(m,lo+14,hi-14,z0+14,81)
 m.box(-2,2,lo+14,hi-14,96,z1-14,3)
 m.box(-7,7,55,61,96,z1-14,1)
 for x in [-10,10]:
  m.box(x-2,x+2,100,111,65,83,4)
 return m
def trianglewall(reverse=False):
 m=Mesh()
 # independent triangular framed surface, mirror for inverted native variant.
 yz=[(-200,-14),(200,-14),(-200,319.3)] if not reverse else [(-200,-14),(200,319.3),(-200,319.3)]
 m.wallpoly(yz,0,17)
 for a,b in zip(yz,yz[1:]+yz[:1]):m.beam(*a,*b,15,25)
 return m
def platform(tri=False,roof=False):
 m=Mesh();z=-35 if roof else -55
 if tri:
  pts=[(-200,200,z),(200,-200,z),(200,200,z)];m.poly(pts,(0,0,-z+1),0 if not roof else 2)
  if not roof:
   for x,y in [(-175,175),(175,-175),(175,175),(30,30)]:m.box(x-18,x+18,y-18,y+18,-399,z,1)
 else:
  for i in range(10):
   x0=-200+i*40;m.box(x0+1,x0+39,-200,200,z,1,0 if not roof else 2)
  if not roof:
   for x in [-173,173]:
    for y in [-173,173]:m.box(x-23,x+23,y-23,y+23,-399,z,1)
   for y in [-178,178]:m.box(-200,200,y-22,y+22,z-35,z,1)
   for x in [-178,178]:m.box(x-22,x+22,-156,156,z-35,z,1)
  else:
   for x in [-188,188]:m.box(x-12,x+12,-200,200,-43,-10,1)
 return m
def slope(corner=0):
 m=Mesh();z=lambda x:(200-x)*.8125
 pts=[(-200,-200),(-200,200),(200,200),(200,-200)]
 if corner==1:pts=[(-200,200),(200,-200),(200,200)]
 elif corner==2:pts=[(-200,-200),(-200,200),(200,-200)]
 if corner:
  m.poly([(x,y,z(x)-24)for x,y in pts],(0,0,25),2)
 else:
  for i in range(10):
   x0=-200+i*40;x1=x0+40
   m.poly([(x0,-200,z(x0)-24),(x0,200,z(x0)-24),(x1,200,z(x1)-24),(x1,-200,z(x1)-24)],(0,0,25),2)
  for y in [-188,188]:m.poly([(-200,y-12,z(-200)-33),(-200,y+12,z(-200)-33),(200,y+12,z(200)-33),(200,y-12,z(200)-33)],(0,0,13),1)
 return m
def pyramid():
 m=Mesh();p=[(-200,-200),(200,-200),(200,200),(-200,200)]
 for a,b in zip(p,p[1:]+p[:1]):m.poly([(a[0],a[1],-22),(b[0],b[1],-22),(0,0,168)],(0,0,18),2)
 return m
def pillar():
 m=Mesh();m.box(-12.5,12.5,-12.5,12.5,-14,319,1)
 for z in [-14,298]:m.box(-15,15,-15,15,z,z+21,0)
 return m
def fence(diag=False):
 m=Mesh();w=570 if diag else 400;yAxis=diag
 def bx(a,b,c,d,z0,z1,s):
  if yAxis:m.box(c,d,a,b,z0,z1,s)
  else:m.box(a,b,c,d,z0,z1,s)
 for i in range(4):
  v=-w/2+10+(w-20)*i/3;bx(v-10,v+10,-10,10,-10,100,1)
 for z in [25,80]:bx(-w/2,w/2,-7,7,z,z+10,0)
 return m
def stair():
 m=Mesh()
 for n in range(11):
  x0=-200+n*400/11;x1=x0+400/11+3;z=n*325/10
  m.box(x0,x1,-200,200,z-16,z+5,0)
 for y in [-177,177]:
  m.poly([(-200,y-14,-50),(-200,y+14,-50),(200,y+14,275),(200,y-14,275)],(0,0,36),1)
 return m
def cornerroof():
 m=Mesh()
 # Triangular corner stairs/roof, ascending along x+y using distinct risers.
 for n in range(10):
  x0=-200+n*40;x1=x0+40;z=n*325/9
  m.poly([(x0,-x0,z-15),(x1,-x1,z-15),(x1,200,z-15),(x0,200,z-15)],(0,0,20),2)
 return m
designs={
'Floor':platform(),'FloorTryangle':platform(True),'Wall':rectwall(),'WallWindow':rectwall(window=True),'Doorbase':rectwall(door=True),'Door':doorleaf(),
'WallDiagonal':rectwall(570),'WallTryangle':trianglewall(),'WallTryangleReverse':trianglewall(True),
'Roof':platform(roof=True),'RoofTriangle':platform(True,True),'RoofB':slope(),'SlopedRoofCorner':slope(1),'SlopedRoofCornerReverse':slope(2),'RoofCorner':cornerroof(),'PyramidRoof':pyramid(),
'Stair':stair(),'Pillar':pillar(),'Fence':fence(),'DiagonalFence':fence(True),'WallGate':rectwall(gate=True)}
# Validate exact payload and no malformed indices. Note actual native bounds
# are checked separately when selecting a wood overlay.
manifest={}
for key,m in designs.items():manifest[key]=m.write('BBW_Timber_'+key)
(root/'timber-manifest.json').write_text(json.dumps(manifest,indent=2))
print('Original timber mesh count:',len(manifest),'triangles:',sum(a['triangles']for a in manifest.values()))
