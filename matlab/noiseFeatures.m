function bank=noiseFeatures(escRoot,nahumRoot,kind,part,total)
% IDs 1 to 2000 are ESC files and 2001 to 3000 are short files.
% Keep source files disjoint across training and evaluation.
if nargin<4, part=1; total=1; end
modelData=load(fullfile(fileparts(mfilename('fullpath')),'snoreModel.mat'),'model');
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'external.mat'),'short');
load(fullfile(root,'yamnet.mat'),'net');
list=dir(fullfile(nahumRoot,'**','*.wav'));
[ok,idx]=ismember(short.file,string({list.name}));
assert(all(ok),'Missing short recording.');
paths=[fullfile(escRoot,'audio',data.file); ...
    fullfile(string({list(idx).folder})',string({list(idx).name})')];
split=partitionData(data); [~,test]=shortSplit(short.file);
assert(ismember(kind,1:4));
ids=find([split==3 & ~data.label;test]);
    if kind==1, bg={loadNoise("MainStreetOne-16-16-mono-12secs.wav")};
    elseif kind==2, bg={loadNoise("WashingMachine-16-44p1-stereo-10secs.wav")};
    elseif kind==3, bg={loadNoise("Rainbow-16-8-mono-114secs.wav")};
    else, bg={}; end
rows=(part:total:numel(ids))'; n=numel(rows);
bank.offset=zeros(n,1); bank.row=rows; bank.ids=ids(rows);
bank.X=zeros(n,3,3,'single'); bank.E=zeros(n,3,1024,'single'); bank.A=zeros(n,3,512,'single');
for h=1:n
    i=rows(h); src=ids(i);
    [x,fs]=audioread(paths(src)); x=resample(mean(x,2),16000,fs);
    rs=RandStream('mt19937ar','Seed',137000+10000*kind+i);
    if src<=numel(data.label)
        start=randi(rs,numel(x)-16000+1); x=x(start:start+15999);
    end
    gain=.25; snrDB=15;
        if kind<=3, w=segment(bg{1},rs);
        else, w=randn(rs,28800,1); snrDB=20; end
    off=randi(rs,12801)-1; bank.offset(h)=off;
    w=(w-mean(w))/max(1e-9,std(w));
    signal=gain*([zeros(off,1);x;zeros(12800-off,1)]+w*std(x)*10^(-snrDB/20));
    signal=double(int16(signal*32768))/32768;
    for t=1:3
        [f,~,e]=extractFeatures(signal((t-1)*6400+(1:16000)),net);
        bank.Q(h,t,:)=rhythmScore(signal((t-1)*6400+(1:16000)),modelData.model.rhythm);
        bank.E(h,t,:)=e; bank.A(h,t,:)=acousticProfile(signal((t-1)*6400+(1:16000)));bank.X(h,t,:)=f;
    end
    if mod(h,200)==0, fprintf('%d/%d\n',h,n);end
end
end
function y=loadNoise(name)
[x,fs]=audioread(which(name));y=resample(mean(x,2),16000,fs);
end
function y=segment(x,rs)
first=randi(rs,numel(x)-28799);y=x(first:first+28799);
end
