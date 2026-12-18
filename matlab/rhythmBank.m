function q=rhythmBank(name)
% Cached window scores are for fixed offline experiments only.
s=load(fullfile(fileparts(mfilename('fullpath')),'rhythmData.mat'),name);
q=s.(name);
end
