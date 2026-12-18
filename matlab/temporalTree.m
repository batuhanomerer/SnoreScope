function p=temporalTree(F,trees)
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
end
