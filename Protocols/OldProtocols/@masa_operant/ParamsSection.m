function [x, y, ValveLeft, ValveRight, AfterShortPoke, Cin_atWait, ...
    ValidAnswerDelay, ITImin, ITImax] 
    = ParamsSection(obj, action, x, y);
%
% args:    obj                  A masa_operant_test2obj object
%          action               'init'
%          x, y                 current UI pos, in pixels
%                    
% returns: x, y             updated UI pos
%          ValveLeft         handle to length, in secs, of PumpLeft
%          ValveRight        handle to length, in secs, of PumpRight
%          AfterShortPoke    handle
%          Cin_atWait        handle
%          ValidPokeDuarion  handle to length
%          ValidAnswerDelay  handle to length
%          ITImin         handle to length, in secs, of minimum ITI
%          ITImax         handle to length, in secs, of maximum ITI 
%
% Simply initialises UI elements parameterisings
%
GetSoloFunctionArgs;
%SoloFunction('ParamsSection', 'rew_args', {}, 'ro_args', {});

switch action,
 case 'init',

   % UI params controlling inter-trial-interval (ITI):
   EditParam(obj, 'ValveLeft', 0.1, x, y);  next_row(y);
   set_callback(ValveLeft, {'parameters_check', 'ValveLeft'});
   EditParam(obj, 'ValveRight',  0.1, x, y);  next_row(y);
   set_callback(ValveRight, {'parameters_check', 'ValveRight'});
   next_row(y, 0.5);
   MenuParam(obj, 'AfterShortPoke', {'Try Again', 'ITI'}, 1, x, y); next_row(y);
   MenuParam(obj, 'Cin_atWait', {'Try Again', 'No effect'}, 1, x, y); next_row(y);
   %EditParam(obj, 'ValidPokeDuration', 0, x, y);   next_row(y);
   %set_callback(ValidPokeDuration, {'parameters_check', 'ValidPokeDuration'});
   EditParam(obj, 'ValidAnswerDelay', 20, x, y);   next_row(y);
   set_callback(ValidAnswerDelay, {'parameters_check', 'ValidAnswerDelay'});
   next_row(y, 0.5);
   EditParam(obj, 'ITImin', 1, x, y); next_row(y);
   set_callback(ITImin, {'parameters_check', 'ITImin'});
   EditParam(obj, 'ITImax', 5, x, y); next_row(y);
   set_callback(ITImax, {'parameters_check', 'ITImax'});
   
   SoloFunction('parameters_check', 'rw_args', {'ValveLeft', 'ValveRight', ...
       'ValidPokeDuration', 'ValidAnswerDelay', 'ITImin', 'ITImax'});
   
 otherwise,
   error(['Don''t know how to deal with action ' action]);
   
end;

    
     
