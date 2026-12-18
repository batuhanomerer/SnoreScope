from pick import *
from scipy.io import savemat
hp=ss.butter(4,65,fs=48000,btype='highpass',output='sos')
bp=ss.butter(4,[65,1200],fs=48000,btype='bandpass',output='sos')
for group in ('held',):
 X=[];idx=[];qc=[]
 for label in (1,0):
  for j in range(145):
   i=j
   f=base/(f'b{i:03d}.npz' if label else f'c{i//5:03d}.npz')
   if (base/'repair'/f.name).exists():f=base/'repair'/f.name
   z=np.load(f)
   assert z['person']==pats[i//5]
   def seg(key):return z[key].reshape(-1,240000)[0 if label else i%5].astype(float)
   a=seg('mic');assert a.any()
   def env(key):return (ss.sosfiltfilt(bp,seg(key)).reshape(50,-1)**2).mean(1)**.5
   tr=env('tr');mic=env('mic')
   pos=int(np.argmax(np.convolve(tr**2,np.ones(10),'valid')))
   # Normalize recording gain before mixing, with headroom
   x=ss.resample_poly(ss.sosfiltfilt(hp,a),1,3)
   qc.append([mic.mean(),tr.mean(),np.corrcoef(mic,tr)[0,1],np.max(abs(a))])
   X.append(x/max(x.std()*10,abs(x).max()*1.1,1e-6));idx.append(pos*1600)
 savemat(base/'repair'/(group+'In.mat'),dict(voice=np.array(X,dtype='f').T,offset=idx,qc=qc))
