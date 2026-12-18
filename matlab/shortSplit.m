function [dev,holdout]=shortSplit(names)
% Within each series train on 1 to 350 and evaluate on 351 to 500.
id=str2double(extractBefore(extractAfter(names,"_"),"."));
assert(numel(id)==1000 && all(id>=1 & id<=500));
dev=id<=350; holdout=~dev;
assert(sum(dev)==700 && sum(holdout)==300);
end
