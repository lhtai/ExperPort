function [x, y] = CurrentTrialPokesSubsection(obj, action, x, y)

GetSoloFunctionArgs;
% SoloFunction('CurrentTrialPokesSubsection', ...
%   'rw_args', {'RealTimeStates'}, ...
%   'ro_args', {'n_done_trials','PokeStretch_history', 'StateStretch_history', ...
%   'PokeStretch', 'StateStretch', 'AlignOn'});

switch action,
 case 'init',  % ---------- CASE INIT ----------

   fig = gcf; % This is the protocol's main window, to which we add a menu:   
   MenuParam(obj, 'CurrentTrialPokes', {'hidden', 'view'}, 2, x, y); next_row(y);
   set_callback(CurrentTrialPokes, ...
                {'CurrentTrialPokesSubsection', 'view'});
   
   % Now make a figure for our Pokes Plot:
   SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable', 0);
   screen_size = get(0, 'ScreenSize');
   set(value(myfig),'Position',[1 screen_size(4)-700, 435 650]); % put fig
                                                                 % at top left
   set(value(myfig), ...
       'Visible', 'on', 'MenuBar', 'none', 'Name', 'Pokes Plot', ...
       'NumberTitle', 'off', 'CloseRequestFcn', ...
       ['CurrentTrialPokesSubsection(' class(obj) '(''empty''), ''hide'')']);
   
   % UI param that controls what t=0 means in pokes plot:
   SoloParamHandle(obj, 'alignon', 'label', 'alignon', 'type', 'menu', 'string', ...
                   {'base state', 'go tone', 'water port'}, ...
                   'position', [1 1 160 20], 'value', 2);
   set_callback(alignon, {'CurrentTrialPokesSubsection', 'alignon'});
   
   % Left edge of pokes plot:
   SoloParamHandle(obj, 't0', 'label', 't0', 'type', 'numedit', 'value', -4, ...
                   'position', [165 1 60 20], 'ToolTipString', ...
                   'time axis left edge');
   % Right edge of pokes plot:
   SoloParamHandle(obj, 't1', 'label', 't1', 'type', 'numedit', 'value', 15, ...
                   'position', [230 1 60 20], 'ToolTipString', ...
                   'time axis right edge');
   % Choosing to display last n trials or specifying start and ending trials
   SoloParamHandle(obj, 'trial_limits', 'type', 'menu', 'label', 'trials:', ...
                   'string', {'last n', 'from, to'}, 'value', 1, ...
                   'position', [105 22 140 20], 'labelpos', 'left', ...
                   'TooltipString', ['Show latest trials vs show specific ' ...
                       'set of trials']);
   set_callback(trial_limits, { ...
     'CurrentTrialPokesSubsection', 'trial_limits' ; ...
     'CurrentTrialPokesSubsection', 'redraw'});

   % For last n trials case:
   SoloParamHandle(obj, 'ntrials', 'label', 'ntrials', ...
                   'type','numedit','value',25, ...
                   'position', [250 22 80 20], 'TooltipString', ...
                   'how many trials to show');
   % start_trial, for from, to trials case:
   SoloParamHandle(obj, 'start_trial','label', 'start', 'type', 'numedit', ...
                   'value', 1, 'position', [250 22 60 20]);
   % end_trial, for from, to trials case:
   SoloParamHandle(obj, 'end_trial','label', 'end', 'type', 'numedit', ...
                   'value', 15, 'position', [315 22 60 20]);
   %set([get_ghandle(ntrials);get_lhandle(ntrials)], 'Visible', 'off');
   set([get_ghandle(start_trial);get_lhandle(start_trial)], 'Visible', 'off');
   set([get_ghandle(end_trial);get_lhandle(end_trial)], 'Visible', 'off');
   
   % Manual redraw:
   PushbuttonParam(obj, 'redraw', 295, 1);
   set_callback({t0;t1;ntrials;redraw;start_trial;end_trial}, ...
                {'CurrentTrialPokesSubsection', 'redraw'});

   
   % An axis for the pokes plot:
   SoloParamHandle(obj, 'axpatches', 'saveable', 0, ...
                   'value', axes('Position', [0.1 0.39 0.8 0.59]));
   xlabel('secs'); ylabel('trials'); hold on;
   set(value(axpatches), 'Color', 0.3*[1 1 1]); 
   

