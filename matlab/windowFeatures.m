function [f,mel]=windowFeatures(x,net,model)
% Use the same classifier for live input and WAV files.
[raw,mel,e]=extractFeatures(x,net);
f=[raw(1),headScore(e,acousticProfile(x),model),rhythmScore(x,model.rhythm)];
end
