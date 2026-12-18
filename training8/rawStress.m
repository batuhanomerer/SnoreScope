function rawStress(escRoot,nahumRoot)
% Treat all 340 short negatives and 300 short positives identically.
root=pwd;
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'external.mat'),'short');
load(fullfile(root,'yamnet.mat'),'net');
load(fullfile(root,'snoreModel.mat'),'model');
split=partitionData(data); [~,test]=shortSplit(short.file);
names=[data.file(split==3 & ~data.label);short.file(test)];
pos=dir(fullfile(nahumRoot,'**','*.wav'));
[ok,idx]=ismember(short.file(test),string({pos.name}));
assert(all(ok),'Missing short recording.');
paths=[fullfile(escRoot,'audio',data.file(split==3 & ~data.label)); ...
    fullfile(string({pos(idx).folder})',string({pos(idx).name})')];
truth=[false(sum(split==3 & ~data.label),1);true(sum(test),1)];
rng(300); scores=zeros(numel(names),2);
for trial=1:2
    for i=1:numel(names)
        [x,fs]=audioread(paths(i));
        x=resample(mean(x,2),16000,fs);
        if ~truth(i), x=x(32001:48000); end
        if trial==1
            signal=[zeros(6400,1);x;zeros(6400,1)];
        else
            signal=.25*([zeros(3200,1);x;zeros(9600,1)]+.1*std(x)*randn(28800,1));
        end
        pcm(:,i)=single(signal);
    end
    save(sprintf('../training8/cache/old%d.mat',trial-1),'pcm','-v6');
end
end
