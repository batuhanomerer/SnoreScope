function main(port)
% Run main from the MATLAB command window.
if nargin<1, port=5050; end
tcpServer(port,true,inf,'0.0.0.0');
end
