function mixed=mixedFeatures(escRoot,data)
% Use eight comparison recordings and 32 additional positive files.
root=fileparts(mfilename('fullpath'));
bundle=load(fullfile(root,'rhythmModels.mat'));
load(fullfile(root,'yamnet.mat'),'net');
files=["MainStreetOne-16-16-mono-12secs.wav","WashingMachine-16-44p1-stereo-10secs.wav","Rainbow-16-8-mono-114secs.wav"];
bg=cell(1,3);
for k=1:3
    [w,fs]=audioread(which(files(k))); bg{k}=resample(mean(w,2),16000,fs);
end
ids=find(data.label); test=find(partitionData(data)==3);
[held,seeds]=ismember(ids,test);
seeds(~held)=numel(test)+find(~held);
n=numel(ids);
mixed.X=zeros(n,11,3,'single'); mixed.E=zeros(n,11,1024,'single'); mixed.A=zeros(n,11,512,'single');
for j=1:n
    [x,fs]=audioread(fullfile(escRoot,'audio',data.file(ids(j))));
    x=resample(mean(x,2),16000,fs);
    rs=RandStream('mt19937ar','Seed',523000+seeds(j)); y=zeros(size(x));
    for k=1:3
        pos=randi(rs,numel(bg{k})-79999);
        w=bg{k}(pos:pos+79999);
        y=y+(w-mean(w))/max(std(w),1e-9);
    end
    signal=double(int16(.25*32768*(x+y/std(y)*std(x)*10^(-15/20))))/32768;
    for t=1:11
        clip=signal((t-1)*6400+(1:16000));
        [f,~,e]=extractFeatures(clip,net);
        mixed.Q(j,t,:)=allRhythms(clip,bundle); mixed.X(j,t,:)=f; mixed.E(j,t,:)=e; mixed.A(j,t,:)=acousticProfile(clip);
    end
end
end
