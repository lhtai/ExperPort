function [out, p] = state_duration(pstruct, statename)
% Returns recorded durations of all instances of the state "statename" in
% the session.
%
% Input args:
% 1. pstruct: Output of Analysis/parse_trial.m
% 2. statename: name of state for which durations are computed (e.g.
% pre_go, cue, wait_for_apoke)
%
% Returns:
% out: durations split by trial number; out is a cell array, each cell of
% which is times for a trial
% p: same content as out, except flattened into an array.

out = cell(0,0); p = [];
for k = 1:rows(pstruct)
    state_set = eval(['pstruct{k}.' statename]);
    out{k} = state_set(:,2) - state_set(:,1);
    p = [p out{k}'];
end;
