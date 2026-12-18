function f=acousticProfile(x)
% Relative spectral peaks and changes, with low-energy frames suppressed.
x=single(x(:)); x=x-mean(x);
persistent taper
if isempty(taper), taper=single(.5-.5*cos((0:511)'*2*pi/512)); end
S=abs(fft(x((1:512)'+(0:96)*160).*taper,512,1));
S=S(2:241,:);
A=[S(1:64,:);squeeze(mean(reshape(S(65:144,:),2,40,97),1));squeeze(mean(reshape(S(145:240,:),4,24,97),1))];
energy=sum(A.^2,1);
ix=energy>.03*max(energy);
if nnz(ix)<4 || mean(x.^2)<1e-8, f=zeros(1,512,'single'); return; end
% Use a soft logarithmic floor and estimate noise per band.
s=sort(A,2); floorA=s(:,15);
B=max(A-.9*floorA,0);
power=sqrt(max(energy));
B=log(.01+B/power);
Y=B(:,ix);
peak=sort(Y,2);
peak=peak(:,ceil(.90*size(Y,2)));
D=abs(diff(B,1,2));
D=D(:,ix(1:end-1)&ix(2:end));
if isempty(D), D=zeros(128,1,'single'); end
f=[mean(Y,2);peak;std(Y,1,2);mean(D,2)]';
end
