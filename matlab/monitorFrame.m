function monitorFrame(ui,pcm,t,stamps,scores,caption,color)
% Display the last two seconds. No display scaling enters the classifier.
if ~isgraphics(ui.fig),return;end
x=double(pcm(:));x=x(max(1,end-31999):end);
x=[zeros(32000-numel(x),1);x];
set(ui.wave,'YData',x);
lim=max(.003,1.08*max(abs(x)));ylim(ui.wave.Parent,[-lim lim]);
X=oneSided(x(16001:end),16000);
set(ui.fft,'YData',max(-100,20*log10(X(1:4001)+1e-12)));
D=oneSided(x((1:640)'+(0:196)*160),1024);
set(ui.spec,'CData',20*log10(D(1:257,:)+1e-12));
set(ui.state,'String',caption,'ForegroundColor',color);
if isempty(scores)
    set(ui.trace,'XData',[-20 0],'YData',[NaN NaN]); ui.score.String='Score    -- / 100';
else
    times=[stamps(:)'-t 0]; values=100*[scores(:)' scores(end)];
    set(ui.trace,'XData',times,'YData',values);
    ui.score.String=sprintf('Score    %.1f / 100',values(end));
end
if t>0
    [~,ix]=max(X(2:4001));
    peak=sprintf('%d Hz',ix);if max(X(2:4001))<1e-6, peak='--';end
    ui.footer.String=sprintf('%.1f s      /      RMS  %.1f dBFS      /      Peak  %s      /      1 s window      /      400 ms hop',t,20*log10(max(1e-6,sqrt(mean(x(16001:end).^2)))),peak);
else
    ui.footer.String='16 kHz mono    /    1.0 s analysis window    /    400 ms hop';
end
end
function X=oneSided(x,n)
% Periodic Hann window with coherent gain correction.
w=.5-.5*cos((0:size(x,1)-1)'*2*pi/size(x,1));
X=abs(fft(x.*w,n,1))/sum(w); X=X(1:n/2+1,:); X(2:end-1,:)=2*X(2:end-1,:);
end
