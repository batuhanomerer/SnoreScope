from pathlib import Path
import sys, numpy as np,scipy.io as sio, scipy.signal as sig,scipy.fft as fft, csv
b=Path('training8/cache')
src=Path('matlab')
def load(path,k):return sio.loadmat(path,simplify_cells=True,variable_names=[k])[k]
def labels(name):return list(csv.DictReader(open(src/(name+'.csv'),encoding='utf-8-sig')))
def getpcm(name):return load(b/(name+'.mat'),'pcm').T
def frames(x):
 return np.lib.stride_tricks.sliding_window_view(x,16000,axis=1)[:,::6400]
def norm(x):
 return x/np.maximum(1e-7,x.std(-1,keepdims=True))
tap=np.hanning(1025)[:-1].astype('f')
def spect(x):
 s=np.lib.stride_tricks.sliding_window_view((x-x.mean(1,keepdims=True)),1024,axis=1)[:,::320,:]
 p=abs(fft.rfft(s*tap,axis=2))[:,:,1:513]**2
 # 96 bands. Fine frequency resolution for the first 750 Hz.
 z=np.concatenate([p[:,:,:48],p[:,:,48:144].reshape(*p.shape[:2],24,4).mean(3),p[:,:,144:336].reshape(*p.shape[:2],16,12).mean(3),p[:,:,336:].reshape(*p.shape[:2],8,22).mean(3)],2)
 power=np.maximum(1e-10,z.sum(2).mean(1))[:,None,None]
 return np.log1p(10000*z/power).astype('f')
def feats(z):
 # time statistics, spectral contrast and the magnitude of the temporal modulation
 mod=np.abs(fft.rfft(z,axis=1))
 zz=np.sort(z,axis=1)
 out=[z.mean(1),z.std(1),zz[:,5],zz[:,41],abs(np.diff(z,axis=1)).mean(1),mod[:,1:4].mean(1),mod[:,4:10].mean(1),mod[:,10:22].mean(1)]
 return np.concatenate(out,axis=1)
def training(group,seed,aug=12):
 r=np.random.default_rng(seed)
 mat=sio.loadmat(b/'trainIn.mat' if group=='train' else Path('psg/cache/devIn.mat'),simplify_cells=True)
 v=mat['voice'].T;idx=mat['offset'].astype(int)
 n=len(v)//2;bg=load(b/'bg.mat','bg')[:6]
 X=[];T=[]
 def noise():
  k=r.integers(0,10)
  if k<6:
   w=bg[k];st=r.integers(0,len(w)-16000);w=w[st:st+16000]
  elif k<8:
   w=r.standard_normal(16000)
   if k==7:w=sig.lfilter([1],[1,-.96],w)
  else:
   return np.zeros(16000)
  return norm(w-w.mean())
 for i,x in enumerate(v):
  for j in range(aug):
   start=idx[i]
   if j%4==0 or (i>=n and j%3==0):
    start=int(np.clip(start+r.integers(-5200,5201),0,64000)) if i<n else r.integers(0,64001)
    xx=x[start:start+16000]
   else:
    xx=np.pad(x[start:start+16000],6400)
    pos=(j%3)*6400 if j%2==0 else r.integers(0,12801)
    xx=xx[pos:pos+16000]
   if j%3==0:
    xx=sig.lfilter([1,-r.uniform(-.45,.68)],[1],xx)
   w=noise()
   if j%3==1:w=norm(w+noise())
   X.append(norm(xx)+w*(10**(-r.uniform(9,25)/20)))
   T.append(int(i<n))
 return np.asarray(X,dtype='f'),np.array(T)
def banks(x,fn):
 return np.concatenate([fn(x[j:j+128])for j in range(0,len(x),128)])
if __name__=='__main__':
 import time
 for group in ['dev','train']:
  assert (b/'trainIn.mat').exists()
  time.sleep(1)
  x,y=training(group,812+int(group=='train'),16)
  z=banks(x,spect)
  np.savez(b/(group+'SP.npz'),z=z,y=y)
  print(group,z.shape,flush=True)
