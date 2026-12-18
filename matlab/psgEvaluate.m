function T=psgEvaluate(source,group)
% Reset for each record. Both versions receive identical PCM windows.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'snoreModel.mat'),'model');
T=table;
for s=[1 2 0]
 for steps=[3 11]
  load(fullfile(source,sprintf('%s_%d_%d.mat',group,s,steps)),'bank','pcm');
  N=size(bank.E,1);half=N/2;
  assert(half==80 || half==70 || half==100 || half==145);
  if ~isfield(bank,'Q')
   bank.Q=zeros(N,steps,6,'single');
   for t=1:steps
    bank.Q(:,t,:)=reshape(rhythmScore(pcm((t-1)*6400+(1:16000),:),model.rhythm),N,1,6);
   end
  end
  [score,old]=clipScores(bank,model);
  alarm=score>=model.threshold; baseline=old>=model.threshold;
  event=(1:N)'<=half;
  person=1+floor(mod((1:N)'-1,half)/5)+16*strcmp(group,'blind')+32*strcmp(group,'next')+46*strcmp(group,'final')+106*strcmp(group,'held');
  sample=mod((1:N)'-1,5)+1;
  tags=["ambient","speech","mixed"];
  scenario=repmat(tags(s+1),N,1); seconds=repmat(1+4*(steps==11),N,1);
  T=[T;table(person,sample,scenario,seconds,event,baseline,alarm,old,score)]; %#ok<AGROW>
  fprintf('%s %d %d s | Previous %d / %d | Current %d / %d\n',group,s,seconds(1),sum(baseline&event),sum(baseline&~event),sum(alarm&event),sum(alarm&~event));
 end
end
writetable(T,fullfile(root,['horla9_' group '.csv']));
end
