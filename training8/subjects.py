import re,requests, json, concurrent.futures as cf, numpy as np
from pathlib import Path
base=Path('training8/cache')
url='https://huggingface.co/datasets/dust-systems/psg-audio/resolve/main/'
base.mkdir(exist_ok=True)
if not (base/'psg.txt').exists():
 r=requests.get('https://huggingface.co/api/datasets/dust-systems/psg-audio',timeout=60)
 r.raise_for_status()
 (base/'psg.txt').write_text(chr(10).join(x['rfilename'] for x in r.json()['siblings']))
fl=set((base/'psg.txt').read_text().splitlines())
pats=sorted({x.split('/')[2] for x in fl if '/APNEA_EDF/'in x and x.startswith('V3/') and x.endswith('.edf') and 'V3/APNEA_RML/'+x.split('/')[2]+'.rml' in fl})
np.random.default_rng(7021).shuffle(pats)
def get(p):
 try:
  r=requests.get(url+'V3/APNEA_RML/'+p+'.rml',timeout=18)
  r.raise_for_status();s=r.text
  events=re.findall('<Event Family="Nasal" Type="Snore" Start="([0-9.]+)" Duration="([0-9.]+)"',s)
  stages=[(int(x),y) for y,x in re.findall('<Stage Type="(.*?)" Start="([0-9]+)"',s)]
  stages=stages[:next((i for i,(start,_) in enumerate(stages) if i>0 and start==0),len(stages))]
  fs=[x for x in fl if 'V3/APNEA_EDF/'+p+'/'in x]
  result=[]
  for t,d in events:
   t,d=float(t),float(d)
   if d<4 or (t+d)%3600<d+5 or (t+d)%3600>3595:continue
   st=next((y for x,y in reversed(stages) if x<=t),'Wake')
   if st not in ('NonREM1','NonREM2','NonREM3','REM'):continue
   filename=next((x for x in fs if '5B%03d'%(int(t//3600)+1) in x),None)
   if filename:result.append((t,d,st,filename))
  print(len(events),len(result),flush=True)
  return (p,result)
 except Exception as e:print(str(e)[:40]);return (p,[])
if __name__=='__main__':
 print(len(pats),flush=True)
 with cf.ThreadPoolExecutor(5) as pool:
  out=dict(pool.map(get,pats[64:]))
 import hashlib
 names=[k for k,v in out.items() if len(v)>=12][:60]
 if hashlib.sha256(','.join(names).encode()).hexdigest()!='526d3c4487fed40935f680257e0e5fd386fb24fffcbb0909fc8d25f3b1856125':
  raise ValueError('Participant list changed or download incomplete. Check the source.')
 (base/'ann.json').write_text(json.dumps(out))
