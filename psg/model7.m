function model7()
load('features.mat','data'); [sp,fold]=partitionData(data);
for k=0:5
 t=load(sprintf('../psg/cache/forest%d.mat',k));
 supportTrees(:,:,:,k+1)=t.trees;
 t=load(sprintf('../psg/cache/strict%d.mat',k));
 trees(:,:,:,k+1)=t.trees;
 if k==0,trainingRows(:,1)=sp==1;else, trainingRows(:,k+1)=fold~=k;end
end
save('psgTrees.mat','trees','supportTrees','trainingRows','-v7');
load('snoreModel.mat','model');model.version=7;model.supportTrees=supportTrees(:,:,:,1);model.trees=trees(:,:,:,1);
save('snoreModel.mat','model','-v7');
end
