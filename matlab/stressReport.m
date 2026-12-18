function results=stressReport(names,truth,scores,model)
root=fileparts(mfilename('fullpath'));
alarm=scores>=model.threshold;
for k=1:2
    fprintf('Trial %d | Detected %d/%d | False alarms %d/%d\n', ...
        k,sum(alarm(truth,k)),sum(truth),sum(alarm(~truth,k)),sum(~truth));
end
results=table(names,truth,scores(:,1),alarm(:,1),scores(:,2),alarm(:,2), ...
    'VariableNames',{'file','truth','score','alarm','noisyScore','noisyAlarm'});
writetable(results,fullfile(root,'stressResults.csv'));
end
