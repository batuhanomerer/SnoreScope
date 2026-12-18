function bank=longNoiseFeatures(escRoot,data)
% Apply four backgrounds to every five-second positive clip.
root=fileparts(mfilename('fullpath'));
bundle=load(fullfile(root,'rhythmModels.mat'));
load(fullfile(root,'yamnet.mat'),'net');
files=["MainStreetOne-16-16-mono-12secs.wav","WashingMachine-16-44p1-stereo-10secs.wav","Rainbow-16-8-mono-114secs.wav"];
ix=find(data.label); n=numel(ix);
bank.X=zeros(4*n,11,3,'single'); bank.E=zeros(4*n,11,1024,'single'); bank.A=zeros(4*n,11,512,'single');
for k=1:4
    if k<=3
        [w,fs]=audioread(which(files(k))); w=resample(mean(w,2),16000,fs);
    end
    for i=1:n
        j=(k-1)*n+i;
        [x,fs]=audioread(fullfile(escRoot,'audio',data.file(ix(i)))); x=resample(mean(x,2),16000,fs);
        rs=RandStream('mt19937ar','Seed',451000+j);
        if k<=3
            pos=randi(rs,numel(w)-79999); y=w(pos:pos+79999); db=15;
        else
            y=randn(rs,80000,1); db=20;
        end
        y=(y-mean(y))/max(std(y),1e-9);
        signal=double(int16(.25*32768*(x+y*std(x)*10^(-db/20))))/32768;
        for t=1:11
            chunk=signal((t-1)*6400+(1:16000));
            [f,~,e]=extractFeatures(chunk,net);
            bank.Q(j,t,:)=allRhythms(chunk,bundle); bank.X(j,t,:)=f; bank.E(j,t,:)=e; bank.A(j,t,:)=acousticProfile(chunk);
        end
    end
    fprintf('Condition %d complete.\n',k)
end
end
