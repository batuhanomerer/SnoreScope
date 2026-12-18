function ui=dashboard(port,threshold)
% One monitor for the live receiver and classroom replay.
if nargin<2,threshold=.90;end
bg=[.035 .055 .092]; face=[.066 .097 .148]; ink=[.92 .96 1]; muted=[.61 .70 .81];
cyan=[.23 .83 1];green=[.3 .90 .72];apricot=[1 .62 .39];
fig=figure('Name','EEM305   /   SnoreScope','NumberTitle','off','MenuBar','none',...
 'ToolBar','none','Color',bg,'Units','pixels','Position',[30 40 1240 720],'WindowStyle','normal');
screen=get(groot,'ScreenSize');set(fig,'Position',[30 50 min(1440,screen(3)-60) min(820,screen(4)-120)]);ui.fig=fig;
label([.031 .913 .32 .064],'SnoreScope',21,ink,bg);
label([.032 .88 .45 .037],'EEM305     /     SIGNALS AND SYSTEMS',10,cyan,bg);
if port==0
    source='CLASSROOM REPLAY    /    16 kHz mono';
else
    source=sprintf('LIVE    /    %s    /    TCP %d',localIP(),port);
end
ui.addr=label([.35 .933 .62 .036],source,11,muted,bg);
ui.state=label([.35 .88 .41 .047],'Waiting for phone',13,green,bg);
ui.score=label([.775 .88 .21 .047],'Score    -- / 100',13,ink,bg);
ax=panel(.025,.486,'01     Waveform','TIME DOMAIN','Time (s)','Amplitude');
ui.wave=plot(ax,(-31999:0)/16000,zeros(1,32000),'Color',cyan,'LineWidth',.8);
xlim(ax,[-2 0]);ylim(ax,[-1 1]);
ax=panel(.51,.486,'02     Frequency spectrum','FFT   /   50-500 Hz shaded','Frequency (Hz)','Magnitude (dBFS)');
patch(ax,[50 500 500 50],[-100 -100 0 0],green,'FaceAlpha',.12,'EdgeColor','none');
ui.fft=plot(ax,0:4000,-100*ones(1,4001),'Color',green,'LineWidth',1.1);
xlim(ax,[0 4000]);ylim(ax,[-100 0]);xticks(ax,0:500:4000);
ax=panel(.025,.088,'03     Spectrogram','STFT   /   -100 to 0 dBFS','Time (s)','Frequency (Hz)');
ui.spec=imagesc(ax,[-1.98 -.02],[0 4000],zeros(257,197)-100,[-100 0]);
axis(ax,'xy');grid(ax,'off');xlim(ax,[-2 0]);ylim(ax,[0 4000]);
colormap(ax,interp1(linspace(0,1,7),[.045 .062 .13;.13 .12 .35;.24 .20 .66;.69 .24 .69;.99 .4 .34;1 .77 .32;1 .99 .81],linspace(0,1,256)));
ax=panel(.51,.088,'04     Detection score','DECISION HISTORY','Time (s)','Score / 100');
ui.trace=stairs(ax,[-20 0],[NaN NaN],'Color',apricot,'LineWidth',2);
yline(ax,100*threshold,'--',sprintf('Threshold  %.0f',100*threshold),'Color',[1 .81 .31],...
 'LineWidth',1.2,'LabelHorizontalAlignment','left','LabelVerticalAlignment','bottom');
xlim(ax,[-20 0]);ylim(ax,[-3 106]);yticks(ax,0:20:100);
ui.footer=label([.03 .02 .93 .043],'16 kHz mono    /    1.0 s analysis window    /    400 ms hop',10,muted,bg);
drawnow
    function out=label(pos,str,sz,color,fill)
        out=uicontrol(fig,'Style','text','Units','normalized','Position',pos,...
           'BackgroundColor',fill,'ForegroundColor',color,'String',str,...
           'HorizontalAlignment','left','FontName','Segoe UI','FontSize',sz,'FontWeight','bold');
    end
    function ax=panel(left,bottom,name,tag,horizontal,vertical)
        card=uipanel(fig,'Units','normalized','Position',[left bottom .465 .377],'BackgroundColor',face,'BorderType','none');
        label([left+.014 bottom+.313 .228 .048],name,12,ink,face);
        h=label([left+.24 bottom+.315 .208 .038],tag,9,muted,face);
        h.HorizontalAlignment='right';
        ax=axes(card,'Units','normalized','Position',[.134 .21 .82 .58],...
           'Color',face,'XColor',muted,'YColor',muted,'NextPlot','add','FontSize',9,...
           'GridColor',muted,'GridAlpha',.18,'Box','off','TickDir','out');
        ax.Toolbar.Visible='off';disableDefaultInteractivity(ax);
        grid(ax,'on');ylabel(ax,vertical);xlabel(ax,horizontal);
    end
end
function value=localIP()
% Display available IPv4 addresses so the user can choose the Wi-Fi interface.
addresses=strings(0);
interfaces=java.net.NetworkInterface.getNetworkInterfaces();
while interfaces.hasMoreElements()
    iface=interfaces.nextElement();
    if ~iface.isUp() || iface.isLoopback(), continue; end
    list=iface.getInetAddresses();
    while list.hasMoreElements()
        ip=list.nextElement();
        if isa(ip,'java.net.Inet4Address') && ~ip.isLinkLocalAddress()
            addresses(end+1)=string(char(ip.getHostAddress())); %#ok<AGROW>
        end
    end
end
if isempty(addresses), value='No IPv4 address'; else, value=char(strjoin(sort(addresses,'descend'),'  /  ')); end
end
