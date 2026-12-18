function recall=externalTest()
% Use the first 350 clips per series for training and the last 150 for comparison.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'external.mat'),'short');
load(fullfile(root,'snoreModel.mat'),'model');
load(fullfile(root,'acousticData.mat'),'A');
short.A=A(end-numel(short.file)+1:end,1:3,:);
[~,holdout]=shortSplit(short.file);
short.Q=rhythmBank('old10');
scores=clipScores(short,model);
alarm=scores>=model.threshold;
recall=mean(alarm(holdout));
fprintf('Short comparison set %d/%d\n',sum(alarm(holdout)),sum(holdout));
T=table(short.file(holdout),scores(holdout),alarm(holdout),'VariableNames',{'file','score','alarm'});
writetable(T,fullfile(root,'externalResults.csv'));
end
