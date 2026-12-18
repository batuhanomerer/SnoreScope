function results=summaryNoise(names,truth,scores,model)
% Rows identify sources and columns identify backgrounds.
root=fileparts(mfilename('fullpath'));
alarm=scores>=model.threshold;
conditions=["Street","Washing machine","Speech","New white noise"];
results=table(names,truth,'VariableNames',{'file','truth'});
tags={'street','washer','speech','white'};
for k=1:numel(tags)
    fprintf('%s | TP %d/%d | FP %d/%d\n',conditions(k),sum(alarm(truth,k)),sum(truth),sum(alarm(~truth,k)),sum(~truth));
    results.([tags{k} 'Score'])=scores(:,k);
    results.([tags{k} 'Alarm'])=alarm(:,k);
end
writetable(results,fullfile(root,'noiseResults.csv'));
end
