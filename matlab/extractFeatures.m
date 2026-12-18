function [f,mel,embedding] = extractFeatures(x,net)
% One second of 16 kHz mono audio. Use 96 frames of 25 ms within the first 975 ms.
x=single(x(:));
assert(numel(x)==16000 && all(isfinite(x)),'Expected one second of audio.');
x=x-mean(x);
frames=x((1:400)'+(0:95)*160).*net.window;
mag=abs(fft(frames,512,1));
mel=log(mag(1:257,:).'*net.filters+0.001);
if mean(x.^2)<1e-8
    embedding=zeros(1,1024,'single'); f=[0 0 1]; return
end
% YAMNet depthwise convolution and channel mixing.
a=mel;
for k=1:14
    c=net.conv{k};
    stride=1+ismember(k,[1 3 5 7 13]);
    [h,w,d]=size(a);
    % For even dimensions and stride two, pad only on the bottom and right.
    u=zeros(h+2,w+2,d,'single');
    off=2-stride;
    u((1:h)+off,(1:w)+off,:)=a;
    rows=1:stride:h; cols=1:stride:w;
    z=zeros(numel(rows),numel(cols),numel(c.bias),'single');
    for j=1:3
        for i=1:3
            z=z+u(rows+i-1,cols+j-1,:).*c.w(i,j,:);
        end
    end
    a=max(0,z+reshape(c.bias,1,1,[]));
    if k>1
        m=net.mix{k};
        a=reshape(max(0,reshape(a,[],d)*m.w+m.bias),numel(rows),numel(cols),[]);
    end
end
embedding=mean(reshape(a,[],1024),1);
p=double(1./(1+exp(-(embedding*net.last+net.bias))));
% Zero-based class indices are 38 for snoring and 36 for breathing.
sn=p(39); br=p(37); p([37 39])=0;
f=[sn br max(p)];
end
