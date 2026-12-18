function data=collectData(root,output)
% Expect meta/esc50.csv and audio/ under ESC-50.
if nargin<2, output='features.mat'; end
meta=readtable(fullfile(root,'meta','esc50.csv'),'TextType','string');
load(fullfile(fileparts(mfilename('fullpath')),'yamnet.mat'),'net');
data.file=meta.filename; data.group=meta.src_file;
data.fold=meta.fold; data.label=meta.category=="snoring";
data.category=meta.category;
data.X=zeros(height(meta),11,3,'single');
data.E=zeros(height(meta),11,1024,'single');
tic
for n=1:height(meta)
    [x,fs]=audioread(fullfile(root,'audio',meta.filename(n)));
    x=resample(mean(x,2),16000,fs);
    for t=1:11
        [f,~,e]=extractFeatures(x((t-1)*6400+(1:16000)),net);
        data.X(n,t,:)=f; data.E(n,t,:)=e;
    end
    if mod(n,50)==0
        fprintf('%d/%d   %.1f s\n',n,height(meta),toc);
    end
end
save(output,'data');
end
