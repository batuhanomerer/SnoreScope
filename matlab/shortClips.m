function short=shortClips(folder)
% Pad a one-second clip with 400 ms of silence on each side.
% Treat every file as a separate observation.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'yamnet.mat'),'net');
list=dir(fullfile(folder,'**','*.wav'));
n=numel(list);
assert(n>0,'No WAV file found.');
short.X=zeros(n,3,3,'single'); short.E=zeros(n,3,1024,'single');
short.file=string({list.name})';
for i=1:n
    [x,fs]=audioread(fullfile(list(i).folder,list(i).name));
    x=resample(mean(x,2),16000,fs);
    assert(abs(numel(x)-16000)<=160,'Expected a one-second clip.');
    x=[zeros(6400,1);x(:);zeros(6560,1)];
    for j=1:3
        [f,~,e]=extractFeatures(x((j-1)*6400+(1:16000)),net);
        short.X(i,j,:)=f; short.E(i,j,:)=e;
    end
end
end
