function prepareShortSets(khanRoot,nahumRoot)
% Search each root recursively for WAV files. Do not retain raw audio.
base=fileparts(mfilename('fullpath'));
short=shortClips(khanRoot);
assert(sum(startsWith(short.file,"0_"))==500 && sum(startsWith(short.file,"1_"))==500 && numel(short.file)==1000);
save(fullfile(base,'support.mat'),'short','-v7');
short=shortClips(nahumRoot);
shortSplit(short.file);
save(fullfile(base,'external.mat'),'short','-v7');
end
