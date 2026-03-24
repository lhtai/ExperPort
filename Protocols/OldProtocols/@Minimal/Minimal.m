function [obj] = Minimal(varargin)

% It is in the following line that you can add plugin objects:
obj = class(struct, mfilename);

%---------------------------------------------------------------
%   BEGIN SECTION COMMON TO ALL PROTOCOLS, DO NOT MODIFY
%---------------------------------------------------------------

% If creating an empty object, return without further ado:
if nargin==0 || (nargin==1 && ischar(varargin{1}) && strcmp(varargin{1}, 'empty')), 
   return; 
end;

if isa(varargin{1}, mfilename), % Most likely responding to a callback from 
                                % a SoloParamHandle defined in this mfile.
  if length(varargin) < 2, 
    error(['If called with a "%s" object as first arg, a second arg, a ' ...
      'string specifying the action, is required\n']);
  else action = varargin{2}; varargin = varargin(3:end);
  end;
else % Ok, regular call with first param being the action string.
       action = varargin{1}; varargin = varargin(2:end);
end;

GetSoloFunctionArgs(obj);

%---------------------------------------------------------------
%   END OF SECTION COMMON TO ALL PROTOCOLS, DO NOT MODIFY
%---------------------------------------------------------------

% ---- From here on is where you can put the code you like.
%
% Your protocol will be called, at the appropriate times, with the
% following possible actions:
%
%   'init'     To initialize -- make figure windows, variables, etc.
%
%   'update'   Called periodically within a trial
%
%   'state35'  Called when a trial has ended and your protocol is expected
%              to produce the StateMachine diagram for the next trial;
%              i.e., somewhere in your protocol's response to state35, it
%              should call "dispatcher('send_assembler', sma);" where sma
%              is the StateMachineAssembler object that you have prepared.
%                 Note that after state35, further events may still occur
%              while your protocol is thinking, before the new StateMachine
%              diagram gets sent. These events will be available to you
%              when 'state0' is called on your protocol (see below).
%
%   'state0'   Called when the intertrial interval states (in between the
%              first state35, marking the end of a trial, and the final
%              jump to state0 to start a new trial) have finished and the
%              new trial is really starting.
%
%   'close'    Called when the protocol is to be closed.
%
%
% VARIABLES THAT DISPATCHER WILL ALWAYS INSTANTIATE FOR YOU AS READ_ONLY
% GLOBALS IN YOUR PROTOCOL:
%
% n_done_trials     How many trials have been finished; when a trial reaches
%                   state35 for the first time, this variable is incremented
%                   by 1.
%
% n_started trials  How many trials have been started. This variable gets
%                   incremented by 1 every time the state machine goes
%                   through state 0.
%
% parsed_events     The result of running disassemble.m, with the
%                   parsed_structure flag set to 1, on all events from the
%                   start of the current trial to now.
%
% latest_events     The result of running disassemble.m, with the
%                   parsed_structure flag set to 1, on all new events from
%                   the last time 'update' was called to now.
%
% raw_events        All the events obtained in the current trial, not parsed
%                   or disassembled, but raw as gotten from the State
%                   Machine object.
%
% current_assembler The StateMachineAssembler object that was used to
%                   generate the State Machine diagram in effect in the
%                   current trial.
%
% Trial-by-trial history of parsed_events, raw_events, and
% current_assembler, are automatically stored for you in your protocol by
% dispatcher.m. 
%
% 

switch action,

  %---------------------------------------------------------------
  %          CASE INIT
  %---------------------------------------------------------------
  
  case 'init'

    % Make a figure
    SoloParamHandle(obj, 'myfig', 'saveable', 0); myfig.value = figure;
    
    % Make the title of the figure be the protocol name, and if someone tries
    % to close this figure, call dispatcher's close_protocol function, so it'll know
    % to take it off the list of open protocols.
    name = mfilename;
    set(value(myfig), 'Name', name, 'Tag', name, ...
      'closerequestfcn', 'dispatcher(''close_protocol'')', 'MenuBar', 'none');


    % At this point we have one SoloParamHandle, myfig
    % Let's put the figure where we want it and give it a reasonable size:
    set(value(myfig), 'Position', [485   144   200   20]);

    % ----------

    x = 5; y = 5;             % Initial position on main GUI window

    MenuParam(obj, 'do_nothing', {'do nothing' 'slack off'}, 1, x, y); next_row(y);

    % Make the main figure window as wide as it needs to be and as tall as
    % it needs to be; that way, no matter what each plugin requires in
    % terms of space, we always have enough space for it.
    pos = get(value(myfig), 'Position');
    set(value(myfig), 'Position', [pos(1:2) x+220 y+25]);

    StateMatrixSection(obj, 'init');
    
  %---------------------------------------------------------------
  %          CASE STATE35
  %---------------------------------------------------------------
  case 'state35'
    fprintf(1, 'Got state35 -- making the next state matrix\n');
    StateMatrixSection(obj, 'next_matrix');
    
  %---------------------------------------------------------------
  %          CASE STATE0
  %---------------------------------------------------------------
  case 'state0'
    fprintf(1, ['\nFrom the beginning of this trial #%d to the\n' ...
      'start of the next, %g seconds elapsed.\n\n'], n_done_trials, ...
      parsed_events.(parsed_events.ending_state)(end,1) - parsed_events.(parsed_events.starting_state)(1,2));
    
    
  %---------------------------------------------------------------
  %          CASE UPDATE
  %---------------------------------------------------------------
  case 'update'
    if ~isempty(latest_parsed_events.starting_state),
      fprintf(1, 'Somep''n happened! Since the last update, we''ve moved from state "%s" to state "%s"\n', ...
        latest_parsed_events.starting_state, latest_parsed_events.ending_state);
    end;
      

  %---------------------------------------------------------------
  %          CASE CLOSE
  %---------------------------------------------------------------
  case 'close'
    delete(value(myfig));

  otherwise,
    warning('Unknown action! "%s"\n', action);
end;

return;


