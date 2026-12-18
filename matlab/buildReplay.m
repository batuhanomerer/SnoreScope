function data=buildReplay()
% Create a continuous classroom example. No manual labels enter the detector.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'yamnet.mat'),'net');
load(fullfile(root,'snoreModel.mat'),'model');
fs=16000;
files={'1-19111-A-24.wav','5-233312-A-28.wav','1-20545-A-28.wav'};
streams=cell(1,3);
for j=1:3
    [x,rate]=audioread(fullfile(root,'samples',files{j}));
    x=resample(mean(x,2),fs,rate);
    streams{j}=x(1:5*fs);
end
rs=RandStream('mt19937ar','Seed',305);
noise=randn(rs,5*fs,1);
streams{3}=streams{3}+noise*norm(streams{3})/norm(noise)*10^(-15/20);
gap=zeros(fs,1);
x=[streams{1};gap;streams{2};gap;streams{3}];
pcm=int16(x*32768); x=double(pcm)/32768;
ends=fs:6400:numel(x);
prev=zeros(1,13); scores=zeros(size(ends)); alarms=false(size(ends));
for i=1:numel(ends)
    f=windowFeatures(x(ends(i)-fs+1:ends(i)),net,model);
    [alarms(i),scores(i)]=detectSnoring(prev,f,model);
    prev=f;
end
assert(isequal(alarms,scores>=model.threshold));
threshold=model.threshold;
save(fullfile(root,'replay.mat'),'pcm','fs','ends','scores','alarms','threshold','-v7');
data=load(fullfile(root,'replay.mat'));
disp([ends'/fs scores'*100 double(alarms')]);
end
