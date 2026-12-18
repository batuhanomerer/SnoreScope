function fullBanks(part)
root='../training8/cache/';net=load([root 'cnn.mat']);q=load([root 'xgb8.mat']);net.tree=q.tree8;
q=load([root 'shape8.mat']);net.shape=q.tree8(:,:,:,1:6);net.control=q.tree8(:,:,:,7);
assert(ismember(part,[0 1 2]));
if part==1
 files={'old0','old1','old2','old3','old4','old5','old10','old11'};
elseif part==0,files={'old7','old8','add1','add2','time1','time2'};
elseif part==2,files={'old9'};
end
for j=1:numel(files)
 name=files{j};
 if startsWith(name,'time')
  raw=load([root strrep(name,'time','add') '.mat'],'pcm');pcm=raw.pcm(3201:end-3200,1:40);
 else,load([root name '.mat'],'pcm');end
 n=size(pcm,2);count=1+(size(pcm,1)-16000)/6400;Q=zeros(n*count,14,'single');
 for start=1:160:n*count
  idx=start:min(start+159,n*count);
  offset=floor((idx-1)/n)*6400+mod(idx-1,n)*size(pcm,1);
  x=pcm((1:16000)'+offset);
  Q(idx,:)=rhythmScore(x,net);
 end
 Q=reshape(Q,n,count,14);
 save([root 'B_' name '.mat'],'Q','-v7');
 fprintf('%s %d\n',name,n);
end
end
