function [x, y] = PokeMeasuresSection(obj, action, x, y)
%
% [x, y] = InitPoke_Measures(x, y, obj)
%
% args:    x, y                 current UI pos, in pixels
%          obj                  A locsamp3obj object
%
% returns: x, y                 updated UI pos
%

GetSoloFunctionArgs;
% SoloFunction('PokeMeasuresSection', 'rw_args', 'LastTrialEvents', ...
%    'ro_args', {'n_done_trials', 'n_started_trials', 'RealTimeStates'});


global Solo_Try_Catch_Flag;

switch action,
 case 'init',  % ---------- CASE INIT ----------
  DispParam(obj, 'CenterPokes',   0, x, y); next_row(y);
  DispParam(obj, 'LeftPokes',     0, x, y); next_row(y);
  DispParam(obj, 'RightPokes',    0, x, y); next_row(y);
  next_row(y, 0.5);
  
  % --- current trial pokes figure
  %SoloFunction('CurrentTrialPokesSubsection', ...
  %             'ro_args', {'LastTrialEvents', 'RealTimeStates', ...
  %                    'n_started_trials'});
  %if ~Solo_Try_Catch_Flag,
  %   [x, y] = CurrentTrialPokesSubSection(obj, 'init', x, y);
  %else
  %   try,
  %      [x, y] = CurrentTrialPokesSubSection(obj, 'init', x, y);
  %   catch,
  %      warning('Error in init portion of CurrentTrialPokesSubSection');
  %      lasterr,
  %   end;
  %end;
 
 case 'update_counts',  % ---------- CASE UPDATE_COUNTS ---------
  %if ~Solo_Try_Catch_Flag, CurrentTrialPokesSubSection(obj, 'update');
  %else 
  %   try,   CurrentTrialPokesSubSection(obj, 'update');
  %   catch, warning('Error in CurrentTrialPokesSubSection.update'); lasterr,
  %   end;
  %end;
  
 case 'update_plot', % --------- CASE UPDATE_PLOT ------- 
 %Masa removed
   
 case 'delete'            , % ------------ case DELETE ----------
  %if ~Solo_Try_Catch_Flag, CurrentTrialPokesSubSection(obj, 'delete');
  %else 
  %   try,   CurrentTrialPokesSubSection(obj, 'delete');
  %   catch, warning('Error in CurrentTrialPokesSubSection.delete'); lasterr
  %   end;
  %end;
    
 otherwise,
   error(['Don''t know how to deal with action ' action]);
end;    


    
    
