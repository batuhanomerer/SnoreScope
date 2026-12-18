function rawOld()
base='../training8/cache/';
esc='../training8/ESC-50-master';nh='../training8/nahum';
load('features.mat','data');load('external.mat','short');
rawStress(esc,nh);
for k=1:4,pcm=rawNoise(esc,nh,k);save(sprintf('%sold%d.mat',base,k+1),'pcm','-v6');end
for k=0:1,rawRoom(k);end
pcm=[rawLong(esc,data),rawMixed(esc,data)];save([base 'old11.mat'],'pcm','-v6');
for k=1:2
 pcm=rawExtra(esc,data,k);save(sprintf('%sadd%d.mat',base,k),'pcm','-v6');
end
end
