# Original procedural rendered inventory art; no source game icons used.
import pathlib, json, math
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from PIL.ImageColor import getrgb
root=pathlib.Path(__file__).resolve().parents[1]
folder=root/'PalSchema/mods/Bitsbb01SphereIcons'
specs={
 'Normal':('PalSphere','#13549a','#59b7ff','#dceeff'),
 'Mega':('PalSphere_Mega','#16694c','#67e9a3','#eaffcf'),
 'Giga':('PalSphere_Giga','#a17a15','#ffe257','#fff7bf'),
 'Hyper':('PalSphere_Tera','#9c2529','#ff7252','#ffe1ab'),
 'Ultra':('PalSphere_Master','#8e1b77','#ee65cd','#ffe1f6'),
 'Legendary':('PalSphere_Legend','#47247e','#a27cff','#f4cfff'),
 'Ultimate':('PalSphere_Ultimate','#0c5968','#55e6f7','#d4fff5'),
 'Exotic':('PalSphere_Exotic','#9f481c','#ffaf54','#fff5ad'),
 'Sol':('PalSphere_Ancient_1','#ac3d0e','#ff921c','#fff2a1'),
 'Ancient':('PalSphere_Ancient_2','#537581','#c2eff0','#f8ffff')
}
size=512;y,x=np.mgrid[:size,:size];X=(x-255.5)/221;Y=(y-255.5)/221;rr=X*X+Y*Y;Z=np.sqrt(np.maximum(0,1-rr));radius=np.sqrt(rr);inside=rr<=1
lighting=np.clip(.50+.65*(-.42*X-.60*Y+.68*Z),.20,1.2)
p=Image.new('RGB',(1060,470),'#13212c');draw=ImageDraw.Draw(p)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',18)
rows={}
for i,(tier,(item,b,accent,h)) in enumerate(specs.items()):
 base=np.array(getrgb(b),dtype=float);a=np.array(getrgb(accent),dtype=float);hi=np.array(getrgb(h),dtype=float)
 # spherical enamel and brushed dark-alloy segments
 shade=(.3+.27*Z)[:,:,None]
 rgb=(base+(a-base)*shade)*lighting[:,:,None]
 rim=np.abs(Y+.18*X-.10*Z)
 bands=(rim<.095) | (np.abs(X-.18*Y)>.78)
 steel=np.array([48,60,73])+np.array([150,165,177])*np.clip(.15+.80*Z-.25*Y,0,1)[:,:,None]
 rgb=np.where(bands[:,:,None],steel*lighting[:,:,None],rgb)
 edge=(np.abs(rim-.095)<.013) | (np.abs(np.abs(X-.18*Y)-.78)<.014)
 rgb=np.where(edge[:,:,None],a*lighting[:,:,None],rgb)
 # central medallion: same original engraving as new in-world shell.
 mx=X+.02;my=Y+.10;mr=np.sqrt(mx*mx+my*my)
 badge=mr<.55;plate=mr<.48
 rgb=np.where(badge[:,:,None],a*lighting[:,:,None],rgb)
 rgb=np.where(plate[:,:,None],base*.26*lighting[:,:,None],rgb)
 tex=np.array(Image.open(root/'Bitsbb01PalVariants/Textures/SphereShell'/f'{tier}.png').convert('RGB'))
 # read the authored first tile's center engraving; sample into a rounded inset.
 ix=np.clip((128+mx/.48*58).astype(int),0,255);iy=np.clip((128+my/.48*58).astype(int),0,255)
 motif=tex[iy,ix].astype(float)
 rgb=np.where((mr<.42)[:,:,None],motif*lighting[:,:,None],rgb)
 gloss=np.maximum(0,-.45*X-.6*Y+.66*Z)**33
 rgb=np.clip(rgb+gloss[:,:,None]*[54,65,72],0,255)
 rgba=np.dstack([rgb.astype('uint8'),(inside*255).astype('uint8')])
 im=Image.fromarray(rgba,'RGBA').resize((256,256),Image.Resampling.LANCZOS)
 im.save(folder/'resources/images'/f'BBW_Sphere_{tier}.png')
 rows[item]={'IconTexture':f'$resource/Bitsbb01SphereIcons/BBW_Sphere_{tier}'}
 xx=(i%5)*212;yy=(i//5)*235
 thumb=im.resize((186,186),Image.Resampling.LANCZOS)
 p.paste(thumb,(xx+13,yy+8),thumb);draw.text((xx+106,yy+208),tier,font=font,fill='white',anchor='mm')
(folder/'items/SphereIcons.json').write_text(json.dumps(rows,indent=2)+'\n')
(folder/'enabled.txt').write_text('')
(folder/'main.lua').write_text('-- Workshop original item icon overrides. No capture parameters are modified.\n')
p.save(root/'Documentation/Sphere-inventory-icons.png')
