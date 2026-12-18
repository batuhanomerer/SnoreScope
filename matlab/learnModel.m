function model=learnModel(data,use,short,extra,dev)
% Combine scores and the low-band ratio in a single rule.
% Use reference recordings from the current training split only.
if nargin<5, [dev,~]=shortSplit(extra.file); end
keep=use & (~data.label | data.X(:,:,1)>0.15);
Y=repmat(data.label,1,size(data.X,2));
X=reshape(data.E,[],1024);
assert(all(startsWith(short.file,"0_")|startsWith(short.file,"1_")));
sx=reshape(short.E,[],1024);
sy=repmat(startsWith(short.file,"1_"),size(short.X,2),1);
model.version=9;
model.reg=0.15;
model.threshold=0.90;
model.w=fitHead(unitRows([X(keep(:),:);sx]),[Y(keep);sy],model.reg);
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'psgTrees.mat'),'trees','supportTrees','trainingRows');
ix=find(all(trainingRows==use(:),1));
assert(isscalar(ix),'Retrain trees for this split.');
model=attachRhythm(model,ix-1);
model.trees=trees(:,:,:,ix);model.supportTrees=supportTrees(:,:,:,ix);
load(fullfile(root,'acousticData.mat'),'A','Z');
assert(size(A,1)==numel(use)+numel(dev) && size(Z,1)==size(A,1));
load(fullfile(root,'robustData.mat'),'r');
model.robust=fitRobust(data,use,short,extra,dev,r);
model.ac=fitAcoustic(A,Z,use & ~data.label,dev,10,.001);
end