%   % An axis for the histogram of center pokes:
%   SoloParamHandle(obj, 'axhist', 'saveable', 0, ...
%                   'value', axes('Position', [0.15 0.22 0.7 0.1]));
%   ylabel('n Center pokes'); hold on;
%   % Variable that'll hold accumulated cpoke statistics:
%   SoloParamHandle(obj, 'cpokestats', 'value', ...
%                   compile_cpoke_stats([], RealTimeStates));
%   % Variable holding graphics handles for the cpoke histogram patches:
%   SoloParamHandle(obj, 'histhandles', 'value', hist_cpoke_stats(cpokestats), ...
%                   'saveable', 0);
  
   SoloParamHandle(obj, 'StateColor', 'value', struct( ...
       'wait_for_cpoke',            [0.2 0.2 0.2], ...
       'cpoke',                     [1 1 1],       ...
       'wait_for_apoke',            [0.8 0.8 1],   ...
       'left_reward',               [0 0 1],       ...
       'right_reward',              [0 0 1],       ...
       'iti',                       [0.7 0.7 0.7], ...
       'state35',                   [0.5 0.5 0.5]));
   
% % An axis for the color codes and labels:
%    SoloParamHandle(obj, 'axhistlabels', 'saveable', 0, ...
%                    'value', axes('Position', [0.15 0.2 0.7 0.015]));
%                
%    SoloParamHandle(obj, 'histhandles', 'value', ...
%        hist_cpoke_stats_SC('make_labels','handles',[],'SC',value(SC), ...
%        'plottables', value(PT)), 'saveable', 0);
   
   figure(fig); % After finishing with our fig, go back to whatever was
                % the current fig before.
   
% End of case 'init'
 
 case 'update', % ------ CASE UPDATE
   if strcmp(value(CurrentTrialPokes), 'view'),
