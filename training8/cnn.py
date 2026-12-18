from audio8 import *
import time

import torch,torch.nn as nn
torch.set_num_threads(4)
def network():
 return nn.Sequential(nn.Conv1d(96,48,3,padding=1,bias=False),nn.BatchNorm1d(48),nn.ReLU(),nn.MaxPool1d(2),
 nn.Conv1d(48,48,3,padding=1,bias=False),nn.BatchNorm1d(48),nn.ReLU(),nn.MaxPool1d(2),
 nn.Conv1d(48,32,3,padding=1,bias=False),nn.BatchNorm1d(32),nn.ReLU(),nn.AdaptiveAvgPool1d(1),nn.Flatten(),nn.Dropout(.2),nn.Linear(32,1))
def padded(x):
 v=x[1].astype('f')
 if v.ndim>1:v=v.mean(1)
 w=sig.resample_poly(v,16000,x[0])[:16000]
 return norm(np.pad(w,(0,16000-len(w))))
def background():
 from scipy.io.wavfile import read
 r=np.random.default_rng(810)
 khan=sorted((Path('training8/khan')/'Snoring Dataset'/'0').glob('*.wav'))
 z=np.stack([padded(read(p)) for p in khan])
 a=norm(r.standard_normal((len(z),16000)).astype('f'))
 sound=np.concatenate([z,z+.14*a,z+.2*norm(np.roll(z,1,axis=0))])
 return banks(sound.astype('f'),spect)
def train():
 torch.manual_seed(89);np.random.seed(89)
 zb=background()
 print('other',zb.shape,flush=True)
 assert (b/'trainSP.npz').exists()
 time.sleep(1)
 datasets=[np.load(b/(i+'SP.npz')) for i in ['train','dev']]
 z=np.concatenate([a['z']for a in datasets]+[zb])
 y=np.concatenate([a['y']for a in datasets]+[np.zeros(len(zb))]).astype('f')
 Z=torch.from_numpy(z.transpose(0,2,1).copy()).float();Y=torch.from_numpy(y)
 model=network()
 opt=torch.optim.AdamW(model.parameters(),lr=.002,weight_decay=.02)
 for epoch in range(18):
  model.train()
  for ix in torch.randperm(len(Z)).split(128):
   x=Z[ix]
   x=x*(.9+.2*torch.rand(len(ix),1,1))+.1*torch.randn_like(x)
   if torch.rand(1).item()<.5:
    k=torch.randint(1,92,(1,)).item();x[:,k:k+4]=0
   yh=model(x)[:,0]
   loss=nn.functional.binary_cross_entropy_with_logits(yh,.03+.94*Y[ix])
   opt.zero_grad();loss.backward();opt.step()
  if epoch%3==2:print(epoch,float(loss.detach()),flush=True)
  if epoch==12:opt.param_groups[0]['lr']=.0006
 model.eval()
 d={}
 for i in range(3):
  a=model[4*i];bn=model[4*i+1]
  s=bn.weight/(bn.running_var+bn.eps).sqrt()
  d['w'+str(i)]=(a.weight*s[:,None,None]).detach().numpy();d['b'+str(i)]=(bn.bias-bn.running_mean*s).detach().numpy()
 d['out']=model[-1].weight.detach().numpy();d['bias']=model[-1].bias.detach().numpy()
 sio.savemat(b/'cnn.mat',d);torch.save(model.state_dict(),b/'cnn.pt')
if __name__=='__main__':train()
