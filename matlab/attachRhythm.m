function model=attachRhythm(model,fold)
% Use zero for deployment or 1 to 5 for a held-out ESC fold.
s=load(fullfile(fileparts(mfilename('fullpath')),'rhythmModels.mat'));
model.rhythm=s.net; model.fold=fold;
model.rhythm.verify=s.net.verify(:,:,:,[1,2+fold]);
model.rhythm.tree=s.trees(:,:,:,fold+1);
model.rhythm.shape=s.envelopes(:,:,:,fold+1);
model.rhythm.control=s.envelopes(:,:,:,7);
end
