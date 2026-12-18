from signals import *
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

def train():
 datasets=[np.load(b/f'train{i}.npz')for i in range(3)]
 f,y,q=[np.concatenate([d[key] for d in datasets]) for key in ['f','y','q']]
 out=[]
 m,t,c=q.T
 mat=xgb.DMatrix(f,nthread=6)
 for j,target in enumerate([y,t>90,m>90,np.nan_to_num(c)>.75]):
  mat.set_label(target.astype('f'))
  model=xgb.train({'objective':'binary:logistic','base_score':.5,'max_depth':4,'eta':.12,'colsample_bytree':.26,'subsample':.82,'min_child_weight':4,'nthread':6,'max_bin':64,'seed':949+j},mat,120)
  model.save_model(b/f'verify{j}.ubj');out.append(export(model));print(j,flush=True)
 sio.savemat(b/'xgb9.mat',dict(verify=np.stack(out,axis=3)),do_compression=True)
if __name__=='__main__':train()
