from trees8 import *
def shape(z):
 p=np.expm1(z).clip(0)
 bands=[(0,96),(0,4),(4,10),(10,19),(19,32),(32,48),(48,56),(56,72),(72,80),(80,88),(88,96),(0,24),(24,72)]
 E=np.stack([p[:,:,i:j].sum(2) for i,j in bands],2)
 out=[]
 def stats(u):
  s=np.sort(u,1)
  out.extend([u.mean(1),u.std(1),s[:,4],s[:,23],s[:,42],abs(np.diff(u,axis=1)).mean(1)])
 v=np.log1p(E);stats(v)
 stats(v-v[:,:,:1])
 # relative peak density in each subband
 pk=np.stack([p[:,:,i:j].max(2)for i,j in bands],2)
 stats(pk/(E+.1))
 # motion of the broad spectral envelope and correlation with overall envelope
 a=(v-v.mean(1,keepdims=True))/v.std(1,keepdims=True).clip(.05)
 out.append((a*a[:,:,:1]).mean(1))
 for k in [1,2,4,8,12,16]:
  out.append((a[:,:-k]*a[:,k:]).mean(1))
 # entropy, effective spectral width and changes between frames
 q=p/np.maximum(.1,p.sum(2,keepdims=True))
 df=np.diff(np.sqrt(q),axis=1)
 stats(np.stack([np.sqrt(q).sum(2),q.max(2),np.sqrt((q*q).sum(2)),np.log1p(p.max(2))],2))
 stats(np.stack([np.sum(df**2,2),np.sum(abs(df),2)],2))
 return np.column_stack(out)
def fit():
 d=np.load(b/'treeData.npz');y,ids=d['y'],d['ids']
 Z=np.concatenate([banks(np.load(b/(k+'SP.npz'))['z'],shape)for k in ['train','dev']])
 # independently augmented non-snoring windows
 r=np.random.default_rng(8115);w=[];noise=load(b/'bg.mat','bg')[:6]
 for v in getpcm('old9'):
  for k in range(4):
   off=r.integers(0,64001);x=norm(v[off:off+16000])
   if k:
    if k==1:bg=r.standard_normal(16000)
    else:
     a=noise[r.integers(len(noise))];j=r.integers(len(a)-16000);bg=norm(a[j:j+16000])
    x=x+bg*10**(-r.uniform(8,25)/20)
   w.append(x)
 N=banks(np.array(w,dtype='f'),lambda x:shape(spect(x)))
 split=np.array([int(r['split']) for r in labels('results')]);fold=np.array([int(r['fold'])for r in labels('crossValidation')])
 neg=np.array([int(r['truth'])==0 for r in labels('results')])
 out=[]
 for k in range(7):
  use=(split==1 if not k else fold!=k)&neg
  x=np.concatenate([Z,N[use[ids]]]) if k!=6 else Z
  target=np.r_[y,np.zeros(len(x)-len(y))]
  model=xgb.train({'objective':'binary:logistic','base_score':.5,'max_depth':4,'eta':.13,'colsample_bytree':.35,'subsample':.85,'min_child_weight':4,'nthread':5,'max_bin':64,'seed':824},xgb.DMatrix(x,label=target,nthread=5),120)
  model.save_model(b/f'shape{k}.ubj');out.append(export(model));print(k,flush=True)
 sio.savemat(b/'shape8.mat',dict(tree8=np.stack(out,axis=3)),do_compression=True)
if __name__=='__main__':fit()
