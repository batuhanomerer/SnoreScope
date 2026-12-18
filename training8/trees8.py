from audio8 import *
import json,time

import xgboost as xgb
def export(m):
 arr=np.zeros((120,31,5),np.float32)
 def node(i,t):
  j=t['nodeid']
  if 'leaf'in t:arr[i,j,4]=t['leaf']
  else:
   arr[i,j,:4]=int(t['split'][1:])+1,t['split_condition'],t['yes']+1,t['no']+1
   for u in t['children']:node(i,u)
 for i,t in enumerate(m.get_dump(dump_format='json')):node(i,json.loads(t))
 return arr
def example():
 sources=[np.load(b/(k+'SP.npz')) for k in ['train','dev']]
 Z=np.concatenate([banks(d['z'],feats) for d in sources]);y=np.concatenate([q['y']for q in sources])
 assert (b/'old9.mat').exists()
 time.sleep(3)
 esc=getpcm('old9');noise=load(b/'bg.mat','bg')[:6]
 r=np.random.default_rng(8399)
 chun=[];ids=[]
 for j,v in enumerate(esc):
  for k in range(4):
   off=r.integers(0,64001)
   w=norm(v[off:off+16000])
   if k>0:
    if k==1:
     v1=r.standard_normal(16000)
    else:
     a=noise[r.integers(len(noise))];start=r.integers(len(a)-16000)
     v1=norm(a[start:start+16000])
    w=w+v1*10**(-r.uniform(8,25)/20)
   chun.append(w);ids.append(j)
 N=banks(np.array(chun,dtype='f'),lambda x:feats(spect(x)))
 np.savez(b/'treeData.npz',Z=Z,y=y,N=N,ids=ids)
def train():
 example()
 d=np.load(b/'treeData.npz');Z,y,N,ids=[d[k] for k in ['Z','y','N','ids']]
 split=np.array([int(r['split']) for r in labels('results')]);fold=np.array([int(r['fold'])for r in labels('crossValidation')])
 neg=np.array([int(r['truth'])==0 for r in labels('results')])
 out=[]
 for k in range(6):
  use=(split==1 if not k else fold!=k)&neg
  x=np.concatenate([Z,N[use[ids]]])
  target=np.r_[y,np.zeros(len(x)-len(y))]
  model=xgb.train({'objective':'binary:logistic','base_score':.5,'max_depth':4,'eta':.14,'colsample_bytree':.16,'subsample':.85,'min_child_weight':3,'nthread':5,'max_bin':48,'seed':823},xgb.DMatrix(x,label=target,nthread=5),120)
  model.save_model(b/f'tree{k}.ubj');out.append(export(model));print(k,flush=True)
 sio.savemat(b/'xgb8.mat',dict(tree8=np.stack(out,axis=3)),do_compression=True)
if __name__=='__main__':train()
