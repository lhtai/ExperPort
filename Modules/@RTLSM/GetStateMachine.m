% num = GetStateMachine(fsm)
%                Query the FSM server to find out which of the 6
%                state machines we are connected to.
%
function [num host port handle] = GetStateMachine(fsm)

   num = DoQueryCmd(fsm, sprintf('GET STATE MACHINE'));
   num = str2double(num);
   host = fsm.host;
   port = fsm.port;
   handle=fsm.handle;