%          evs=value(LastTrialEvents);
%          rts=value(RealTimeStates);
%          plot_single_trial(evs, rts, ...
%                         n_done_trials-1, value(alignon), value(axpatches), ...
%                         'custom_colors', value(SC), ...
%                         'plottables', value(PT));
%              
         poke_stretch=value(PokeStretch); state_stretch=value(StateStretch);
         align_on=value(AlignOn); state_color=value(StateColor);                     
         fname_poke=fieldnames(poke_stretch); fname_state=fieldnames(state_stretch);                       
         
         switch value(trial_limits), %axis limits
          case 'last n',
            bot  = max(0, n_done_trials-ntrials);
            dtop = bot+ntrials;
          case 'from, to',
            bot  = value(start_trial)-1;
            dtop = value(end_trial);
          otherwise error('whuh?');
         end;
         set(value(axpatches), 'Ylim',[bot, dtop], ...
                           'Xlim', [value(t0), value(t1)]);
                       
         switch value(alignon),
             case 'base state', x0=align_on.Base(n_done_trials);
             case 'go tone',  x0=align_on.WaitAnswer(n_done_trials);
             case 'water port',   x0=align_on.Answer(n_done_trials);
         end;
         if isempty(x0), x0=0; end;

         for i=1:size(fname_state),   %State patches
             start_stop=state_stretch.(fname_state{i});
             x_data=start_stop(:,[1 1 2 2])'-x0;
             y_data=repmat([0.05 0.95 0.95 0.05]'+n_done_trials-1,1,size(x_data,2));
             c_data=state_color.(fname_state{i});
             fill(x_data,y_data,c_data,'EdgeColor','none', ...
             'Parent',value(axpatches));
         end;

         for i=1:3,    %Poke lines
             start_stop=poke_stretch.(fname_poke{i});
             x_data=start_stop'-x0;
             switch i,
                 case 1, add=0.5; col=0.0*[1 0.66 0];
                 case 2, add=0.8; col=0.6*[1 0.66 0];
                 case 3, add=0.2; col=0.9*[1 0.66 0];
             end;
             y_data=(n_done_trials-1+add)*ones(size(x_data));
             line_width=100/(dtop-bot);
             l=line(x_data,y_data,'Parent',value(axpatches));
             set(l,'Color',col,'LineWidth',line_width);
         end;
   end;
         
 case 'redraw', % ------- CASE REDRAW
   % Check that trial limits are sane
   if start_trial<1, start_trial.value = 1; end;
   if end_trial<start_trial, end_trial.value = start_trial+1; end;
   if ntrials<1, ntrials.value = 1; end;
   
   % Ok, on with redrawing
   if strcmp(value(CurrentTrialPokes), 'view'),
      if value(n_done_trials) > 0,
         poke_stretch=value(PokeStretch); state_stretch=value(StateStretch);
         state_history=value(StateStretch_history);
         poke_history=value(PokeStretch_history);
         align_on=value(AlignOn); state_color=value(StateColor);                     
         fname_poke=fieldnames(poke_stretch); fname_state=fieldnames(state_stretch);
         
         delete(get(value(axpatches), 'Children'));

         switch value(trial_limits),
          case 'last n',
            bot  = max(0, length(state_history)-ntrials);
            dtop = bot+ntrials;
          case 'from, to',
            bot  = max(1,value(start_trial))-1;
            dtop = value(end_trial);
          otherwise error('whuh?');
         end;
         ttop = min(dtop, length(state_history));

         set(value(axpatches), 'Ylim',[bot, dtop], ...
                           'Xlim', [value(t0), value(t1)]);
                       
         switch value(alignon),
             case 'base state', fname_align='Base';
             case 'go tone',  fname_align='WaitAnswer';
             case 'water port',   fname_align='Answer';
         end;
                       
         %State patches
         for i=1:size(fname_state), %loop for different states 
             start_stop_all=[];
             y_data=[];
             for j=bot+1:ttop,  %loop for trials
             start_stop= ...
             state_history{j}.(fname_state{i})-align_on.(fname_align)(j);
             start_stop_all=[start_stop_all;start_stop];
             y_data_one=repmat([0.05 0.95 0.95 0.05]'+j-1,1,size(start_stop,1));
             y_data=[y_data y_data_one];
             end;
             x_data=start_stop_all(:,[1 1 2 2])';
             c_data=state_color.(fname_state{i});
             fill(x_data,y_data,c_data,'EdgeColor','none', ...
             'Parent',value(axpatches));
         end;
         
         %Poke lines
         for i=1:3, %loop for different pokes
             x_data=[];y_data=[];
             switch i,
                 case 1, add=0.5; col=0.0*[1 0.66 0];
                 case 2, add=0.8; col=0.6*[1 0.66 0];
                 case 3, add=0.2; col=0.9*[1 0.66 0];
             end;
             for j=bot+1:ttop, %loop for different trials
                 start_stop= ...
                     poke_history{j}.(fname_poke{i});
                 x_data_one=start_stop'-align_on.(fname_align)(j);
                 x_data=[x_data x_data_one];
                 y_data_one=(j-1+add)*ones(size(x_data_one));
                 y_data=[y_data y_data_one];
             end;
             line_width=100/(dtop-bot);
             l=line(x_data,y_data,'Parent',value(axpatches));
             set(l,'Color',col,'LineWidth',line_width);
         end;
         
%         cpokestats.value = compile_cpoke_stats(LHistory, RHistory);
%         hist_cpoke_stats(cpokestats, value(histhandles));
         drawnow;
      end;
   end;


 case 'alignon',  % ---- CASE ALIGNON
   switch value(alignon),
    case 'base state',    t0.value = -3;   t1.value = 10;       
    case 'go tone',     t0.value = -4;   t1.value = 10; 
 %   case 'wait_for_apoke',t0.value = -9;   t1.value = 11;
 %   case '1st Side poke', t0.value = -10;  t1.value = 9; 
 %   case 'Outcome',       t0.value = -14;  t1.value = 5; 
    otherwise,
   end;
   CurrentTrialPokesSubsection(obj, 'redraw');
   
   
 case 'view', % ------ CASE VIEW
   switch value(CurrentTrialPokes),
    case 'hidden', set(value(myfig), 'Visible', 'off');
    case 'view',   
      set(value(myfig), 'Visible', 'on');
      CurrentTrialPokesSubsection(obj, 'redraw');
   end;
   
 case 'hide', % ------ CASE HIDE
   CurrentTrialPokes.value = 'hidden';
   set(value(myfig), 'Visible', 'off');

   
 %case 'reinit',  % ----  CASE REINIT
 %  delete(value(myfig));
 %  delete_sphandle('handlelist', ...
 %     get_sphandle('owner', class(obj), 'fullname', mfilename));
 %  CurrentTrialPokesSubsection(obj, 'init', 372, 261);
 %  CurrentTrialPokesSubsection(obj, 'update');
   
     
 case 'trial_limits', % ----  CASE TRIAL_LIMITS
   switch value(trial_limits),
    case 'last n',
      set([get_ghandle(ntrials);    get_lhandle(ntrials)],    'Visible', 'on');
      set([get_ghandle(start_trial);get_lhandle(start_trial)],'Visible','off');
      set([get_ghandle(end_trial);  get_lhandle(end_trial)],  'Visible','off');
    
    case 'from, to',      
      set([get_ghandle(ntrials);    get_lhandle(ntrials)],    'Visible','off');
      set([get_ghandle(start_trial);get_lhandle(start_trial)],'Visible','on');
      set([get_ghandle(end_trial);  get_lhandle(end_trial)],  'Visible','on');
    
    otherwise
      error(['Don''t recognize this trial_limits val: ' value(trial_limits)]);
   end;
   drawnow;
   
 case 'delete', % ------------ case DELETE ----------
  delete(value(myfig));
   
 otherwise,
   error(['Don''t know how to deal with action ' action]);
end;    


    
    
