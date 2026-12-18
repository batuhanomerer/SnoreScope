function net = prepareWeights(source)
% Convert the official YAMNet weights to MATLAB layout once.
if nargin==0
    source = fullfile(tempdir,'horla-yamnet.h5');
    websave(source,'https://storage.googleapis.com/audioset/yamnet.h5');
end
for k=1:14
    if k==1
        net.conv{k}=block(source,k,'conv','kernel');
    else
        net.conv{k}=block(source,k,'depthwise_conv','depthwise_kernel');
        net.mix{k}=block(source,k,'pointwise_conv','kernel');
    end
end
net.last=h5read(source,'/logits/logits/kernel:0').';
net.bias=h5read(source,'/logits/logits/bias:0').';
hz=(0:256)'*16000/512;
b=linspace(log(1+125/700),log(1+7500/700),66);
net.filters=single(max(0,1-abs(log(1+hz/700)-b(2:end-1))/(b(2)-b(1))));
net.window=single(0.5-0.5*cos(2*pi*(0:399)'/400));
save(fullfile(fileparts(mfilename('fullpath')),'yamnet.mat'),'net');
end
function a=block(file,i,name,key)
p=sprintf('/layer%d/%s',i,name);
w=h5read(file,[p p '/' key ':0']);
readBN=@(v) h5read(file,[p '/bn' p '/bn/' v ':0']);
scale=1./sqrt(readBN('moving_variance')+1e-4);
a.bias=(readBN('beta')-readBN('moving_mean').*scale).';
if strcmp(name,'pointwise_conv')
    a.w=squeeze(w).'.*scale.';
else
    a.w=reshape(permute(w,[4 3 2 1]),3,3,[]).*reshape(scale,1,1,[]);
end
end
