function a=unitRows(a)
% Normalize each feature vector independently.
a=single(a);
a=a./max(sqrt(sum(a.^2,2)),single(1e-5));
end
