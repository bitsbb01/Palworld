from PIL import Image,ImageDraw,ImageFont
import numpy as np, math,pathlib
from PIL.ImageColor import getrgb
out=pathlib.Path('rock065/Bitsbb01PalVariants/Textures/SphereShell')
# Existing tier hues retained; unique panel silhouettes and medallion motifs.
specs={
 'Default':('#86703d','#e9c982','#fff0bd','rings'),
 'Normal':('#13549a','#59b7ff','#dceeff','shield'),
 'Mega':('#16694c','#67e9a3','#eaffcf','leaf'),
 'Giga':('#a17a15','#ffe257','#fff7bf','sun'),
 'Hyper':('#9c2529','#ff7252','#ffe1ab','bolt'),
 'Ultra':('#8e1b77','#ee65cd','#ffe1f6','diamond'),
 'Legendary':('#47247e','#a27cff','#f4cfff','crown'),
 'Ultimate':('#0c5968','#55e6f7','#d4fff5','hex'),
 'Exotic':('#9f481c','#ffaf54','#fff5ad','spiral'),
 'Sol':('#ac3d0e','#ff921c','#fff2a1','flare'),
 'Ancient':('#537581','#c2eff0','#f8ffff','rune')
}
def poly(cx,cy,r,n,phase=-math.pi/2):
 return [(cx+r*math.cos(phase+2*math.pi*i/n),cy+r*math.sin(phase+2*math.pi*i/n)) for i in range(n)]
def tile(name,base,trim,hi,motif):
 n=256;y,x=np.mgrid[0:n,0:n];r=np.random.default_rng(4063)
 rgb=np.array(getrgb(base)); color=np.array(getrgb(trim))
 # brushed enamel with low-frequency tileable highlights
 glow=(.25+.12*np.cos(2*np.pi*(x+.22*y)/n)+.13*np.cos(2*np.pi*(y-n/4)/n))[:,:,None]
 brush=(2.0*np.sin(2*np.pi*y/4)+r.normal(0,1.9,(n,n)))[:,:,None]
 arr=np.clip(rgb+(color-rgb)*glow+brush,0,255).astype('uint8')
 im=Image.fromarray(arr);d=ImageDraw.Draw(im);dark=tuple(int(c*.38) for c in rgb);T=getrgb(trim);H=getrgb(hi)
 # double-edged inset panels; 4 repeats across sphere map
 d.rounded_rectangle((6,6,249,249),radius=22,outline=dark,width=9)
 d.rounded_rectangle((12,12,243,243),radius=18,outline=T,width=5)
 d.rounded_rectangle((20,20,235,235),radius=14,outline=dark,width=2)
 for cx,cy in [(29,29),(227,29),(29,227),(227,227)]:
  d.ellipse((cx-8,cy-8,cx+8,cy+8),fill=dark,outline=T,width=2)
  d.ellipse((cx-3,cy-4,cx+2,cy+1),fill=H)
 # dark center set into machined panel
 d.ellipse((55,55,201,201),fill=dark,outline=T,width=7)
 d.ellipse((66,66,190,190),outline=H,width=3)
 def line(pts,w=8):d.line(pts,fill=H,width=w,joint='curve')
 def shape(pts):d.polygon(pts,fill=T,outline=H,width=3)
 c=128
 if motif=='rings':
  for rr in [15,33,48]:d.ellipse((c-rr,c-rr,c+rr,c+rr),outline=T,width=6)
 elif motif=='shield':
  shape([(c-37,86),(c+37,86),(c+31,139),(c,172),(c-31,139)])
  line([(c,99),(c,149)],5);line([(107,122),(149,122)],5)
 elif motif=='leaf':
  shape([(c,79),(166,113),(155,152),(c,176),(94,145),(92,113)])
  line([(c,163),(c,94)],6);line([(103,118),(c,140),(153,111)],5)
 elif motif in ('sun','flare'):
  shape(poly(c,c,23,12)); rays=12 if motif=='sun' else 8
  for i in range(rays):
   a=2*math.pi*i/rays;rr=34;rr2=49
   line([(c+rr*math.cos(a),c+rr*math.sin(a)),(c+rr2*math.cos(a),c+rr2*math.sin(a))],7 if motif=='sun' else 10)
  if motif=='flare':d.ellipse((c-13,c-13,c+13,c+13),fill=H)
 elif motif=='bolt':
  shape([(145,79),(100,131),(126,131),(110,177),(160,119),(136,119)])
 elif motif=='diamond':
  shape(poly(c,c,49,4));d.polygon(poly(c,c,25,4),fill=dark,outline=H,width=3)
 elif motif=='crown':
  shape([(85,105),(105,130),(128,88),(151,130),(171,105),(160,160),(96,160)])
  d.rectangle((99,164,157,170),fill=H)
 elif motif=='hex':
  d.polygon(poly(c,c,48,6),outline=H,width=7)
  shape(poly(c,c,27,6));line([(c,79),(c,102)],4)
 elif motif=='spiral':
  pts=[]
  for j in range(140):
   a=2.25*2*math.pi*j/139;rr=5+43*j/139
   pts.append((c+rr*math.cos(a),c+rr*math.sin(a)))
  line(pts,8)
 else:
  line([(100,172),(100,88),(155,88),(155,132),(100,132),(155,172)],8)
  line([(120,105),(136,115)],6)
 return im
for name,(base,trim,hi,motif) in specs.items():
 im=tile(name,base,trim,hi,motif)
 full=Image.new('RGB',(512,512))
 for yy in (0,256):
  for xx in (0,256):full.paste(im,(xx,yy))
 full.save(out/(name+'.png'),optimize=True)
# A design swatch only, not an in-game rendering.
p=Image.new('RGB',(840,440),'#101c29');d=ImageDraw.Draw(p)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',16)
for i,name in enumerate(specs):
 xx=10+i%6*138;yy=12+i//6*215
 a=Image.open(out/(name+'.png')).resize((122,122))
 p.paste(a,(xx,yy));d.text((xx+4,yy+134),name,font=font,fill='#ffffff')
p.save('rock065/Documentation/Sphere-shell-designs.png')
