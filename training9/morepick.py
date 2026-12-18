from pathlib import Path
import numpy as np,requests,urllib.parse,json,concurrent.futures as cf, time, scipy.signal as ss
base=Path('training9/cache/extra')
base.mkdir(exist_ok=True,parents=True)
url='https://huggingface.co/datasets/dust-systems/psg-audio/resolve/main/'
a=json.load(open('psg/cache/ann.json'));v=json.load(open('training8/cache/ann.json'));d={**a,**v}
pats=[k for k,t in a.items() if len(t)>=12][:16]+[k for k,t in v.items() if len(t)>=12][20:60]
def fetch(path,start,end):
 for i in range(3):
  try:
   r=requests.get(url+urllib.parse.quote(path),headers={'Range':f'bytes={start}-{end}'},stream=True,timeout=25)
   if r.status_code!=206 or not r.headers.get('Content-Range','').startswith(f'bytes {start}-'):
    err=(r.status_code,r.headers.get('Content-Range'));r.close();raise ValueError(err)
   return r.content
  except Exception as e:
   if i==2:raise
   time.sleep(2*(i+1))
def header(path):
 h=fetch(path,0,5375)
 n=int(h[252:256]); assert n==20 and int(h[184:192])==5376 and float(h[244:252])==1
 labels=[h[256+16*j:272+16*j].decode().strip()for j in range(n)]
 ix=256+216*n;fs=np.array([int(h[ix+8*j:ix+8*j+8])for j in range(n)])
 assert labels[18]=='Mic' and labels[19]=='Tracheal' and fs[18]==48000 and fs[19]==48000,(labels[18:],fs[18:])
 return fs
def pick(j):
 sub,k=divmod(j,3);p=pats[sub];events=d[p]
 prior=set(np.linspace(0,len(events)-1,7).round().astype(int)[1:6])
 avail=np.array([j for j in range(len(events))if j not in prior])
 ii=avail[np.linspace(0,len(avail)-1,3).round().astype(int)[k]]
 t,dur,st,path=events[ii]; out=base/f'b{j:03d}.npz'
 if out.exists():return
 try:
  fs=header(path);begin=int(t%3600+dur/2-2.5)
  block=2*sum(fs);start=5376+block*begin
  x=np.frombuffer(fetch(path,start,start+block*5-1),dtype='<i2').reshape(5,-1)
  def sig(k):return x[:,sum(fs[:k]):sum(fs[:k+1])].flatten().copy()
  mic=sig(18);tr=sig(19);sn=sig(10)
  np.savez(out,mic=mic,tr=tr,sn=sn,start=begin,t=t,dur=dur,stage=st,person=p,path=path)
  print(j,round(mic.std(),2),round(tr.std(),2),round(sn.std(),2),flush=True)
 except Exception as e:print(j,'err',str(e)[:130],flush=True)
if __name__=='__main__':
 import sys
 with cf.ThreadPoolExecutor(7) as pool:list(pool.map(pick,range(168)))
