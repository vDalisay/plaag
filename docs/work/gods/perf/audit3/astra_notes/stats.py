import re,sys
from pathlib import Path
from statistics import median as md
from collections import Counter
notes=Path(__file__).parent
runs=[]
def kv(line):
 d={}
 for k,v in re.findall(r'(\w+)=([^\s]+)',line):
  try:d[k]=float(v.removesuffix('ms'))
  except:d[k]=v
 return d
for line in (notes/'runs.txt').read_text(encoding="utf-8-sig").splitlines():
 name,p=line.split(' ',1)
 p=Path(p)
 file=p/'endless/godot.log'
 lines=file.read_text(errors='replace').splitlines() if file.exists() else []
 r={'name':name,'id':p.name,'lines':lines,'result':(p/'summary.txt').read_text().strip() if (p/'summary.txt').exists() else 'pending'}
 runs.append(r)
 for i in [1,2]:
  d={'top':[]}
  for l in lines:
   if f'lap={i} ' in l:
    if l.startswith('LAP_TOP'): d['top'].append(kv(l))
    elif l.startswith('LAP_PEAK'): d['peak']=kv(l)
    elif l.startswith('LAP_'): d.setdefault(kv(l)['group'],{}).update(kv(l))
    elif l.startswith('RITES_STREET'): d['run']=kv(l)
  costs=[l for l in lines if l.startswith('LAP_COST')]
  if len(costs)>=i:d['cost']=kv(costs[i-1])
  r[i]=d
def show():
 for i,r in enumerate(runs):
  print(i,r['name'],r['id'],r['result'].split(' Unexpected')[0])
  if 'fixed' in r['name'] or r['name'].startswith('trace'):
   for j in [1,2]:
    d=r[j]
    if 'run' not in d:continue
    print(j,d['run']['p95_ms'],d['cost']['p99'],int(d['run']['signature']),d['cost']['render'],d['cost']['gpu'],d['tick']['frame'],d['idle']['frame'],d['p99']['draw'],d['top'][0]['frame'])
  else:
   for l in r['lines']:
    if l.startswith(('STREET_PROFILE','STREET_WORK','STREET_WORST','STREET_BUILD total','PLAYGROUND PASS','PLAYGROUND FAIL','FIRST_NIGHT lesson','RITES_FLOW','ENDLESS_FLOW','SCRIPT ERROR')):print(l[:230])
def table(idx,lap,g,keys):
 ds=[runs[i][lap][g] for i in idx]
 for k in keys.split():
  a=[d.get(k,0) for d in ds]
  if g=='peak':a=[int(x.split('/')[1])/1000 if x else 0 for x in a]
  print(k,round(md(a),3),min(a),max(a))
def tops(idx,lap=2,keys="index frame callbacks process draw arms_hits pulse_hits fall_calls rest_calls arms_body pulse_us death_us rest_us bites_us look_us stream proc_deferred overlay_draw"):
 print(keys)
 for i in idx:
  print(i)
  for t in runs[i][lap]['top']:
   print(*[('%g'%t.get(k,0)) for k in keys.split()])
def report(idx,lap=2):
 for group,keys in [('run','p95_ms wall_ms'),('cost','p99'),('idle','frame driver front process draw nodes deferred delete_sync'),('tick','frame driver front callbacks native flush servers process draw nodes deferred delete_sync'),('components','crowd sim targets effects breeds motes prey residents arms stream bodies'),('p95','ticks frame driver front callbacks native flush servers process draw nodes deferred delete_sync'),('p99','ticks frame driver front callbacks native flush servers process draw nodes deferred delete_sync')]:
  print(group,keys)
  for k in keys.split():
   a=[runs[i][lap][group][k] for i in idx];print(f'{md(a):.3f}({max(a)-min(a):.3f})',end=' ')
  print()
 for k in 'render gpu crowd sim effects physics idle arms stream'.split():
  print(k,*(formatnum([float(runs[i][lap]['cost'][k].split('/')[n]) for i in idx]) for n in [0,1]))
def formatnum(a):
 return f'{md(a):.2f}({max(a)-min(a):.2f})'
