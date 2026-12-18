function [split,groupFold]=partitionData(data)
% Assign files from the same Freesound uploader to one split.
root=fileparts(mfilename('fullpath'));
lic=fileread(fullfile(root,'..','docs','ESC50-LICENSE.txt'));
tokens=regexp(lic,'\[\d+-(\d+)-\w+\.ogg\][^\n]*?people/([^/]+)/','tokens');
ids=cellfun(@(a)str2double(a{1}),tokens);
authors=lower(string(cellfun(@(a)a{2},tokens,'UniformOutput',false)));
[ok,loc]=ismember(data.group,ids);
assert(all(ok),'Missing source ID.');
[~,~,owner]=unique(authors(loc));
owner=owner(:);
split=zeros(size(owner)); groupFold=split;
for k=1:max(owner)
    pick=owner==k;
    focus=pick & data.label;
    if ~any(focus), focus=pick; end
    folds=sort(data.fold(focus));
    % Assign repeated uploaders without inspecting acoustic features.
    fold=folds(1+mod(min(data.group(focus)),numel(folds)));
    groupFold(pick)=fold; split(pick)=max(1,fold-2);
end
assert(all(accumarray(owner,split,[],@min)==accumarray(owner,split,[],@max)));
[~,~,src]=unique(data.group);
assert(all(accumarray(src,split,[],@min)==accumarray(src,split,[],@max)));
end
