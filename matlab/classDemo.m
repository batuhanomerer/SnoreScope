function classDemo()
% Replay the saved 16 kHz PCM and model output without opening a microphone.
root=fileparts(mfilename('fullpath'));
d=load(fullfile(root,'replay.mat'));
ui=dashboard(0,d.threshold);
button=uicontrol(ui.fig,'Style','pushbutton','Units','normalized','Position',[.85 .019 .118 .047],...
 'String','Pause','FontSize',11,'FontWeight','bold','Callback',@control);
ui.footer.Position(3)=.80;
paused=false; elapsed=0; last=-1; timer=tic;
while isgraphics(ui.fig)
    dt=toc(timer);timer=tic;
    if ~paused,elapsed=min(17,elapsed+dt);end
    n=min(numel(d.pcm),floor(elapsed*10)*1600);
    if n~=last
        last=n;
        k=d.ends<=n; vals=d.scores(k);
        if n<80000,source='Cough';elseif n<96000 || (n>=176000 && n<192000),source='Silence';
        elseif n<176000,source='Snoring';else,source='Snoring + noise';end
        label='No alarm';color=[.3 .90 .72];
        if isempty(vals),label='Buffering';elseif vals(end)>=d.threshold,label='Alarm';color=[1 .57 .38];end
        monitorFrame(ui,double(d.pcm(max(1,n-31999):n))/32768,n/d.fs,d.ends(k)/d.fs,vals,[source '    /    ' label],color);
        if elapsed>=17,paused=true;button.String='Replay';end
    end
    pause(.02);
end
    function control(~,~)
        if elapsed>=17,elapsed=0;end
        paused=~paused;
        if paused,button.String='Resume';else,button.String='Pause';end
    end
end
