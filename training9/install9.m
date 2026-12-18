function install9()
src='../training9/cache/';
s=load('rhythmModels.mat');c=load([src 'ctx.mat']);u=load([src 'xgb9.mat']);
s.net.verify=cat(4,u.verify(:,:,:,3),c.context);
save('rhythmModels.mat','-struct','s','-v7');
load('snoreModel.mat','model');model=attachRhythm(model,0);model.version=9;
save('snoreModel.mat','model','-v7');
d=load('rhythmData.mat');names=fieldnames(d);
for j=1:numel(names)
 key=names{j};v=load([src 'V_' key '.mat']);c=load([src 'C_' key '.mat']);
 d.(key)=cat(3,d.(key)(:,:,1:14),v.Q(:,:,3),c.Q);
end
save('rhythmData.mat','-struct','d','-v7');
end
