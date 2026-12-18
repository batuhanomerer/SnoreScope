function [alarm,score,previousScore]=detectSnoring(prev,current,model)
% Require evidence from adjacent windows and use a common decision scale.
assert(model.version==9 && size(prev,2)==13 && size(current,2)==13,'Model v9 and 13 features are required.');
high=max(double(prev),double(current)); low=min(double(prev),double(current));
yam=high(:,1); general=high(:,2); acoustic=high(:,3);
% Normalize each criterion by its own cutoff.
strong=acoustic/.85;
strong(low(:,3)<.30 | general<.005)=0;
mixed=(acoustic+general+.5*yam)/1.30;
mixed(low(:,3)<.25)=0;
agreement=(yam+general+acoustic)/1.70;
agreement(low(:,2)<.20)=0;
steady=general/.90;
steady(low(:,2)<.70 | yam<.60)=0;
% The robust classifier learns from noise-augmented windows.
robust=high(:,4);
base=max([strong,mixed,agreement,steady],[],2);
base(robust<.20 & yam<.20 & acoustic<.995)=0;
% Look for agreement across two sources and two windows.
confirmed=robust/.95;
confirmed(low(:,4)<.30 | general<.60 | low(:,3)<.05)=0;
spectral=acoustic/.75;
spectral(low(:,3)<.10 | robust<.60)=0;
% Require independent acoustic evidence if both windows have weak bass.
standard=max([base,confirmed,spectral],[],2);
weak=high(:,5)<.20;
standard(weak & (acoustic<.10 | (yam<.05 & robust<.75)))=0;
% Detect low frequencies that dominate in both noisy windows.
floorRatio=low(:,5);
neural=general/.90;
neural(floorRatio<.95 | low(:,4)<.70)=0;
shape=acoustic/.40;
shape(floorRatio<.98 | low(:,3)<.30 | robust<.20)=0;
repeated=robust/.60;
repeated(floorRatio<.98 | low(:,4)<.45 | (acoustic<.10 & yam<.50))=0;
original=max([standard,neural,shape,repeated],[],2);
% Compute the version 7 intermediate decision.
% If acoustic evidence is very weak, require general support in both windows.
original(acoustic<.01 & low(:,2)<.40 & (general<.95 | low(:,4)<.80))=0;
% Require stronger confirmation when both bass and acoustic support are weak.
original(high(:,5)<.25 & acoustic<.10 & high(:,6)<.10 & yam<.70 & general<.95)=0;
% Trees trained on the development participants.
tree=high(:,6);
voice=tree/.60;
voice(yam<.60 | general<.85 | robust<.97 | low(:,2)<.05)=0;
% Check for moderate bass energy in both spectra.
balanced=general/.90;
balanced(tree<.20 | yam<.10 | robust<.85 | high(:,5)>.70 | floorRatio<.30 | low(:,4)<.05)=0;
% Require support from both windows when low frequencies dominate.
bass=tree/.50;
bass(high(:,5)<.95 | floorRatio<.90 | low(:,6)<.25 | robust<.10)=0;
% Two tree ensembles confirm weak but persistent snoring.
joint=tree/.40;
joint(low(:,6)<.05 | high(:,7)<.4 | low(:,7)<.2 | low(:,4)<.1 | floorRatio<.4 | yam<.15)=0;
previousScore=min(1,.90*max([original,voice,balanced,bass,joint],[],2));
% Check temporal patterns and envelope evidence.
cnn=high(:,8); motion=high(:,9); envelope=high(:,10); sleep=high(:,11);
minCnn=low(:,8); minMotion=low(:,9); minEnvelope=low(:,10);
support=high(:,7);
score=previousScore;
score(robust<.45 & cnn<.35)=0;
% Combine two feature families across consecutive windows.
lowBand=high(:,5)>=.90 & tree+support>=.85;
persistentShape=minCnn>=.90 & low(:,7)+minMotion>=1;
strongNeural=motion+tree>=.90 & general+robust>=1.95;
treeSupport=tree>=.80 & yam>=.05;
coherent=minCnn+minMotion>=1.40 & general>=.95;
consistent=(lowBand | persistentShape | strongNeural | treeSupport | coherent) ...
    & cnn>=.40 & minCnn+minMotion>=.15;
matched=(support>=.80 & minEnvelope>=.80) | (minCnn>=.90 & tree+envelope>=1.55) ...
    | (low(:,2)>=.40 & support+motion>=1.40);
matched=matched & minCnn+minMotion+minEnvelope>=.30 & envelope>=.20;
extra=consistent | matched;
score(extra)=max(score(extra),.90+.10*cnn(extra));
score(envelope<.02 & sleep<.04 & general<.95 & acoustic<.90)=0;
% These trees use microphone input alone.
previousScore=score;
level=high(:,12); context=high(:,13); minContext=low(:,13);
% Seek extra support for quiet breathing or unstable spectra.
verified=(level+sleep+motion>=.80 | tree+motion>=.30 | acoustic>=.80) ...
    & (level+envelope+sleep>=.95 | cnn+sleep>=.40) ...
    & (level+context+motion>=1.95 | acoustic>=.75 | high(:,5)>=.95 | yam+high(:,5)>=1);
score(~verified)=0;
% Recover candidates with temporal support in both windows.
recover=(context+minContext+cnn>=2.4 & envelope>=.85) ...
    | (cnn+motion>=.30 & general+context+level>=2.35 & context>=.75 & minCnn+minMotion+minEnvelope+minContext>.50);
score(recover)=max(score(recover),.90+.10*context(recover));
alarm=score>=model.threshold;
end
