"""Convert your own MapPal PST-style JSON layout to Workshop blueprints.
Never edits a game save. Explicitly limited to native square structural pieces.
"""
import argparse,json,math,sys
from pathlib import Path
from blueprint_art import render
KINDS={i.lower():k for m in (
    ('Wooden_foundation','Wooden_wall','Wooden_DoorWall','Wooden_roof'),
    ('Stone_Foundation','Stone_wall','Stone_DoorWall','Stone_Roof'),
    ('Metal_Foundation','Metal_wall','Metal_DoorWall','Metal_Roof')) for i,k in zip(m,('foundation','wall','door','roof'))}
def vec(o,keys):
    if not isinstance(o,dict):raise ValueError('Missing transform vector')
    vals=[o.get(k,o.get(k.upper())) for k in keys]
    if any(type(x) not in (int,float) or not math.isfinite(x) for x in vals):raise ValueError('Invalid transform vector')
    return vals
def unwrap(o):
    while isinstance(o,dict) and 'value' in o and ('type' in o or len(o)==1):o=o['value']
    return o
def convert(raw,structures_only=False):
    if not isinstance(raw,dict) or 'map_objects' not in raw:raise ValueError('Expected MapPal exported JSON with map_objects')
    objects=unwrap(raw['map_objects'])
    if not isinstance(objects,list) or len(objects)>5000:raise ValueError('Invalid object array')
    rows=[];skipped=[]
    for obj in objects:
        obj=unwrap(obj)
        id=unwrap(obj['MapObjectId'])
        kind=KINDS.get(str(id).lower())
        if not kind:
            if not structures_only:raise ValueError(f'Unsupported object {id!r}; use --structures-only to knowingly omit it')
            skipped.append(id);continue
        model=unwrap(obj['Model']);data=unwrap(model['RawData'])
        tr=unwrap(data.get('initital_transform_cache',data.get('initial_transform_cache')))
        x,y,z=vec(unwrap(tr['translation']),'xyz')
        qx,qy,qz,qw=vec(unwrap(tr['rotation']),'xyzw')
        sc=vec(unwrap(tr['scale3d']),'xyz')
        if max(abs(qx),abs(qy))>.025 or abs(sum(q*q for q in (qx,qy,qz,qw))-1)>.02 or max(abs(s-1) for s in sc)>.01:raise ValueError('Tilted, malformed or scaled pieces are unsupported')
        yaw=math.degrees(math.atan2(2*qw*qz,1-2*qz*qz))%360
        yaw=(round(yaw/90)*90)%360 if min(abs(yaw-i*90) for i in range(5))<2 else yaw
        rows.append((kind,x,y,z,yaw))
    if not 1<=len(rows)<=64:raise ValueError('Expected 1–64 supported pieces')
    fs=[r for r in rows if r[0]=='foundation']
    if not fs:raise ValueError('At least one foundation required')
    x0=(min(r[1] for r in fs)+max(r[1] for r in fs))/2;y0=(min(r[2] for r in fs)+max(r[2] for r in fs))/2;z0=fs[0][3]
    new=[];seen=set()
    for k,x,y,z,a in rows:
        x,y,z=round(x-x0,3),round(y-y0,3),round(z-z0,3)
        if max(abs(x),abs(y))>2400:raise ValueError('Footprint exceeds supported range')
        if abs(z-(325 if k=='roof' else 0))>(5 if k=='foundation' else 15):raise ValueError('Only flat single-storey designs supported')
        if k!='foundation' and not any((x-(r[1]-x0))**2+(y-(r[2]-y0))**2<(20 if k=='roof' else 220)**2 for r in fs):raise ValueError(f'Unsupported {k} away from foundation')
        key=('wall' if k=='door' else k,round(x,1),round(y,1),round(z,1))
        if key in seen:raise ValueError('Duplicate or overlapping same-position pieces')
        seen.add(key);new.append((k,x,y,z,a))
    return sorted(new,key=lambda r:{'foundation':0,'wall':1,'door':1,'roof':2}[r[0]]),skipped
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('files',nargs='+',type=Path);p.add_argument('--mod-dir',type=Path,default=Path(__file__).resolve().parents[1]);p.add_argument('--structures-only',action='store_true');a=p.parse_args()
    if len(a.files)>12:p.error('At most 12 imported plans')
    if not (a.mod_dir/'Scripts/bbpv_builder_catalog.lua').is_file():p.error('Not a Workshop mod folder')
    plans=[]
    try:
        for path in a.files:
            if path.stat().st_size>16*1024*1024:raise ValueError('Input exceeds 16 MiB')
            rows,skipped=convert(json.loads(path.read_text(encoding='utf-8-sig')),a.structures_only)
            name=''.join(c for c in path.stem if 32<=ord(c)<127).strip()[:48] or 'Imported plan'
            plans.append((name,rows))
            print(f'{name}: {len(rows)} pieces; omitted {len(skipped)}: {sorted(set(map(str,skipped)))}')
    except (ValueError, KeyError, TypeError, OSError) as e:p.error(str(e))
    out=a.mod_dir/'BuilderPlans';imgs=a.mod_dir/'BuilderPreviews';out.mkdir(exist_ok=True);imgs.mkdir(exist_ok=True);lines=[]
    for i,(name,rows) in enumerate(plans,1):
        fn=f'custom_{i:02}.png';render(rows,imgs/fn);lines.append(f'PLAN\t{name}\t{fn}')
        lines+=['PIECE\t'+'\t'.join(map(str,r)) for r in rows];lines.append('END')
    path=out/'Custom.tsv';tmp=out/'Custom.tmp';tmp.write_text('\n'.join(lines)+'\n',encoding='ascii');tmp.replace(path)
    print(f'Wrote {path}; restart game to refresh catalogue. No game save edited.')
if __name__=='__main__':main()
