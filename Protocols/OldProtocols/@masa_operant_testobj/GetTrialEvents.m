function [x, y] = GetTrialEvents(obj, action);    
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
% SoloFunction('GetLastTrialEvents', 'rw_args','LastTrialEvents');

switch action,
    case 'init', 
        LastTrialEvents.value = [];
    
    case 'update',
    Event = GetParam('rpbox', 'event', 'user');
    LastTrialEvents.value = [value(LastTrialEvents) ; Event]; 
    
    otherwise,
        error(['Don''t know how to deal with action ' action]);
end;    