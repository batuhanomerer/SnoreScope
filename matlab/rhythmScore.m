function p=rhythmScore(x,net)
% Use 64 ms windows with 20 ms hops and individual FFT bins below 750 Hz.
x=single(x);if isvector(x),x=x(:);end
if isfield(net,'verify'),aux=proofScore(x,net.verify);else,aux=[];end
assert(size(x,1)==16000);
n=size(x,2);x=x-mean(x,1);
persistent taper
if isempty(taper),taper=single(.5-.5*cos((0:1023)'*2*pi/1024));end
s=reshape(x((1:1024)'+(0:46)*320,:),1024,47*n);
a=abs(fft(s.*taper,1024,1)).^2;
a=a(2:513,:);
z=[a(1:48,:);reduce(a(49:144,:),4);reduce(a(145:336,:),12);reduce(a(337:512,:),22)];
z=reshape(z,96,47,n);
z=log1p(1e4*z./max(single(1e-10),mean(sum(z,1),2)));
r=sort(z,2);m=abs(fft(z,[],2));
F=reshape([mean(z,2);std(z,1,2);r(:,6,:);r(:,42,:);mean(abs(diff(z,1,2)),2);mean(m(:,2:4,:),2);mean(m(:,5:10,:),2);mean(m(:,11:22,:),2)],768,n)';
D=envelopeStats(z);
for k=0:2
 W=net.(sprintf('w%d',k));b=net.(sprintf('b%d',k));
 [nf,len,~]=size(z);u=zeros(nf,len+2,n,'single');u(:,2:len+1,:)=z;
 y=zeros(size(W,1),len*n,'single');
 for i=1:3,y=y+W(:,:,i)*reshape(u(:,i:i+len-1,:),nf,[]);end
 z=reshape(max(0,y+b(:)),[],len,n);
 if k<2,z=max(z(:,1:2:end-1,:),z(:,2:2:end,:));end
end
p=1./(1+exp(-(net.out*reshape(mean(z,2),32,n)+net.bias)))';
p=double(p);
for k=1:size(net.tree,4),p(:,end+1)=temporalTree(F,net.tree(:,:,:,k));end
for k=1:size(net.shape,4),p(:,end+1)=temporalTree(D,net.shape(:,:,:,k));end
p(:,end+1)=temporalTree(D,net.control);
p=[p aux];
p(mean(x.^2,1)'<1e-8,:)=0;
end
function a=reduce(a,m)
a=reshape(mean(reshape(a,m,[]),1),size(a,1)/m,[]);
end
