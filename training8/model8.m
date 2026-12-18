function model8()
base='../training8/cache/';
net=load([base 'cnn.mat']);x=load([base 'xgb8.mat']);trees=x.tree8;
q=load([base 'shape8.mat']);envelopes=q.tree8;
save('rhythmModels.mat','net','trees','envelopes','-v7')
data=struct();
for file=dir([base 'B_*.mat'])'
 name=file.name(3:end-4);if ~startsWith(name,{'old','add','time'}),continue;end
 q=load([base file.name]);data.(name)=q.Q;
end
assert(numel(fieldnames(data))==15);
save('rhythmData.mat','-struct','data','-v7')
% Run install9 next to add the new trees.
if exist('proofScore','file'),return;end
load('snoreModel.mat','model');model=attachRhythm(model,0);model.version=8;
save('snoreModel.mat','model','-v7')
end
