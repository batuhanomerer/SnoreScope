function model=trainModel()
% Keep ESC splits fixed for comparisons with earlier releases.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'support.mat'),'short');
ext=load(fullfile(root,'external.mat'),'short');
split=partitionData(data);
model=learnModel(data,split==1,short,ext.short);
save(fullfile(root,'snoreModel.mat'),'model');
fprintf('ESC training %d | Extra training %d + 700 short | Validation %d | Test %d | Threshold %.2f\n', ...
    sum(split==1),numel(short.file),sum(split==2),sum(split==3),model.threshold);
end
