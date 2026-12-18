function prepareRobust(escRoot)
% Add backgrounds to clean windows and retain the source ID.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'yamnet.mat'),'net');
names=["Counting-16-44p1-mono-15secs.wav","NoisySpeech-16-22p5-mono-5secs.wav","Ambiance-16-44p1-mono-12secs.wav","Engine-16-44p1-stereo-20sec.wav","Turbine-16-44p1-mono-22secs.wav"];
bg=cell(size(names));
for k=1:numel(names)
    [w,fs]=audioread(which(names(k))); bg{k}=resample(mean(w,2),16000,fs);
end
ids=[repmat(find(data.label),4,1);find(~data.label)];
n=sum(data.label)*4*11+sum(~data.label);
r.id=zeros(n,1);r.t=zeros(n,1);r.E=zeros(n,1024,'single');
row=0;
for i=1:numel(ids)
    j=ids(i); rs=RandStream('mt19937ar','Seed',731000+i);
    [x,fs]=audioread(fullfile(escRoot,'audio',data.file(j)));
    x=resample(mean(x,2),16000,fs);
    if data.label(j)
        choice=ceil(i/sum(data.label)); frames=1:11;
    else
        choice=randi(rs,4); frames=randi(rs,11);
    end
    if choice==1
        y=piece(bg{1},rs);
    elseif choice==2
        y=piece(bg{2},rs)+piece(bg{3},rs)+piece(bg{4},rs);
    elseif choice==3
        y=piece(bg{1},rs)+piece(bg{5},rs);
    else
        y=filter(1,[1,-.95],randn(rs,80000,1));
    end
    db=9+12*rand(rs);
    gain=10^(-rand(rs));
    signal=double(int16(gain*32768*(x+y/std(y)*std(x)*10^(-db/20))))/32768;
    for t=frames
        row=row+1;
        [~,~,e]=extractFeatures(signal(6400*(t-1)+(1:16000)),net);
        r.id(row)=j;r.t(row)=t;r.E(row,:)=e;
    end
    if mod(i,400)==0,fprintf('%d/%d\n',i,numel(ids));end
end
save(fullfile(root,'robustData.mat'),'r','-v7');
end
function w=piece(w,rs)
if numel(w)<80000,w=repmat(w,ceil(80000/numel(w)),1);end
pos=randi(rs,numel(w)-79999);w=w(pos:pos+79999);
w=(w-mean(w))/max(1e-9,std(w));
end
