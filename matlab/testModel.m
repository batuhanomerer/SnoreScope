function metrics=testModel()
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'snoreModel.mat'),'model');
load(fullfile(root,'acousticData.mat'),'A');
data.A=A(1:numel(data.label),:,:);
split=partitionData(data);
data.Q=rhythmBank('old9');
scores=clipScores(data,model);
for k=2:3
    use=split==k;
    y=data.label(use); pred=scores(use)>=model.threshold;
    tp=sum(y & pred); fp=sum(~y & pred); tn=sum(~y & ~pred); fn=sum(y & ~pred);
    metrics=struct('matrix',[tn fp;fn tp],'accuracy',(tp+tn)/numel(y), ...
        'precision',tp/max(1,tp+fp),'recall',tp/max(1,tp+fn), ...
        'f1',2*tp/max(1,2*tp+fp+fn),'falseAlarmRate',fp/max(1,tn+fp));
    if k==2, disp('Validation'); else, disp('Test'); end
    disp(metrics); disp(metrics.matrix)
end
T=table(data.file,data.category,split,data.label,scores,scores>=model.threshold, ...
    'VariableNames',{'file','category','split','truth','score','alarm'});
writetable(T,fullfile(root,'results.csv'));
end
