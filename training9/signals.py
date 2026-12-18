import numpy as np,scipy.io as sio,scipy.signal as ss,scipy.fft as fft
from pathlib import Path
import sys
b=Path('training9/cache');v8=Path('training8/cache')
def load(p,k):return sio.loadmat(p,simplify_cells=True,variable_names=[k])[k]
def norm(x):return x/max(1e-8,x.std())
def extra():
 hp=ss.butter(4,65,fs=48000,btype='highpass',output='sos')
 bp=ss.butter(4,[65,1200],fs=48000,btype='bandpass',output='sos')
 X=[];qc=[];I=[];Y=[]
 for lab in [1,0]:
  for j in range(56):
   for i in range(3 if lab else 5):
    name=b/'extra'/(f'b{j*3+i:03d}.npz' if lab else f'c{j:03d}.npz')
    if not name.exists():raise FileNotFoundError(name)
    z=np.load(name)
    def seg(key):return z[key].reshape(-1,240000)[0 if lab else i].astype(float)
    def env(key):return ((ss.sosfiltfilt(bp,seg(key)).reshape(50,-1)**2).mean(1))**.5
    tr=env('tr');mic=env('mic')
    k=np.argmax(np.convolve(tr**2,np.ones(10),'valid'))
    x=ss.resample_poly(ss.sosfiltfilt(hp,seg('mic')),1,3)
    X.append(x/max(x.std()*10,abs(x).max()*1.1,1e-6));qc.append([mic.mean(),tr.mean(),np.corrcoef(mic,tr)[0,1]])
    I.append(k*1600);Y.append(lab)
 print('extra',sum(Y),len(Y)-sum(Y),flush=True)
 sio.savemat(b/'more.mat',dict(voice=np.array(X,dtype='f').T,qc=qc,offset=I,label=Y))
def crops(mat,r,repeat):
 a=sio.loadmat(mat,simplify_cells=True)
 vec=a['voice'].T;ids=a['offset'].astype(int);qc=a['qc']
 y=a.get('label',np.arange(len(vec))<len(vec)//2)
 noise=load(v8/'bg.mat','bg')[:6]
 for i,x in enumerate(vec):
  if x.std()<1e-5:continue
  for j in range(repeat):
   if j%4==0:
    k=np.clip(ids[i]+r.integers(-5000,5001),0,64000) if y[i] else r.integers(0,64001)
    w=x[k:k+16000]
   else:
    k=[0,6400,12800][j%3] if j%2 else r.integers(0,12801)
    w=np.pad(x[ids[i]:ids[i]+16000],6400)[k:k+16000]
   w=norm(w)
   if j%6:
    a=0
    for _ in range(1+j%2):
     src=noise[r.integers(len(noise))]
     p=r.integers(len(src)-16000);a=a+norm(src[p:p+16000])
    w=w+norm(a)*10**(-r.uniform(10,23)/20)
   yield w.astype('f'),int(y[i]),qc[i,:3]
def spec(x):
 x=x-x.mean(1,keepdims=True)
 # 50 frames with 20 ms non-overlapping windows, 50 Hz spacing
 q=x.reshape(-1,50,320)
 P=abs(fft.rfft(q*np.hanning(321)[:-1].astype('f'),axis=2)[:,:,1:])**2
 P=P/np.maximum(1.e-12,P.sum(2).mean(1)[:,None,None])
 return P
def props(x):
 P=spec(x);out=[]
 def moments(v):
  s=np.sort(v,axis=1)
  out.extend([v.mean(1),v.std(1),s[:,3],s[:,24],s[:,45],s[:,45]-s[:,3],np.abs(np.diff(v,axis=1)).mean(1)])
 bands=[0,1,2,3,4,6,8,11,15,20,26,32,40,48,58,70,80,90,100,110,120,130,140,150,160]
 E=np.stack([P[:,:,i:j].mean(2)for i,j in zip(bands,bands[1:])],2)
 D=np.log(E+1.e-10);A=np.log(P.sum(2,keepdims=True)+1.e-10)
 moments(D);moments(A);moments(D-A)
 M=(D-D.mean(1,keepdims=True))/np.maximum(D.std(1,keepdims=True),.05)
 u=(A-A.mean(1,keepdims=True))/np.maximum(A.std(1,keepdims=True),.05)
 out.append((M*u).mean(1))
 for k in [1,4,10]:out.append((M[:,k:]*M[:,:-k]).mean(1))
 # Minimum spectral floor and harmonic prominence over the whole window
 power=abs(fft.rfft((x-x.mean(1,keepdims=True))*np.hanning(16001)[:-1].astype('f')))[:,1:]**2
 p=power.reshape(len(x),80,100)
 v=np.log(p/np.maximum(1.e-12,p.mean((1,2),keepdims=True))+1.e-9)
 a=np.sort(v,axis=2)
 out.extend([a[:,:,9],a[:,:,49],a[:,:,-1]-a[:,:,49],v.std(2)])
 return np.column_stack(out).astype('f')
def trainData():
 r=np.random.default_rng(9206)
 mats=[v8/'trainIn.mat',Path('psg/cache/devIn.mat'),b/'more.mat']
 for j,mat in enumerate(mats):
  if j==2:extra()
  x,y,q=zip(*crops(mat,r,12));x=np.stack(x);print(j,x.shape,flush=True)
  f=np.concatenate([props(x[i:i+128])for i in range(0,len(x),128)])
  np.savez(b/f'train{j}.npz',f=f,y=y,q=q)
if __name__=='__main__':trainData()
