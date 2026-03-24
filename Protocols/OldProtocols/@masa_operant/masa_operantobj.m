function [obj] = masa_operantobj(a)

% -------- BEGIN Magic code that all protocol objects must have ---
% Default object:
obj = struct('empty', []);
obj = class(obj, mfilename);

% If creating an empty object, return without further ado:
if nargin==1 && strcmp(a, 'empty'), return; end;

delete_sphandle('owner', mfilename); % Delete previous vars owned by this object

% Non-empty: proceed with regular init of this object
if nargin==1 && isstr(a), 
    SoloParamHandle(obj, 'protocol_name', 'value', lower(a)); 
end;

% Make default figure. Remember to make it non-saveable; on next run
% the handle to this figure might be different, and we don't want to
% overwrite it when someone does load_data and some old value of the
% fig handle was stored there...
SoloParamHandle(obj, 'myfig', 'saveable', 0); myfig.value = figure;
SoloFunction('close', 'ro_args', 'myfig');
set(value(myfig), ...
    'Name', value(protocol_name), 'Tag', value(protocol_name), ...
    'closerequestfcn', ['ModuleClose(''' value(protocol_name) ''')'], ...
    'NumberTitle', 'off', 'MenuBar', 'none');

% -------- END Magic code that all protocol objects must have ---

set(value(myfig), 'Position', [400 40 610 450])

SoloParamHandle(obj, 'n_done_trials',    'value', 0);
%SoloParamHandle(obj, 'n_started_trials', 'value', 0);
SoloParamHandle(obj, 'maxtrials',        'value', 999);
%SoloParamHandle(obj, 'hit_history',      'value', NaN*ones(1, value(maxtrials)));

x = 1; y = 1;                     % Position on GUI
[x, y] = InitSaving(obj, x, y);  next_row(y);

SoloFunction('ParamsSection', 'rw_args', {}, 'ro_args', {});
[x, y, ValveLeft, ValveRight, AfterShortPoke, Cin_atWait, ...
    ValidAnswerDelay, ITImin, ITImax] = ParamsSection(obj, 'init', x, y);

next_column(x); y = 1;

SoloFunction('VpdsSection', 'rw_args',{}, ...
    'ro_args', {'n_done_trials', 'maxtrials'});
[x, y, VpdList] = VpdsSection(obj, 'init', x, y);

SoloFunction('ChordSection', 'rw_args',{}, 'ro_args', {'n_done_trials'});
[x, y, Tone] = ChordSection(obj, 'init', x, y);

SoloParamHandle(obj, 'RealTimeStates', 'value', struct(...
  'wait_for_cpoke', 0, ...  % Waiting for a center poke
  'cpoke',          0, ...  % Inside a center port
  'shortpoke',      0, ...
  'wait_for_apoke', 0, ...  % Waiting for an answer poke
  'left_reward',    0, ...
  'right_reward',   0, ...
  'iti',            0, ...
  'dead_time',      0, ...
  'state35',        0));
  
SoloParamHandle(obj, 'LastTrialEvents', 'value', []);

SoloFunction('RewardsSection', ...
             'rw_args', 'LastTrialEvents', ...
             'ro_args', {'RealTimeStates', 'n_done_trials'});
[x, y, SideBias] = RewardsSection(obj, 'init', x, y);

% --- Making and uploading the state matrix
SoloFunction('make_and_upload_state_matrix', ...
    'rw_args', 'RealTimeStates', ...
    'ro_args', {'n_done_trials','ValveLeft', 'ValveRight', ...
    'AfterShortPoke', 'Cin_atWait', 'ValidAnswerDelay', ...
    'ITImin', 'ITImax', 'Tone', 'VpdList', 'SideBias'});
make_and_upload_state_matrix(obj, 'init');

push_history(class(obj));
%n_started_trials.value = 1;

% ------------------------------------------------------------------
% List of functions to call, in sequence, when a trial is finished:
% If adding a function to this list,
%    (a) Declare its args with a SoloFunction() call
%    (b) Add your function as a method of the current object
%    (c) As the first action of your method, call GetSoloFunctionArgs;
%
SoloParamHandle(obj, 'trial_finished_actions', 'value', { ...
  'RewardsSection(obj, ''update'');'                     ; ...
  'ChordSection(obj, ''upload'');'                       ; ...
  'make_and_upload_state_matrix(obj, ''next_matrix'');'  ; ... 
%  'CurrentTrialPokesSubsection(obj, ''redraw'')'         ; ...
  'push_history(class(obj));'                            ; ... % no args
});

SoloFunction('state35', 'rw_args', 'n_done_trials', ...
    'ro_args', 'trial_finished_actions');

% List of functions to call, in sequence, when an update call is made.
% An update call is made every 350 ms:
SoloParamHandle(obj, 'within_trial_update_actions', 'value', { ...
   'RewardsSection(obj, ''within_trial'');'   ; ...
    });
SoloFunction('update', 'ro_args', 'within_trial_update_actions');

% ------------------------------------------------------------------

return;


