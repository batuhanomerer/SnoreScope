function T=roomTest(escRoot,scenario)
% Measure false alarms and sensitivity on the same 348 files.
if nargin<2, scenario="mixed"; end
scenario=string(scenario);
assert(ismember(scenario,["mixed","speech"]));
if scenario=="speech", resultFile='speechResults.csv'; else, resultFile='roomResults.csv'; end
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'features.mat'),'data');
load(fullfile(root,'snoreModel.mat'),'model');
load(fullfile(root,'yamnet.mat'),'net');
files=["MainStreetOne-16-16-mono-12secs.wav","WashingMachine-16-44p1-stereo-10secs.wav","Rainbow-16-8-mono-114secs.wav"];
bg=cell(1,3);
for k=1:3
    [w,fs]=audioread(which(files(k)));
    bg{k}=resample(mean(w,2),16000,fs);
end
ids=find(partitionData(data)==3);
truth=data.label(ids); scores=zeros(numel(ids),1);
for j=1:numel(ids)
    [x,fs]=audioread(fullfile(escRoot,'audio',data.file(ids(j))));
    x=resample(mean(x,2),16000,fs);
    if scenario=="speech"
        % Reuse the speech excerpt from longNoiseFeatures for positives.
        ix=find(find(data.label)==ids(j));
        if isempty(ix), ix=j+sum(data.label); end
        rs=RandStream('mt19937ar','Seed',451000+2*sum(data.label)+ix);
        pos=randi(rs,numel(bg{3})-79999);
        y=bg{3}(pos:pos+79999); y=y-mean(y);
    else
        rs=RandStream('mt19937ar','Seed',523000+j);
        y=zeros(size(x));
        for k=1:3
            pos=randi(rs,numel(bg{k})-79999);
            w=bg{k}(pos:pos+79999);
            y=y+(w-mean(w))/max(std(w),1e-9);
        end
    end
    signal=double(int16(.25*32768*(x+y/std(y)*std(x)*10^(-15/20))))/32768;
    prev=zeros(1,13);
    for t=1:11
        f=windowFeatures(signal((t-1)*6400+(1:16000)),net,model);
        [~,s]=detectSnoring(prev,f,model);
        scores(j)=max(scores(j),s); prev=f;
    end
    if mod(j,50)==0, fprintf('%d / %d\n',j,numel(ids)); end
end
alarm=scores>=model.threshold;
T=table(data.file(ids),data.category(ids),truth,scores,alarm,'VariableNames',{'file','category','truth','score','alarm'});
writetable(T,fullfile(root,resultFile));
fprintf('%s | TP %d/%d | FP %d/%d\n',scenario,sum(alarm & truth),sum(truth),sum(alarm & ~truth),sum(~truth));
end
