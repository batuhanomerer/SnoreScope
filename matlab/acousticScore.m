function p=acousticScore(A,ac)
X=unitRows(min(4,max(-4,(single(A)-ac.mean)./ac.sd)));
p=zeros(size(X,1),1);
for i=1:500:size(X,1)
 ix=i:min(size(X,1),i+499);
 F=unitRows((1+X(ix,:)*ac.refs').^ac.degree);
 p(ix)=1./(1+exp(-(double(F)*ac.w(1:end-1)+ac.w(end))));
end
p(~any(A,2))=0;
end
