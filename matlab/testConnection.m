function testConnection()
% Run the server in another MATLAB session. This client uses localhost only.
root=fileparts(mfilename('fullpath'));
s=java.net.Socket('127.0.0.1',45058);
cleanup=onCleanup(@()s.close());
s.setSoTimeout(10000);
out=java.io.DataOutputStream(s.getOutputStream());
reader=java.io.BufferedReader(java.io.InputStreamReader(s.getInputStream(),'US-ASCII'));
header(1,0);
assert(strcmp(char(reader.readLine()),'HORLA1'));
files={'1-19111-A-24.wav','5-233312-A-28.wav','1-19111-A-24.wav'};
for id=1:3
    [x,fs]=audioread(fullfile(root,'samples',files{id}));
    x=int16(32768*resample(x,16000,fs));
    header(2,id);
    for k=1:1600:numel(x)-1599
        header(3,id);
        pcm=x(k:k+1599);
        [~,~,endian]=computer;
        if endian=='B', pcm=swapbytes(pcm); end
        out.write(typecast(pcm,'int8'),0,3200);
    end
    header(6,0);
    out.flush();
    alarms=0; replies=0;
    while true
        line=char(reader.readLine());
        if strcmp(line,'PONG'), break; end
        assert(~isempty(line),'Disconnected.');
        if startsWith(line,'ALARM '), alarms=alarms+1; end
        replies=replies+1;
    end
    fprintf('%s   Response %d   Alarm %d\n',files{id},replies,alarms);
    assert(alarms==(id==2) && replies>0);
    if alarms, header(5,0); header(7,0); else, header(4,id); end
end
disp('TCP test passed.');
    function header(op,id)
        out.writeByte(op);
        out.writeInt(id);
    end
end
