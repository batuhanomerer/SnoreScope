function T=additionalTest()
% Evaluate the deployed model on eight positive and 340 negative files from fold five.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'snoreModel.mat'),'model');
ids=find(partitionData(data)==3);
T=table(data.file(ids),data.category(ids),data.label(ids),'VariableNames',{'file','category','truth'});
tags={'speech','mixed'};
for kind=1:2
    load(fullfile(root,sprintf('additional%d.mat',kind)),'fresh');
    [ok,idx]=ismember(ids,fresh.ids);
    assert(all(ok));
    part.A=fresh.A(idx,:,:);part.E=fresh.E(idx,:,:);part.X=fresh.X(idx,:,:);
    q=rhythmBank(sprintf('add%d',kind));part.Q=q(idx,:,:);
    score=clipScores(part,model); alarm=score>=model.threshold;
    T.([tags{kind} 'Score'])=score; T.([tags{kind} 'Alarm'])=alarm;
    fprintf('%s | TP %d/%d | FP %d/%d\n',tags{kind},sum(alarm & T.truth),sum(T.truth),sum(alarm & ~T.truth),sum(~T.truth));
end
writetable(T,fullfile(root,'additionalReady.csv'));
end
