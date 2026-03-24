function [x, y] = ResetTrialEvents(obj, action);    
%  
%
%          obj                  A masa_operant_testobj object
%
% returns: x, y                 updated UI pos
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

GetSoloFunctionArgs;
% SoloFunction('ResetTrialEvents', 'rw_args','LastTrialEvents','pstruct');

switch action,
    case 'init', 
        LastTrialEvents.value = [];
        pstruct = struct([]);
    
    case 'reset',
        push_history(LastTrialEvents);
        LastTrialEvents.value = [];
        pstruct = struct([]);
    
    otherwise,
        error(['Don''t know how to deal with action ' action]);
end;    