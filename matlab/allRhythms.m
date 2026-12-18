function q=allRhythms(x,bundle)
net=bundle.net;net.tree=bundle.trees;net.shape=bundle.envelopes(:,:,:,1:6);net.control=bundle.envelopes(:,:,:,7);
q=rhythmScore(x,net);
end
