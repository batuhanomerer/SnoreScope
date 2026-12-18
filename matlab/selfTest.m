function selfTest()
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'yamnet.mat'),'net');
load(fullfile(root,'snoreModel.mat'),'model');
blank=windowFeatures(zeros(16000,1),net,model);
assert(~detectSnoring(blank,blank,model));
assert(~detectSnoring(blank,ones(1,13),model),'A single window must not trigger an alarm.');
[x,fs]=audioread(fullfile(root,'..','android','app','src','main','res','raw','alarm.wav'));
assert(fs==16000);
% One peak is insufficient. Require confirmation across windows.
assert(detectSnoring([0 .10 .15 .40 .5 0 0 0 0 .1 .1 1 1],[0 .70 .20 .98 .5 0 0 0 0 .1 .1 1 1],model));
assert(~detectSnoring([0 .10 .15 .02 .5 0 0 0 0 .1 .1 1 1],[0 .70 .20 .98 .5 0 0 0 0 .1 .1 1 1],model));
assert(~detectSnoring([0 .01 .80 .01 .5 0 0 0 0 .1 .1 1 1],[0 .01 .92 .02 .5 0 0 0 0 .1 .1 1 1],model));
% Bass alone cannot trigger the alarm.
assert(~detectSnoring([0 0 0 0 1 0 0 0 0 .1 .1 1 1],[0 0 0 0 1 0 0 0 0 .1 .1 1 1],model));
assert(detectSnoring([0 .15 .15 .5 .99 0 0 0 0 .1 .1 1 1],[0 .25 .2 .7 .99 0 0 0 0 .1 .1 1 1],model));
assert(~detectSnoring([0 .15 .15 .5 .5 0 0 0 0 .1 .1 1 1],[0 .25 .2 .7 .99 0 0 0 0 .1 .1 1 1],model));
assert(~detectSnoring([.45 .91 .01 .99 .05 0 0 0 0 .1 .1 1 1],[.95 .97 .01 .99 .04 0 0 0 0 .1 .1 1 1],model));
assert(detectSnoring([.10 .30 .01 .20 .4 .6 0 0 0 .1 .1 1 1],[.70 .90 .01 .99 .5 .8 0 0 0 .1 .1 1 1],model));
assert(~detectSnoring([0 0 0 0 .99 1 0 0 0 .1 .1 1 1],[0 0 0 0 .99 1 0 0 0 .1 .1 1 1],model));
% The adjacent window must provide supporting evidence.
a=[0 .1 0 .2 .95 .6 .4 .8 .4 .5 .5 1 1];
assert(detectSnoring(a,a,model));assert(~detectSnoring(blank,a,model));
weak=[.8 .99 .03 .99 .60 .05 .1 .1 .05 .06 .08 .1 .1];
[alarm,~,prior]=detectSnoring(weak,weak,model);
assert(~alarm && prior>=model.threshold);
prev=blank;
for i=0:4
    f=windowFeatures(x(mod((1:16000)+i*6400-1,numel(x))+1),net,model);
    assert(~detectSnoring(prev,f,model),'Alarm audio triggered a snoring decision.');
    prev=f;
end
disp('Silence, isolated peak and alarm feedback checks passed.');
testClips();
end
