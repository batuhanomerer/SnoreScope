function w=fitRobust(data,use,short,extra,dev,r)
% Label each noisy derivative using the clean window score.
idx=sub2ind([size(data.X,1),size(data.X,2)],r.id,r.t);
Y=repmat(data.label,1,size(data.X,2));
valid=use & (~Y | data.X(:,:,1)>.15);
aug=valid(idx);
X=reshape(data.E,[],1024);
X=[X(valid(:),:);r.E(aug,:)];
y=[Y(valid);data.label(r.id(aug))];
sx=reshape(short.E,[],1024);
sy=repmat(startsWith(short.file,"1_"),size(short.X,2),1);
X=[X;sx]; y=[y;sy];
more=reshape(extra.E(dev,:,:),[],1024);
X=[X;more]; y=[y;true(size(more,1),1)];
w=fitHead(unitRows(X),y,.15);
end
