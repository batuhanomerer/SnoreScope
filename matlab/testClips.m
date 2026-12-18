function testClips()
% Test sample files without a phone or speaker.
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'yamnet.mat'),'net');
load(fullfile(root,'snoreModel.mat'),'model');
list=dir(fullfile(root,'samples','*.wav'));
assert(~isempty(list),'Sample WAV files missing.');
for k=1:numel(list)
    [x,fs]=audioread(fullfile(list(k).folder,list(k).name));
    x=resample(mean(x,2),16000,fs);
    prev=zeros(1,13); peak=0; first=NaN;
    for offset=0:6400:numel(x)-16000
        f=windowFeatures(x(offset+(1:16000)),net,model);
        [alarm,score]=detectSnoring(prev,f,model);
        if alarm && isnan(first), first=offset/16000+1; end
        peak=max(peak,score); prev=f;
    end
    if isnan(first)
        msg='No alarm';
    else
        msg=sprintf('Alarm (%.1f s)',first);
    end
    fprintf('%s   %s   Peak score %.1f/100\n',list(k).name,msg,100*peak);
end
end
