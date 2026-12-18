function results=backgroundTest(escRoot,nahumRoot)
% Reuse the source files with Audio Toolbox backgrounds and fresh white noise.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'snoreModel.mat'),'model');
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'external.mat'),'short');
allNames=[data.file;short.file];
for kind=1:4
    bank=noiseFeatures(escRoot,nahumRoot,kind);
    if kind==1
        ids=bank.ids; scores=zeros(numel(ids),4);
    end
    assert(isequal(bank.ids,ids));
    scores(:,kind)=clipScores(bank,model);
end
results=summaryNoise(allNames(ids),ids>numel(data.label),scores,model);
end