def counters(idx,lap=2,keys="pulse_hits pulse_calls pulse_us arms_hits arms_body_us strike_us strike_numbers bites_us death_calls death_us payout_calls payout_us birth_us fall_calls fall_us retire_us rest_calls rest_us worker_us wait_us finish_us step_wall_us look_us volleys_us act_us act_calls cpp_walk_us people_copy_us draw_us other_cb_us dot_us overlay overlay_draw stream chunk_step nav_join wide_join wide_draw printing foundry vfx bodies_us proc_deferred proc_delete_sync"):
 for k in keys.split():
  print(k,*(formatnum([runs[i][lap][g].get(k,0) for i in idx]) for g in ['all','p95','p99']),formatnum([float(str(runs[i][lap]['peak'].get(k,'0/0')).split('/')[1])/1000 for i in idx]))
def compact():
 for i,r in enumerate(runs):
  out=[str(i),r['name'],r['id'][9:],r['result'].split(' Unexpected')[0].replace('FAIL endless ','')]
  for j in [1,2]:
   if 'run' in r[j]:
    d=r[j];out.extend([f"{d['run']['p95_ms']}/{d['cost']['p99']}",str(int(d['run']['signature'])),d['cost']['render'],d['cost']['gpu']])
  print(*out)
def probe():
 for i,r in enumerate(runs):
  if not r[1].get("run"):
   print(i,r['id'],r['name'],r['result'].split(' Unexpected')[0])
   for l in r["lines"]:
    if l.startswith(('STREET_PROFILE','STREET_WORK','STREET_WORST','STREET_BUILD total','PLAYGROUND','FIRST_NIGHT','SCRIPT ERROR','ERROR:','Walk frame')) and 'certificate store' not in l:print(l[:225])
def recurring(idx,j=2):
 ts=[t for i in idx for t in runs[i][j]['top']]
 print('tick',Counter(t['tick'] for t in ts),'index%12',Counter(int(t['index'])%12 for t in ts))
 print('arms 0',sum(t.get('arms_hits',0)==0 for t in ts),'arms 26',sum(t.get('arms_hits',0)==26 for t in ts),'pulse 200+',sum(t.get('pulse_hits',0)>=200 for t in ts),'stream >=1',sum(t['stream']>=1 for t in ts),'look >.2',sum(t.get('look_us',0)>.2 for t in ts))
 for x,n in Counter(int(t['index']) for t in ts).most_common(10):
  if n<2:break
  print(x,n,*(formatnum([t.get(k,0) for t in ts if t['index']==x]) for k in "frame callbacks process draw arms_hits pulse_hits fall_calls arms_body pulse_us look_us stream proc_deferred".split()))
def profiles():
 import json
 for name in ['grave','angel','gate','water','grave0','farm']:
  a=[]
  for i,r in enumerate(runs):
   if name!=r["name"]:continue
   out=[]
   for lead,keys in [('STREET_PROFILE','frames p50_ms p95_ms p99_ms render_cpu_p95_ms gpu_p95_ms'), ('STREET_WORK_P95','stream_us weapons_us crowd_us'), ('STREET_WORST','ms second'),('STREET_BUILD total','total_ms')]:
    l=next((l for l in r["lines"] if l.startswith(lead)),None)
    if l:out.extend(kv(l)[k] for k in keys.split())
   if len(out)==12:
    print(i,name,r["id"][9:],r["result"].split(" Unexpected")[0], *out)
    a.append(out)
    for l in r["lines"]:
     if l.startswith("ENDLESS_SAMPLE "):
      d=json.loads(l.split(" ",1)[1]);print([(k,d.get(k)) for k in "area measured_crowd_mean measured_crowd_peak kills peak_adults walk_seconds distance".split()])
  if a: print('Summary',*(formatnum(v) for v in zip(*a)))
def traces():
 import hashlib
 scans=[]
 for i,r in enumerate(runs):
  if r['name']!='trace':continue
  print(i,r['id'],r['result'].split(" Unexpected")[0])
  p=Path((notes/'runs.txt').read_text(encoding="utf-8-sig").splitlines()[i].split(' ',1)[1])
  s={f.name:hashlib.sha256(f.read_bytes()).hexdigest() for f in p.rglob('*.png') if f.name.startswith(('street','lap'))}
  lines=[l for l in r['lines'] if l.startswith("LAP_TRACE")]
  mesh=[l for l in r['lines'] if l.startswith("LAP_MESH")]
  scans.append((s,lines,mesh))
  print(len(s),len(lines),len(mesh))
 if len(scans)==2:
  (s,l,m),(x,y,z)=scans
  if len(s)!=24 or set(s)!=set(x):
   print("Capture files incomplete or removed. See traces.txt for the saved comparison.")
   return
  print('full PNG mismatches:',[k for k in sorted(s) if k.startswith('lap') and x.get(k)!=s[k]])
  print('street PNG mismatches:',[k for k in sorted(s) if k.startswith('street') and x.get(k)!=s[k]])
  print('trace:',[(a,b) for a,b in zip(l,y) if a!=b][:2],l==y)
  print('mesh:', m==z,*m, sep='\n')
