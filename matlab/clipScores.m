function [scores,baseline]=clipScores(data,model)
% Apply the live decision rule to every file.
[n,m,~]=size(data.X);
p=reshape(headScore(reshape(data.E,[],1024),reshape(data.A,[],512),model),n,m,6);
scores=zeros(n,1);
assert(isfield(data,'Q') && size(data.Q,1)==n && size(data.Q,2)==m);
q=data.Q;
if size(q,3)==21,q=q(:,:,[1,2+model.fold,8+model.fold,14,15,16+model.fold]);end
assert(size(q,3)==6);
prev=zeros(n,13);baseline=scores;
for t=1:m
    current=[double(data.X(:,t,1)),p(:,t,1),p(:,t,2),p(:,t,3),p(:,t,4),p(:,t,5),p(:,t,6),double(reshape(q(:,t,:),n,6))];
    [~,s,old]=detectSnoring(prev,current,model);
    scores=max(scores,s);
    baseline=max(baseline,old);
    prev=current;
end
end
