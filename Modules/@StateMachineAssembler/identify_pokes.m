% [pokelist] = identify_pokes(sma)   Return a list of pokes that are
%                                    defined in the input map.
%
% The input_map in StateMachineAssembler object is a list of strings and
% integers, mapping how different input events get mapped onto event ids.
% What identify_pokes.m does is go through that input map, and finds all
% pairs of inputs that have an 'Xin' string for one pair and an 'Xout'
% string for the other. A list of all the X strings that exist in such
% pairs is identified. All scheduled wave names are then removed from the
% list. The resulting list is returned.
%
% PARAMETERS:
% -----------
%
% sma     A @StateMachineAssembler object
%
%
% RETURNS:
% --------
%
% pokelist    A cell, n-by-1 in size, where each entry is a unique string
%             identifying a poke.
%
%
% EXAMPLE:
% --------
%
% Suppose that the input_map is {'Cin'  1 ; 'Cout'  2 ; 'Gugin' 3 ; ...
%         'Gugout' 4 ; 'mywave_In' 5 ; 'mywave_Out' 6 ; 'Tup' 7}.
%
%   >> identify_pokes(sma)
%
%     ans = {'C' ; 'Gug'}
%

% Written by C. Brody May 2007



function [pokelist] = identify_pokes(sma)

pins = {}; pouts = {};
for i=1:size(sma.input_map, 1)
  if length(sma.input_map{i,1}) > 2 && strcmp(sma.input_map{i,1}(end-1:end), 'in'),
    pins = [pins ; sma.input_map{i,1}(1:end-2)];
  end;
  if length(sma.input_map{i,1}) > 3 && strcmp(sma.input_map{i,1}(end-2:end), 'out'),
    pouts = [pouts ; sma.input_map{i,1}(1:end-3)];
  end;      
end;

candidates = unique(intersect(pins, pouts));

[wavenames{1:length(sma.sched_waves)}] = deal(sma.sched_waves.name);
for i=1:length(wavenames), wavenames{i} = [wavenames{i} '_']; end;
candidates = setdiff(candidates, wavenames);

pokelist = candidates(:);

  
