function C=crossValidate(escRoot)
% Group ESC files by uploader and short files by consecutive ID blocks.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'support.mat'),'short');
ext=load(fullfile(root,'external.mat'),'short');
load(fullfile(root,'acousticData.mat'),'A');
data.A=A(1:numel(data.label),:,:);
ext.short.A=A(numel(data.label)+1:end,1:3,:);
[~,fold]=partitionData(data);
data.Q=rhythmBank('old9');ext.short.Q=rhythmBank('old10');
if nargin>0
    bank=longNoiseFeatures(escRoot,data);
    mixed=mixedFeatures(escRoot,data);
    save(fullfile(root,'mixedNoise.mat'),'mixed','-v7');
    save(fullfile(root,'longNoise.mat'),'bank','-v7');
else
    load(fullfile(root,'longNoise.mat'),'bank');
    load(fullfile(root,'mixedNoise.mat'),'mixed');
end
if isfield(bank,'Q') && isfield(mixed,'Q')
    bank.Q=cat(1,bank.Q,mixed.Q);
else
    bank.Q=rhythmBank('old11');
end
bank.A=cat(1,bank.A,mixed.A);
bank.X=cat(1,bank.X,mixed.X);
bank.E=cat(1,bank.E,mixed.E);
% Evaluate two additional conditions and shifted versions of the same mixtures.
extraScores=nan(sum(data.label),2);timingScores=extraScores;
extraBank=cell(1,2);timingBank=cell(1,2);
extraNegative=zeros(sum(fold==5 & ~data.label),2);
ready=load(fullfile(root,'snoreModel.mat'),'model');
for kind=1:2
    file=fullfile(root,sprintf('additional%d.mat',kind));
    timingFile=fullfile(root,sprintf('timing%d.mat',kind));
    if nargin>0
        timed=extraBackgrounds(escRoot,data,kind,true);
        save(timingFile,'timed','-v7');
        fresh=extraBackgrounds(escRoot,data,kind);
        save(file,'fresh','-v7');
    else
        load(file,'fresh');load(timingFile,'timed');
    end
    if ~isfield(timed,'Q'),timed.Q=rhythmBank(sprintf('time%d',kind));end
    if ~isfield(fresh,'Q'),fresh.Q=rhythmBank(sprintf('add%d',kind));end
    assert(isequal(timed.ids,find(data.label)));
    timingBank{kind}=timed;
    assert(isequal(fresh.ids,[find(data.label);find(fold==5 & ~data.label)]));
    extraBank{kind}=subset(fresh,data.label(fresh.ids));
    extraNegative(:,kind)=clipScores(subset(fresh,~data.label(fresh.ids)),ready.model);
end
longFold=repmat(fold(data.label),5,1);
longScores=nan(size(longFold));
id=str2double(extractBefore(extractAfter(ext.short.file,"_"),"."));
blocks=ceil(id/100);
scores=nan(size(fold)); shortScores=nan(size(blocks));
for k=1:5
    holdout=fold==k; testShort=blocks==k;
    model=learnModel(data,~holdout,short,ext.short,~testShort);
    scores(holdout)=clipScores(subset(data,holdout),model);
    shortScores(testShort)=clipScores(subset(ext.short,testShort),model);
    inFold=longFold==k;
    longScores(inFold)=clipScores(subset(bank,inFold),model);
    for kind=1:2
        rows=fold(data.label)==k;
        timingScores(rows,kind)=clipScores(subset(timingBank{kind},rows),model);
        extraScores(rows,kind)=clipScores(subset(extraBank{kind},rows),model);
    end
    fprintf('Fold %d complete.\n',k);
end
assert(all(isfinite([scores;shortScores;longScores;timingScores(:);extraScores(:)])));
longScores=reshape(longScores,[],5);
L=table(data.file(data.label),fold(data.label),'VariableNames',{'file','fold'});
tags={'street','washer','speech','white','mixed'};
for j=1:5
    fired=longScores(:,j)>=model.threshold;
    L.([tags{j} 'Score'])=longScores(:,j);
    L.([tags{j} 'Alarm'])=fired;
    fprintf('%s %d/%d\n',tags{j},sum(fired),numel(fired));
end
writetable(L,fullfile(root,'longValidation.csv'));
D=L(:,1:2);
for j=1:2
    tag={'speech','mixed'}; fired=timingScores(:,j)>=model.threshold;
    D.([tag{j} 'Score'])=timingScores(:,j);D.([tag{j} 'Alarm'])=fired;
    fprintf('Cropped %s %d/%d\n',tag{j},sum(fired),numel(fired));
end
writetable(D,fullfile(root,'timingResults.csv'));
idx=[find(data.label);find(fold==5 & ~data.label)];
F=table(data.file(idx),data.label(idx),fold(idx),'VariableNames',{'file','truth','fold'});
for kind=1:2
    s=[extraScores(:,kind);extraNegative(:,kind)];
    fired=s>=model.threshold;
    label={'speech','mixed'};
    F.([label{kind} 'Score'])=s;
    F.([label{kind} 'Alarm'])=fired;
    fprintf('Extra %s | CV TP %d/%d | Deployed FP %d/%d\n',label{kind},sum(fired & F.truth),sum(F.truth),sum(fired & ~F.truth),sum(~F.truth));
end
writetable(F,fullfile(root,'additionalResults.csv'));
alarm=scores>=model.threshold;
C=accumarray([1+double(data.label),1+double(alarm)],1,[2 2]);
disp('Rows = actual class, columns = predicted class (0 or 1)'); disp(C)
fprintf('ESC sensitivity %.4f | False alarms %.5f\n',C(2,2)/sum(C(2,:)),C(1,2)/sum(C(1,:)));
shortAlarm=shortScores>=model.threshold;
fprintf('Short clips %d/%d\n',sum(shortAlarm),numel(shortAlarm));
T=table(data.file,data.category,fold,data.label,scores,alarm, ...
    'VariableNames',{'file','category','fold','truth','score','alarm'});
writetable(T,fullfile(root,'crossValidation.csv'));
U=table(ext.short.file,blocks,shortScores,shortAlarm,'VariableNames',{'file','fold','score','alarm'});
writetable(U,fullfile(root,'shortValidation.csv'));
end
function part=subset(data,held)
part.Q=data.Q(held,:,:);part.X=data.X(held,:,:); part.E=data.E(held,:,:); part.A=data.A(held,:,:);
end
