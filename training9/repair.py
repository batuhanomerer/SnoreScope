from pick import *
import re
outdir=base/'repair'
outdir.mkdir(exist_ok=True)
def download(path,t,length):
 fs=header(path);begin=int(t%3600)
 assert begin+length<=3600
 block=2*sum(fs);start=5376+block*begin
 x=np.frombuffer(fetch(path,start,start+block*length-1),dtype='<i2').reshape(length,-1)
 def sig(k):return x[:,sum(fs[:k]):sum(fs[:k+1])].flatten().copy()
 return dict(mic=sig(18),tr=sig(19),t=t,path=path)
def replace(j):
 p=pats[j];events=d[p]
 orig=[np.load(base/f'b{k:03d}.npz') for k in range(j*5,j*5+5)]
 taken=[float(z['t']) for z in orig]
 todo=[j*5+i for i,z in enumerate(orig)if not z['mic'].any()]
 for t,dur,st,path in sorted(events):
  if not todo:break
  if min(abs(t-u) for u in taken)<10:continue
  a=download(path,int(t+dur/2-2.5),5)
  if not a['mic'].any():continue
  k=todo.pop(0);taken.append(t)
  np.savez(outdir/f'b{k:03d}.npz',**a,person=p)
  print('replaced',j,k,flush=True)
 assert not todo
def control(j):
 p=pats[j]
 r=requests.get(url+'V3/APNEA_RML/'+p+'.rml',timeout=30);r.raise_for_status();s=r.text
 events=np.array(re.findall('<Event Family="Nasal" Type="Snore" Start="([0-9.]+)" Duration="([0-9.]+)"',s),float)
 stages=[(int(x),y) for y,x in re.findall('<Stage Type="(.*?)" Start="([0-9]+)"',s)]
 stages=stages[:next((i for i,(start,_) in enumerate(stages) if i>0 and start==0),len(stages))]
 avail=[]
 for t in range(120,int(max(events[:,0])),30):
  if t%3600>3570 or np.any((events[:,0]<t+55)&(events.sum(axis=1)>t-30)):continue
  if any(next((y for x,y in reversed(stages)if x<=b),'Wake')not in ('NonREM1','NonREM2','NonREM3','REM') for b in (t,t+24)):continue
  path=next((z[-1] for z in d[p]if int(z[0]//3600)==t//3600),None)
  if path:avail.append((t,path))

 for t,path in sorted(avail):
  a=download(path,t,25)
  if np.any(a['mic'].reshape(5,-1),1).all():
   np.savez(outdir/f'c{j:03d}.npz',**a,person=p);print('control',j);return
 raise ValueError(j)
if __name__=='__main__':
 with cf.ThreadPoolExecutor(4) as pool:
  s=pool.submit(control,13)
  list(pool.map(replace,[2,15,25]))
  s.result()
