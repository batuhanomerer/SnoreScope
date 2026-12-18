from pathlib import Path
import numpy as np, scipy.io as sio
base=Path('psg/cache')
def unit(x):return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-10)
import sys,csv,json

import xgboost as xgb
root=Path('matlab')
def load(path,k):return sio.loadmat(path,simplify_cells=True)[k]
def enc(a):
 A=a['A'];E=unit(a['E'])
 P=np.maximum(np.exp(A[...,128:256])-.01,0)**2
 z=P/np.maximum(P.sum(axis=-1,keepdims=True),1e-8)
 feat=[A,E,z]
 for lo,hi in [(0,2),(2,5),(5,12),(12,24),(24,48),(48,80),(80,128),(0,12),(0,24)]:
  q=z[...,lo:hi]
  feat.extend((q.sum(-1,keepdims=True),q.max(-1,keepdims=True),np.sqrt(q).sum(-1,keepdims=True)))
 return np.concatenate(feat,axis=-1)
def getold():
 es=load(root/'features.mat','data');es['A']=load(root/'acousticData.mat','A')[:2000]
 split=np.array([int(r['split'])for r in csv.DictReader(open(root/'results.csv'))])
 fold=np.array([int(r['fold'])for r in csv.DictReader(open(root/'crossValidation.csv'))])
 b=enc(es);neg=load(base/'neg.mat','r');extra=enc(neg);ids=neg['id'].astype(int)-1
 return b,es['label'].astype(bool),split,fold,extra,ids
def devset(strict):
 sets=[];train=[]
 qc=load(base/'devIn.mat','qc');index=load(base/'devIn.mat','offset')/6400
 for s in [1,2,0]:
  for n in [3,11]:
   f=enc(load(base/f'dev_{s}_{n}.mat','bank'))
   sets.append(f)
   if n==3:ix=np.ones((160,n),bool)
   else:ix=abs(np.arange(11)[None,:]-index[:,None])<=1.5
   if strict: ix[80:]=True
   else: ix[80:]=ix[80:]&(qc[80:,2,None]<.7)
   row,col=np.where(ix)
   train.append((f[row,col],row<80,row%80//5))
 return sets,tuple(map(np.concatenate,zip(*train)))
def train(dev,old,use,strict,omit=-1):
 b,y,sp,fold,extra,ids=old
 x,t,g=dev;k=g%4!=omit
 a=np.concatenate([x[k],b[use & ~y,::(2 if strict else 3)].reshape(-1,b.shape[-1]),extra[use[ids]]])
 target=np.r_[t[k],np.zeros(len(a)-k.sum())]
 model=xgb.train({'objective':'binary:logistic','base_score':.5,'max_depth':4,'eta':.14,'colsample_bytree':.2,'subsample':.85,'min_child_weight':2,'nthread':5,'max_bin':64,'seed':706},xgb.DMatrix(a,label=target,nthread=5),100)
 return model
def scoreB(model,f):return model.inplace_predict(f.reshape(-1,f.shape[-1])).reshape(f.shape[:2])
def export(model,k,name):
 arr=np.zeros((100,31,5),np.float32)
 def node(i,t):
  j=t['nodeid']
  if 'leaf'in t:arr[i,j,4]=t['leaf']
  else:
   arr[i,j,:4]=int(t['split'][1:])+1,t['split_condition'],t['yes']+1,t['no']+1
   for u in t['children']:node(i,u)
 for i,t in enumerate(model.get_dump(dump_format='json')):node(i,json.loads(t))
 sio.savemat(base/f'{name}{k}.mat',{'trees':arr})
if __name__=='__main__':
 old=getold()
 for strict in [False,True]:
  _,D=devset(strict)
  for k in range(6):
   use=old[2]==1 if k==0 else old[3]!=k
   export(train(D,old,use,strict),k,'strict' if strict else 'forest')
