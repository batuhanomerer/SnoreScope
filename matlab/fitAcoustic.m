function ac=fitAcoustic(A,Z,neg,dev,degree,reg)
% Use only training records and their derivatives for each fold.
pos=find(dev)+numel(neg);
P=[reshape(A(pos,1:3,:),[],512);reshape(Z(pos,:,:),[],512)];
ixNeg=find(neg);
N=[reshape(A(ixNeg,:,:),[],512);reshape(Z(ixNeg,:,:),[],512)];
D=[P;N]; ac.mean=mean(D,1); ac.sd=max(std(D,1,1),single(.005));
X=unitRows(min(4,max(-4,(D-ac.mean)./ac.sd)));
k=numel(pos); ac.degree=degree;
ix=(1:k)+k*mod(0:k-1,8);
ac.refs=X([k+(1:k) 3*k+ix size(P,1)+round(linspace(1,size(N,1),1300))],:);
F=unitRows((1+X*ac.refs').^degree);
ac.w=fitHead(F,[true(size(P,1),1);false(size(N,1),1)],reg);
end
