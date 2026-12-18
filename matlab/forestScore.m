function p=forestScore(X,A,trees)
% Traverse a tree level for all windows at once.
A=single(A); X=single(X);
P=max(exp(A(:,129:256))-single(.01),0).^2;
Z=P./max(sum(P,2),single(1e-8));
F=[A X Z];
bands=[1 2;3 5;6 12;13 24;25 48;49 80;81 128;1 12;1 24];
for i=1:size(bands,1)
 q=Z(:,bands(i,1):bands(i,2));
 F=[F sum(q,2) max(q,[],2) sum(sqrt(q),2)]; %#ok<AGROW>
end
n=size(F,1);p=zeros(n,1);
for first=1:500:n
 index=first:min(first+499,n); b=F(index,:);count=size(b,1);
 root=1:size(trees,1);
 node=repmat(root,count,1);
 for depth=1:4
  feature=trees(node);
  live=feature>0;
  row=(1:count)';
  value=b(row+count*(max(1,double(feature))-1));
  side=(value>=trees(node+numel(trees)/5));
  child=double(trees(node+(2+double(side))*(numel(trees)/5)));
  dest=root+(child-1)*numel(root);
  node(live)=dest(live);
 end
 p(index)=1./(1+exp(-sum(double(trees(node+4*numel(trees)/5)),2)));
end
p(~any(A,2)|~any(X,2))=0;
end
