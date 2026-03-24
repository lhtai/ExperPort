function [x, y] = ParseEvents(obj, action);    
%  
%
%          obj                  A masa_operant_testobj object
%
% returns: x, y                 updated UI pos
%
% Updates (and stores) history of various measures of hit (or reward
% rates); e.g. Hit rate for Last 20 trials, # Right rewards, etc.,
% Also updates the on-screen hit-rate display
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

GetSoloFunctionArgs;
% SoloFunction('ParseEvents', 'rw_args','LastTrialEvents','RealTimeStates','pstruct');

switch action,
    case 'init', 
        pstruct.value = struct([]);
     
    case 'update',
        LastTrialEvents
        pstruct.value = parse_trial(value(LastTrialEvents), RealTimeStates);
        
    otherwise,
        error(['Don''t know how to deal with action ' action]);
end;    