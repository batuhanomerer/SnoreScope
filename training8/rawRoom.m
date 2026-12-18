function rawRoom(kind)
escRoot='../training8/ESC-50-master';
% Use the predefined additional mixture on long comparison files.
root=pwd;
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'snoreModel.mat'),'model');
load(fullfile(root,'yamnet.mat'),'net');
files=["MainStreetOne-16-16-mono-12secs.wav","WashingMachine-16-44p1-stereo-10secs.wav","Rainbow-16-8-mono-114secs.wav"];
bg=cell(1,3);
for k=1:3
    [w,fs]=audioread(which(files(k)));
    bg{k}=resample(mean(w,2),16000,fs);
end
ids=find(partitionData(data)==3);
truth=data.label(ids); scores=zeros(numel(ids),1);
for j=1:numel(ids)
    [x,fs]=audioread(fullfile(escRoot,'audio',data.file(ids(j))));
    x=resample(mean(x,2),16000,fs);
    rs=RandStream('mt19937ar','Seed',523000+j);
    y=zeros(size(x));
    for k=1:3
        pos=randi(rs,numel(bg{k})-79999);
        w=bg{k}(pos:pos+79999);
        y=y+(w-mean(w))/max(std(w),1e-9);
    end
    if kind==1
        ix=find(find(data.label)==ids(j));
        if isempty(ix), ix=j+40;end
        rs=RandStream('mt19937ar','Seed',451000+80+ix);
        pos=randi(rs,numel(bg{3})-79999);
        y=bg{3}(pos:pos+79999); y=y-mean(y);
    end
    signal=double(int16(.25*32768*(x+y/std(y)*std(x)*10^(-15/20))))/32768;
    pcm(:,j)=single(signal);
end
save(sprintf('../training8/cache/old%d.mat',7+kind),'pcm','-v6');
end
