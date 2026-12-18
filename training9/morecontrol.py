from morepick import *
import re
def control(j):
 p=pats[j];out=base/f'c{j:03d}.npz'
 if out.exists():return
 try:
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
  t,path=avail[len(avail)//6]
  if t==avail[len(avail)//2][0]:return
  fs=header(path);begin=t%3600
  block=2*sum(fs);start=5376+block*begin
  x=np.frombuffer(fetch(path,start,start+block*25-1),dtype='<i2').reshape(25,-1)
  def sig(k):return x[:,sum(fs[:k]):sum(fs[:k+1])].flatten().copy()
  np.savez(out,mic=sig(18),tr=sig(19),sn=sig(10),start=begin,t=t,person=p,path=path)
  print(j,'ok',flush=True)
 except Exception as e:print(j,'err',str(e)[:130],flush=True)
if __name__=='__main__':
 with cf.ThreadPoolExecutor(3) as pool:list(pool.map(control,range(56)))
