function extraTests()
% Test additional negative examples if the Audio Toolbox files are installed.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'yamnet.mat'),'net');
load(fullfile(root,'snoreModel.mat'),'model');
names=["Counting-16-44p1-mono-15secs.wav","FemaleSpeech-16-8-mono-3secs.wav", ...
    "NoisySpeech-16-22p5-mono-5secs.wav","RockGuitar-16-44p1-stereo-72secs.wav", ...
    "Laughter-16-8-mono-4secs.wav","Ambiance-16-44p1-mono-12secs.wav", ...
    "WashingMachine-16-44p1-stereo-10secs.wav","MainStreetOne-16-16-mono-12secs.wav"];
for name=names
    path=which(name);
    if isempty(path), fprintf('File missing %s\n',name); continue; end
    [x,fs]=audioread(path);
    x=resample(mean(x,2),16000,fs);
    prev=zeros(1,13); peak=0;
    for i=0:6400:numel(x)-16000
        f=windowFeatures(x(i+(1:16000)),net,model);
        [~,s]=detectSnoring(prev,f,model);
        peak=max(peak,s); prev=f;
    end
    fprintf('%s   score %.4f   alarm %d\n',name,peak,peak>=model.threshold);
end
end
