function p=proofScore(x,verify)
% Extract 20 ms band dynamics and a 1 Hz spectrum from the microphone.
x=single(x);n=size(x,2);x=x-mean(x,1);
persistent tap longTap
if isempty(tap)
 tap=single(.5-.5*cos((0:319)'*2*pi/320));
 longTap=single(.5-.5*cos((0:15999)'*2*pi/16000));
end
P=abs(fft(reshape(x,320,50,n).*tap,[],1)).^2;
P=P(2:161,:,:);P=P./max(single(1e-12),mean(sum(P,1),2));
bands=[0 1 2 3 4 6 8 11 15 20 26 32 40 48 58 70 80 90 100 110 120 130 140 150 160];
E=zeros(24,50,n,'single');
for k=1:24,E(k,:,:)=mean(P(bands(k)+1:bands(k+1),:,:),1);end
D=log(E+1e-10);A=log(sum(P,1)+1e-10);
M=(D-mean(D,2))./max(std(D,1,2),.05);
u=(A-mean(A,2))./max(std(A,1,2),.05);
F=[moments(D);moments(A);moments(D-A);mean(M.*u,2)];
for k=[1 4 10],F=[F;mean(M(:,k+1:end,:).*M(:,1:end-k,:),2)];end %#ok<AGROW>
v=abs(fft(x.*longTap,[],1)).^2;
v=reshape(v(2:8001,:),100,80,n);
v=log(v./max(single(1e-12),mean(v,[1 2]))+1e-9);
a=sort(v,1);
Z=[a(10,:,:);a(50,:,:);a(100,:,:)-a(50,:,:);std(v,1,1)];
F=[reshape(F,[],n);reshape(permute(Z,[2 1 3]),[],n)]';
p=zeros(n,size(verify,4));
for k=1:size(p,2),p(:,k)=temporalTree(F,verify(:,:,:,k));end
p(mean(x.^2,1)'<1e-8,:)=0;
end
function s=moments(v)
z=sort(v,2);
s=[mean(v,2);std(v,1,2);z(:,4,:);z(:,25,:);z(:,46,:);z(:,46,:)-z(:,4,:);mean(abs(diff(v,1,2)),2)];
end
