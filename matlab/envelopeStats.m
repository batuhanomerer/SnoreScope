function F=envelopeStats(z)
% Band energy, peak ratios and temporal envelope similarity.
n=size(z,3);p=max(expm1(z),0);
ranges=[1 96;1 4;5 10;11 19;20 32;33 48;49 56;57 72;73 80;81 88;89 96;1 24;25 72];
E=zeros(13,47,n,'single');pk=E;
for k=1:13
 u=p(ranges(k,1):ranges(k,2),:,:);
 E(k,:,:)=sum(u,1);pk(k,:,:)=max(u,[],1);
end
v=log1p(E);a=(v-mean(v,2))./max(std(v,1,2),single(.05));
r=mean(a.*a(1,:,:),2);
for k=[1 2 4 8 12 16]
 r=[r;mean(a(:,1:end-k,:).*a(:,1+k:end,:),2)]; %#ok<AGROW>
end
q=p./max(single(.1),E(1,:,:));df=diff(sqrt(q),1,2);
D=[sum(sqrt(q),1);max(q,[],1);sqrt(sum(q.^2,1));log1p(pk(1,:,:))];
L=[sum(df.^2,1);sum(abs(df),1)];
F=reshape([stats(v);stats(v-v(1,:,:));stats(pk./(E+.1));r;stats(D);stats(L)],[],n)';
end
function y=stats(x)
s=sort(x,2);
y=[mean(x,2);std(x,1,2);s(:,5,:);s(:,24,:);s(:,43,:);mean(abs(diff(x,1,2)),2)];
end
