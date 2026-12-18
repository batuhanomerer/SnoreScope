import numpy as np, scipy.io as sio, scipy.fft as fft, base64
from pathlib import Path
from scipy.signal.windows import hann
import json
base=Path(__file__).resolve().parents[1]
d=sio.loadmat(base/'matlab/replay.mat',simplify_cells=True)
pcm=d['pcm'].astype('<i2');fs=int(d['fs']);x=pcm.astype(float)/32768
def enc(b):return base64.b64encode(b).decode('ascii')
def calc(x,n,nfft):
 w=hann(n,sym=False)
 f=abs(fft.rfft(x*w,n=nfft,axis=1))[:,:nfft//4+1]*2/w.sum()
 f[:,0]*=.5
 return 20*np.log10(np.maximum(1e-6,f))
def q(a):return np.clip(np.round((a+100)*2.55),0,255).astype('uint8')
frames=np.lib.stride_tricks.sliding_window_view(np.pad(x,(16000,0)),16000)[::800]
a=calc(frames,16000,16000)
peaks=np.argmax(a[:,1:],axis=1)+1
db=a[np.arange(len(peaks)),peaks]
peaks[db<-99]=0

b=calc(np.lib.stride_tricks.sliding_window_view(x,640)[::160],640,1024)
obj=dict(pcm=enc(pcm),threshold=round(100*d['threshold']),scores=(d['scores']*100).round(3).tolist(),ends=(d['ends']/fs).tolist(),spec=enc(q(b)),fft=enc(q(a[:,:4000].reshape(len(a),1000,4).max(2))),peaks=peaks.tolist())
html=(base/'demo/template.html').read_text('utf8').replace('REPLAY_DATA',json.dumps(obj,separators=(',',':')))
(base/'Demo.html').write_text(html,'utf8')
