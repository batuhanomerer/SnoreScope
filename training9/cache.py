from signals import *
def bank(name):
 if (b/f'f_{name}.npy').exists():return
 root=b if name.startswith('held')else v8
 pcm=load(root/(name.replace('time','add')+'.mat'),'pcm')
 if name.startswith('time'):pcm=pcm[3200:-3200,:40]
 fr=np.lib.stride_tricks.sliding_window_view(pcm.T,16000,axis=1)[:,::6400]
 x=fr.reshape(-1,16000)
 print(name,fr.shape,flush=True)
 f=np.concatenate([props(x[j:j+128])for j in range(0,len(x),128)]).reshape(*fr.shape[:2],-1)
 np.save(b/f'f_{name}.npy',f)
if __name__=='__main__':bank('old9')
