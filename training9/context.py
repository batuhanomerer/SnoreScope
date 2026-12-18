from train import *
import csv
def labels(name):return list(csv.DictReader(open(Path('matlab')/(name+'.csv'),encoding='utf-8-sig')))
def build():
 ds=[np.load(b/f'train{i}.npz')for i in range(3)]
 f,y,q=[np.concatenate([d[key] for d in ds]) for key in ['f','y','q']]
 esc=np.load(b/'f_old9.npy')
 split=np.array([int(r['split']) for r in labels('results')]);fold=np.array([int(r['fold'])for r in labels('crossValidation')])
 neg=np.array([int(r['truth'])==0 for r in labels('results')])
 out=[]
 for k in range(6):
  use=(split==1 if not k else fold!=k)&neg
  x=np.concatenate([f,esc[use,::2,:].reshape(-1,f.shape[1])])
  target=np.r_[y,np.zeros(len(x)-len(y))]
  model=xgb.train({'objective':'binary:logistic','base_score':.5,'max_depth':4,'eta':.14,'colsample_bytree':.2,'subsample':.85,'min_child_weight':3,'nthread':7,'max_bin':48,'seed':934},xgb.DMatrix(x,label=target,nthread=7),120)
  model.save_model(b/f'context{k}.ubj');out.append(export(model));print(k,flush=True)
 sio.savemat(b/'ctx.mat',dict(context=np.stack(out,axis=3)),do_compression=True)
if __name__=='__main__':build()
