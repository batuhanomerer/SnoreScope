function rawCore()
base='../training8/cache/';
esc='../training8/ESC-50-master';nh='../training8/nahum';
load('features.mat','data');load('external.mat','short');
names=["Counting-16-44p1-mono-15secs.wav","NoisySpeech-16-22p5-mono-5secs.wav","Ambiance-16-44p1-mono-12secs.wav","Engine-16-44p1-stereo-20sec.wav","Turbine-16-44p1-mono-22secs.wav","RockGuitar-16-44p1-stereo-72secs.wav","MainStreetOne-16-16-mono-12secs.wav","WashingMachine-16-44p1-stereo-10secs.wav","Rainbow-16-8-mono-114secs.wav"];
for k=1:numel(names)
    [w,fs]=audioread(which(names(k))); bg{k}=resample(mean(w,2),16000,fs);
end
save([base 'bg.mat'],'bg','-v7')
p=dir(fullfile(nh,'**','*.wav'));[ok,id]=ismember(short.file,string({p.name}));assert(all(ok))
for i=1:1000
 [x,fs]=audioread(fullfile(p(id(i)).folder,p(id(i)).name));
 pcm(:,i)=single([zeros(6400,1);resample(mean(x,2),16000,fs);zeros(6400,1)]);
end
save([base 'old10.mat'],'pcm','-v6');clear pcm
pcm=zeros(80000,2000,'single');
for i=1:2000
 [x,fs]=audioread(fullfile(esc,'audio',data.file(i)));
 pcm(:,i)=single(resample(mean(x,2),16000,fs));
end
save([base 'old9.mat'],'pcm','-v6')
end
