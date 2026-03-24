function [x, y, ITILength, DrinkTime]=TimesSection(obj, action, x, y);
%
%[x, y, iti_sound_len, tout_sound_len, ExtraITIonError, ...
%            DrinkTime]=InitTimes(x, y, obj);
%
% args:    x, y                 current UI pos, in pixels
%          obj                  A masa_operant_testobj object
%
% returns: x, y                 updated UI pos
%          iti_sound_len        handle to length, in secs, of ITI sound
%          DrinkTime            handle to length of pause after correct
%
% Simply initialises (or re-initialises) all UI elements parameterising
% penalty/ITI states (states with white noise)
%
GetSoloFunctionArgs;

switch action,
 case 'init',
   cell_units = {}; for i=0:2:16, 
      cell_units = [cell_units {num2str(i)}];
   end;

   itilen_tooltip    = 'Seconds of white noise after the end of the trial';

   % UI params controlling inter-trial-interval (ITI):

   MenuParam(obj, 'ITILength',        cell_units, 2, x, y, ...
             'TooltipString', itilen_tooltip); next_row(y);
   	     next_row(y, 0.5);
   
   % --- Finally, set up the UI for DrinkTime
   EditParam(obj, 'DrinkTime', 1, x, y);   next_row(y);

 case 'reinit', 
   delete_sphandle('handlelist', ...
      get_sphandle('owner', class(obj), 'fullname', mfilename));
   TimesSection(obj, 'init', 186, 100);
   
 otherwise,
   error(['Don''t know how to deal with action ' action]);
   
end;

    
     