def pixels():
 import numpy as np
 from PIL import Image
 dirs=[Path(l.split(' ',1)[1]) for l in (notes/'runs.txt').read_text(encoding="utf-8-sig").splitlines() if l.startswith('trace ')]
 for prefix in ['street','lap']:
  a,b=[{f.name:f for f in p.rglob(prefix+'*.png')} for p in dirs]
  assert set(a)==set(b) and len(a)==12
  for k in sorted(a):
   x=np.asarray(Image.open(a[k])); y=np.asarray(Image.open(b[k]))
   mask=np.any(x!=y,axis=2)
   print(k,x.shape,mask.sum(),abs(x.astype(int)-y).max())
def cut_times():
 rows=[]
 for i,r in enumerate(runs):
  if r['name']!='cuts':continue
  l=next((l for l in r["lines"] if l.startswith("JOURNEYMEN_FILM")),"")
  print(i,r['id'],r["result"][:91],l[:26],len(l))
  data={k:[int(n),float(total),float(worst),int(tris)] for k,n,total,worst,tris in re.findall(r'cut_(\w+):drawings=(\d+),ms=([\d.]+),worst_ms=([\d.]+),most_tris=(\d+)',l)}
  if data:rows.append(data)
 for k in (rows[0] if rows else []):
  print(k,*(formatnum(v) for v in zip(*(row[k] for row in rows))))
def summary_fixed(start=15):
 for i,r in enumerate(runs[start:],start):
  if r['name'] not in ['control','streetCtl','numbersOff','shadowsOff','streetHud','hudOff','laps_street_fixed','laps_late_fixed']:continue
  print(i,r['name'],r['id'][9:],r['result'].split(" Unexpected")[0][13:].strip(),end=' ')
  for j in [1,2]:
   d=r[j]
   if 'run' not in d:break
   print(f'{d["run"]["p95_ms"]:.2f}/{d["cost"]["p99"]:.2f}',int(d["run"]["signature"]),end=' ')
  d=r[2]
  if 'run' in d:
   print(f'{d["cost"]["render"]}/{d["cost"]["gpu"]}',end=' ')
   print(*(f'{v:.2f}' for v in [d['tick']['frame'],d['idle']['frame'],d['all']['overlay_draw'],d['all']['pulse_us'] if 'pulse_us' in d['all'] else 0,d['all']['proc_deferred'],d['all']['draw'] if 'draw' in d['all'] else d['tick']['draw'],d['run']['draws']]),end=' ')
   print(sum(int(t['index'])%12==10 for t in d["top"]),end=' ')
  print()
def variants(names='control numbersOff shadowsOff streetCtl streetHud'):
 for name in names.split():
  rr=[r for r in runs if r['name']==name and 'run' in r[2]]
  if not rr:continue
  def arr(d):
   return [d['run']['p95_ms'],d['cost']['p99'],float(d['cost']['render'].split('/')[1]),float(d['cost']['gpu'].split('/')[1]),d['tick']['frame'],d['idle']['frame'],d['tick']['draw'],d['idle']['draw'],d['run']['draws']]+[d['all'].get(key,0) for key in ('overlay_draw','pulse_us','strike_us','proc_deferred','strike_numbers','arms_hits','death_calls','pulse_hits')]+[d['p99'].get(key,0) for key in ('overlay_draw','proc_deferred','pulse_us')]
  print(name,len(rr),'95/99 CPU GPU tick idle tdraw idraw draws ov pulse strike defer nums hits deaths contacts tOv tDef tPulse')
  for j in (1,2):print(j,*(formatnum(v) for v in zip(*(arr(r[j]) for r in rr))))
exec(sys.argv[1] if len(sys.argv)>1 else 'compact()')
