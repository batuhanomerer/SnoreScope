function fresh=extraBackgrounds(escRoot,data,kind,trim)
% Additional speech mixture with a 200 ms offset at 15 dB SNR.
if nargin<4, trim=false; end
root=fileparts(mfilename('fullpath'));
bundle=load(fullfile(root,'rhythmModels.mat'));
load(fullfile(root,'yamnet.mat'),'net');
names=["FemaleSpeech-16-8-mono-3secs.wav","SpeechDFT-16-8-mono-5secs.wav", ...
    "JetAirplane-16-11p025-mono-16secs.wav","MainStreetOne-16-16-mono-12secs.wav"];
bg=cell(size(names));
for k=1:numel(names)
    [w,fs]=audioread(which(names(k))); w=resample(mean(w,2),16000,fs);
    bg{k}=(w-mean(w))/max(std(w),1e-9);
end
speech=[bg{1};bg{2}];
ids=[find(data.label);find(partitionData(data)==3 & ~data.label)];
if trim
    ids=find(data.label); count=11; offset=3200;
else
    count=12; offset=0;
end
n=numel(ids);fresh.ids=ids;
fresh.X=zeros(n,count,3,'single');fresh.E=zeros(n,count,1024,'single');fresh.A=zeros(n,count,512,'single');
for j=1:n
    [x,fs]=audioread(fullfile(escRoot,'audio',data.file(ids(j))));
    x=resample(mean(x,2),16000,fs);
    rs=RandStream('mt19937ar','Seed',859000+kind*1000+j);
    y=piece(speech,rs);
    if kind==2, y=y+piece(bg{3},rs)+piece(bg{4},rs); end
    signal=double(int16(.25*32768*([zeros(3200,1);x;zeros(3200,1)]+y/std(y)*std(x)*10^(-15/20))))/32768;
    for t=1:count
        clip=signal(offset+(t-1)*6400+(1:16000));
        [f,~,e]=extractFeatures(clip,net);
        fresh.Q(j,t,:)=allRhythms(clip,bundle); fresh.X(j,t,:)=f;fresh.E(j,t,:)=e;fresh.A(j,t,:)=acousticProfile(clip);
    end
    if mod(j,100)==0,fprintf('%d / %d\n',j,n);end
end
end
function w=piece(w,rs)
pos=randi(rs,numel(w)-86399);w=w(pos:pos+86399);
w=(w-mean(w))/max(1e-9,std(w));
end
