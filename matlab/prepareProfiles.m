function prepareProfiles(escRoot,nahumRoot)
% Keep acoustic features and noise augmentations in the original table order.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'external.mat'),'short');
pos=dir(fullfile(nahumRoot,'**','*.wav'));
[ok,idx]=ismember(short.file,string({pos.name}));
assert(all(ok),'Missing short recording.');
paths=[fullfile(escRoot,'audio',data.file); ...
    fullfile(string({pos(idx).folder})',string({pos(idx).name})')];
setNames=["Ambiance-16-44p1-mono-12secs.wav","Engine-16-44p1-stereo-20sec.wav","Counting-16-44p1-mono-15secs.wav","NoisySpeech-16-22p5-mono-5secs.wav","RockGuitar-16-44p1-stereo-72secs.wav","Turbine-16-44p1-mono-22secs.wav"];
for k=1:numel(setNames)
 [x,fs]=audioread(which(setNames(k)));
 bg{k}=resample(mean(x,2),16000,fs);
end
ids=(1:numel(paths))';
A=zeros(numel(ids),11,512,'single');
Z=zeros(numel(ids),8,512,'single');
tic
for n=1:numel(ids)
 j=ids(n); [x,fs]=audioread(paths{j}); x=resample(mean(x,2),16000,fs);
 if j<=numel(data.file), y=x;steps=11;else, y=[zeros(6400,1);x;zeros(6400,1)]; steps=3;end
 for t=1:steps, A(n,t,:)=acousticProfile(y(6400*(t-1)+(1:16000)));end
 if j<=numel(data.file) && data.label(j), continue; end
 for k=1:8
   rs=RandStream('mt19937ar','Seed',310000+10000*k+j);
   if j<=numel(data.file), start=randi(rs,numel(x)-16000+1); src=x(start:start+15999);else, src=x; end
   if k<=6
     w=bg{k}; s=randi(rs,numel(w)-16000+1); w=w(s:s+15999);
   else
     w=randn(rs,16000,1); if k==8, w=filter(1,[1,-.95],w);end
   end
   db=8+rand(rs)*16;
   w=(w-mean(w))/max(1e-8,std(w)); amount=std(src)*10^(-db/20);
   shift=randi(rs,12801)-6401;
   a=[zeros(6400,1);src;zeros(6400,1)];
   a=a(6400+shift+(1:16000))+amount*w;
   Z(n,k,:)=acousticProfile(a);
 end
 if mod(n,200)==0, fprintf('%d %f\n',n,toc);end
end
save(fullfile(root,'acousticData.mat'),'A','Z','-v7');
end
