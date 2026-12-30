"""Original schematic previews; no game images or mesh files."""
from pathlib import Path
import math, struct, zlib
def render(rows, out, width=580, height=266):
    W,H=width,height
    data=bytearray([15,27,39]*(W*H))
    def dot(x,y,color):
        if 0<=x<W and 0<=y<H:
            p=(y*W+x)*3;data[p:p+3]=bytes(color)
    def line(a,b,color):
        x,y=a;u,v=b;n=max(1,abs(u-x),abs(v-y))
        for i in range(n+1):dot(round(x+(u-x)*i/n),round(y+(v-y)*i/n),color)
    def poly(pts,fill,edge):
        for y in range(max(0,min(p[1] for p in pts)),min(H,max(p[1] for p in pts)+1)):
            xs=[]
            for a,b in zip(pts,pts[1:]+pts[:1]):
                if min(a[1],b[1])<=y<max(a[1],b[1]):
                    xs.append(a[0]+(b[0]-a[0])*(y-a[1])/(b[1]-a[1]))
            xs.sort()
            for i in range(0,len(xs)-1,2):
                for x in range(max(0,math.ceil(xs[i])),min(W,math.floor(xs[i+1])+1)):dot(x,y,fill)
        for a,b in zip(pts,pts[1:]+pts[:1]): line(a,b,edge)
    def iso(x,y,z):return (0.866*(x-y),.40*(x+y)-.82*z)
    polys=[]
    for r in rows:
        k,x,y,z,angle=r; a=math.radians(angle);c,s=math.cos(a),math.sin(a)
        def coords(xx,yy,zz):return (x+c*xx-s*yy,y+s*xx+c*yy,z+zz)
        if k in ('wall','door','window'):
            if k=='door':
                shapes=[[(-200,0,0),(-55,0,0),(-55,0,325),(-200,0,325)],[(55,0,0),(200,0,0),(200,0,325),(55,0,325)],[(-55,0,230),(55,0,230),(55,0,325),(-55,0,325)]]
            elif k=='window':
                shapes=[[(-200,0,0),(-130,0,0),(-130,0,325),(-200,0,325)],[(130,0,0),(200,0,0),(200,0,325),(130,0,325)],[(-130,0,0),(130,0,0),(130,0,93),(-130,0,93)],[(-130,0,260),(130,0,260),(130,0,325),(-130,0,325)], [(-4,0,93),(4,0,93),(4,0,260),(-4,0,260)]]
            else:shapes=[[(-200,0,0),(200,0,0),(200,0,325),(-200,0,325)]]
            fill=(45,99,112) if k=='wall' else (51,128,128) if k=='door' else (58,139,161)
        else:
            shapes=[[(-200,-200,0),(200,-200,0),(200,200,0),(-200,200,0)]]
            fill=(43,73,87) if k=='foundation' else (40,125,131)
        for p in shapes:
            xyz=[coords(*pos) for pos in p]
            polys.append((sum(q[0]+q[1]+q[2]*.3 for q in xyz)/len(xyz),[iso(*q) for q in xyz],fill))
    allp=[p for _,ps,_ in polys for p in ps];lo=[min(p[i] for p in allp) for i in (0,1)];hi=[max(p[i] for p in allp) for i in (0,1)]
    scale=min((W-66)/max(hi[0]-lo[0],1),(H-38)/max(hi[1]-lo[1],1))
    def fit(p):return (round(W/2+(p[0]-(hi[0]+lo[0])/2)*scale),round(H/2+(p[1]-(hi[1]+lo[1])/2)*scale))
    for y in range(14,H,24):
        for x in range(14,W,24):dot(x,y,(29,49,61))
    for _,p,fill in sorted(polys,key=lambda p:p[0]):poly([fit(q) for q in p],fill,(100,219,202))
    def chunk(t,p):return struct.pack('>I',len(p))+t+p+struct.pack('>I',zlib.crc32(t+p)&0xffffffff)
    scan=b''.join(b'\0'+data[y*W*3:(y+1)*W*3] for y in range(H))
    Path(out).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',W,H,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(scan,9))+chunk(b'IEND',b''))
