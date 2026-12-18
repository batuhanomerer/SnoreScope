function p=headScore(embedding,A,model)
% Two logistic heads share an embedding alongside the acoustic model.
X=unitRows(embedding);
W=[model.w,model.robust];
q=1./(1+exp(-(double(X)*W(1:end-1,:)+W(end,:))));
q(~any(X,2),:)=0;
% Undo the logarithm and offset for 90th percentile amplitudes.
% The first 12 band centers span 31.25 to 375 Hz. This is a feature ratio.
amplitude=max(exp(double(A(:,129:256)))-.01,0);
power=amplitude.^2;
ratio=sum(power(:,1:12),2)./max(1e-8,sum(power,2));
ratio(~any(A,2))=0;
p=[q(:,1),acousticScore(A,model.ac),q(:,2),ratio,forestScore(X,A,model.trees),forestScore(X,A,model.supportTrees)];
end
