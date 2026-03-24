function [status]=check_connection(srvr)
% [status]=check_connection(srvr)
%
% This function uses ping to see if there is a connection to srvr
% if ping does not exist in the path, this will fail and report a failed
% connection.

try
if ispc
 
   [s,r]=system(['ping -n 1 '  srvr]);
% this hasn't been test on windows yet
% So for now just pretend on windows everything is fine.
else
    [s,r]=system(['ping -c 1 '  srvr]);
end

if s==0
    status=1;
else
    status=0;
end

catch
    status=1;
end    