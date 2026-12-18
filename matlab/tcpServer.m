function tcpServer(port,showUI,duration,host)
% Single-client TCP server using Java NIO.
if nargin<1, port=5050; end
if nargin<2, showUI=true; end
if nargin<3, duration=inf; end
if nargin<4, host='0.0.0.0'; end
validateattributes(port,{'numeric'},{'integer','>=',1,'<=',65535});
root=fileparts(mfilename('fullpath'));
load(fullfile(root,'yamnet.mat'),'net');
load(fullfile(root,'snoreModel.mat'),'model');
assert(model.version==9,'The version 9 model is required.');
% Warm up before the first packet.
windowFeatures(sin((1:16000)'*.4)*.02,net,model);
server=java.nio.channels.ServerSocketChannel.open();
guard=onCleanup(@() server.close());
server.configureBlocking(false);
server.socket().setReuseAddress(true);
server.socket().bind(java.net.InetSocketAddress(host,port));
if showUI
    ui=dashboard(port,model.threshold);
end
started=tic;
fprintf('HORLA READY %s %d\n',host,port);
while running()
    client=server.accept();
    if isempty(client), pause(.06); continue; end
    try
        client.configureBlocking(false);
        client.socket().setTcpNoDelay(true);
        serve(client);
    catch errorInfo
        fprintf('Session closed %s\n',errorInfo.message);
    end
    client.close();
    status('Waiting for phone',[.75 .79 .85]);
end
if showUI && isgraphics(ui.fig), delete(ui.fig); end
    function yes=running()
        yes=toc(started)<duration && (~showUI || isgraphics(ui.fig));
    end
    function status(str,c)
        if showUI && isgraphics(ui.fig)
            monitorFrame(ui,[],0,[],[],str,c);
        end
    end
    function serve(ch)
        buf=java.nio.ByteBuffer.allocate(32768);
        pending=uint8([]); last=tic; ready=false; active=false; id=-1;
        prev=zeros(1,13); x=zeros(32000,1); count=0; stamps=[]; history=[];
        blue=[.55 .84 1]; red=[1 .55 .61]; green=[.43 .88 .74];
        while running() && toc(last)<10
            buf.clear();
            n=ch.read(buf);
            if n<0, return; elseif n==0, pause(.015); continue; end
            last=tic;
            raw=buf.array();
            pending=[pending reshape(typecast(raw(1:n),'uint8'),1,[])]; %#ok<AGROW>
            while numel(pending)>=5 && running()
                op=pending(1); token=double(pending(2:5))*[16777216;65536;256;1];
                len=5+3200*(op==3);
                if numel(pending)<len, break; end
                payload=pending(6:len); pending=pending(len+1:end);
                if ~ready && op~=1, return; end
                switch op
                    case 1
                        if ready, return; end
                        ready=true; sendLine(ch,'HORLA1');
                        status('Phone connected   /   Idle',blue);
                    case 2
                        active=true; id=token; prev=zeros(1,13); x(:)=0; count=0; stamps=[]; history=[];
                        status('Phone connected   /   Buffering',blue);
                    case 3
                        if ~active || id~=token, continue; end
                        pcm=double(payload(1:2:end))+256*double(payload(2:2:end));
                        pcm(pcm>=32768)=pcm(pcm>=32768)-65536;
                        x=[x(1601:end);pcm(:)/32768];
                        count=count+1;
                        if count<10 || mod(count-10,4)~=0, continue; end
                        current=windowFeatures(x(16001:end),net,model);
                        [alarm,score]=detectSnoring(prev,current,model);
                        prev=current;
                        if alarm
                            reply='ALARM'; active=false;
                            caption='Snoring detected   /   Alarm sent'; color=red;
                        else
                            reply='SCORE';
                            caption='Listening   /   No snoring detected'; color=green;
                        end
                        sendLine(ch,sprintf('%s %d %d',reply,id,round(100*score)));
                        if showUI && isgraphics(ui.fig)
                            stamps=[stamps count/10]; history=[history score];
                            if numel(stamps)>51,stamps=stamps(2:end);history=history(2:end);end
                            monitorFrame(ui,x,count/10,stamps,history,caption,color);
                        end
                    case 4
                        if token==id
                            active=false;
                            status('Phone connected   /   Idle',blue);
                        end
                    case 5
                        active=false;
                        if showUI && isgraphics(ui.fig)
                            set(ui.state,'String','Alarm active   /   Microphone off','ForegroundColor',red);
                        end
                    case 6
                        sendLine(ch,'PONG');
                    case 7
                        status('Alarm silenced   /   Cooldown',blue);
                    otherwise
                        return
                end
            end
            drawnow limitrate
        end
    end
end

function sendLine(ch,line)
out=java.nio.ByteBuffer.wrap(int8([char(line) 10]));
clockStart=tic;
while out.hasRemaining()
    if toc(clockStart)>2, error('Response timed out.'); end
    if ch.write(out)==0, pause(.01); end
end
end
