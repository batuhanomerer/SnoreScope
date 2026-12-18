function filledPSG(group,scenario)
root='../training9/cache/';
src=[root 'repair/'];
load([src group 'In.mat'],'voice','offset');
load('yamnet.mat','net');
files=["MainStreetOne-16-16-mono-12secs.wav","WashingMachine-16-44p1-stereo-10secs.wav","Rainbow-16-8-mono-114secs.wav"];
bg=cell(1,3);
for k=1:3
 [w,fs]=audioread(which(files(k)));bg{k}=resample(mean(w,2),16000,fs);
end
for m=[3 11]
 n=size(voice,2);
 pcm=zeros(16000+6400*(m-1),n,'single');
 bank.X=zeros(n,m,3,'single');bank.E=zeros(n,m,1024,'single');bank.A=zeros(n,m,512,'single');
 load(sprintf('%s%s_%d_%d.mat',root,group,scenario,m),'bank','pcm');
 ids=find(~any(pcm,1));assert(isequal(ids,[12:15,77:80,130,211:215]));
 for j=ids
  x=double(voice(:,j));
  if m==3,x=[zeros(6400,1);x(double(offset(j))+(1:16000));zeros(6400,1)];end
  rs=RandStream('mt19937ar','Seed',752000+10000*scenario+2000*strcmp(group,'blind')+500*(m==3)+4000*strcmp(group,'next')+8000+j);
  y=zeros(size(x));
  if scenario==1,list=3;elseif scenario==2,list=1:3;else,list=[];end
  for k=list
   pos=randi(rs,numel(bg{k})-numel(x)+1);w=bg{k}(pos-1+(1:numel(x)));y=y+(w-mean(w))/max(std(w),1e-9);
  end
  signal=double(int16(.25*32768*(x+y/max(std(y),1e-9)*std(x)*10^(-15/20))))/32768;
  pcm(:,j)=single(signal);

  for t=1:m
   clip=signal((t-1)*6400+(1:16000));
   [f,~,e]=extractFeatures(clip,net);bank.X(j,t,:)=f;bank.E(j,t,:)=e;bank.A(j,t,:)=acousticProfile(clip);
  end
  if mod(j,40)==0,fprintf('%s %d %d: %d\n',group,scenario,m,j);end
 end
 assert(all(any(pcm,1)));
 save(sprintf('%s%s_%d_%d.mat',src,group,scenario,m),'bank','pcm','-v7');
end
end
