function [x, y, VpdList]=VpdsSection(obj, action, x, y);
%
% args:    obj                  A masa_opeerantobj object
%          action               'init'
%          x, y                 current UI pos, in pixels
%                    
% returns: x, y             updated UI pos
%          VpdList         Array(2*maxtrials) containing list of valid poke durations
%
% Simply initialises UI elements parameterisings
%
GetSoloFunctionArgs;
%SoloFunction('VpdsSection', 'rw_args',{}, ...
%                       'ro_args', {'n_done_trials','maxtrials'});

switch action,
 case 'init',
   MenuParam(obj, 'Vpd_LRsynchro', {'OFF', 'ON'}, 2, x, y); next_row(y);
   set_callback(Vpd_LRsynchro, {'VpdsSection', 'synchro_check'});
   EditParam(obj, 'Vpd_RightMax', 0.15, x, y);  next_row(y);
   set_callback(Vpd_RightMax, {'VpdsSection', 'right_max'});
   EditParam(obj, 'Vpd_RightMin', 0.15, x, y);  next_row(y);
   set_callback(Vpd_RightMin, {'VpdsSection', 'right_min'});
   EditParam(obj, 'Vpd_LeftMax', 0.2, x, y);  next_row(y);
   set_callback(Vpd_LeftMax, {'VpdsSection', 'left_max'});
   EditParam(obj, 'Vpd_LeftMin', 0.15, x, y);  next_row(y);
   set_callback(Vpd_LeftMin, {'VpdsSection', 'left_min'});
   next_row(y, 0.5);
   
   MenuParam(obj, 'Trial_Limits', {'latest', 'from, to'}, 1, x, y); next_row(y);
   set_callback(Trial_Limits, {'VpdsSection', 'trial_limits' ; ...
       'VpdsSection', 'update_plot'});
   
   x2=x; y2=y;
   SoloParamHandle(obj, 'last_n', 'type', 'numedit', 'value', 25, ...
       'position', [x y 60 20]); next_row(y);
   set_callback(last_n, {'VpdsSection', 'update_plot'});
   SoloParamHandle(obj, 'next_n', 'type', 'numedit', 'value', 5, ...
       'position', [x y 60 20]);
   set_callback(next_n, {'VpdsSection', 'update_plot'});
   
   x=x2; y=y2;
   SoloParamHandle(obj, 'start_trial','label', 'start', 'type', 'numedit', ...
       'value', 1, 'position', [x y 60 20]); next_row(y);
   set_callback(start_trial, {'VpdsSection', 'update_plot'});
   SoloParamHandle(obj, 'end_trial','label', 'end', 'type', 'numedit', ...
       'value', 25, 'position', [x y 60 20]); next_row(y);
   set_callback(end_trial, {'VpdsSection', 'update_plot'});
   
   set([get_ghandle(start_trial);get_lhandle(start_trial)], 'Visible', 'off');
   set([get_ghandle(end_trial);get_lhandle(end_trial)], 'Visible', 'off');
   
   SoloParamHandle(obj, 'VpdList', 'value', zeros(2, maxtrials));
   
   switch value(Vpd_LRsynchro),
       case 'ON',
            Vpd_RightMin.value = value(Vpd_LeftMin);
            Vpd_RightMax.value = value(Vpd_LeftMax);
            VpdsSection(obj, 'make_synlist');
       case 'OFF',
            VpdsSection(obj, 'make_nonsynlist');
   end;
   
   SoloParamHandle(obj, 'axesV1', 'saveable', 0, ...
                'value', axes('Position', [0.45 0.35 0.51 0.3])); %[Xstart Ystart Xwidth Ywidth]
   xlabel('trials'); ylabel('Valid Poke Duration');
   set(value(axesV1), 'XLim', [0 1000], 'YLim', [0 1000]);
   
   SoloParamHandle(obj, 'Vblt', 'value', line([0], [0]), 'saveable', 0);
   set(value(Vblt),  'Color', 'b', 'Marker', '.', 'LineStyle', 'none');
   SoloParamHandle(obj, 'Vbrt', 'value', line([0], [0]), 'saveable', 0);
   set(value(Vbrt),  'Color', 'b', 'Marker', '.', 'LineStyle', 'none');
   
%End of case 'init'

 case 'make_synlist'    
     list=value(VpdList);
     list(1,n_done_trials+1:maxtrials) = ...
         rand(1, maxtrials-n_done_trials)* (Vpd_LeftMax-Vpd_LeftMin)+Vpd_LeftMin;
     list(2,n_done_trials+1:maxtrials) = list(1, n_done_trials+1:maxtrials);
     VpdList.value=list;
     VpdsSection(obj, 'update_data');
     
 case 'make_nonsynlist'    
     list=value(VpdList);
     list(1,n_done_trials+1:maxtrials) = ...
         rand(1, maxtrials-n_done_trials)* (Vpd_LeftMax-Vpd_LeftMin)+Vpd_LeftMin;
     list(2,n_done_trials+1:maxtrials) = ...
         rand(1, maxtrials-n_done_trials)* (Vpd_RightMax-Vpd_RightMin)+Vpd_RightMin;
     VpdList.value=list;
     VpdsSection(obj, 'update_data');
     
 case 'update_data',
      list = value(VpdList);
      bline_lt = value(Vblt);
      bline_rt = value(Vbrt);
      
      set(bline_lt, 'XData', [1:1000], 'YData', list(1,:));
      set(bline_rt, 'XData', [1:1000], 'YData', (list(2,:))*(-1));
      
      VpdsSection(obj, 'update_plot');
 
 case 'update_plot',
     switch value(Trial_Limits),
          case 'latest',
            from  = max(0, n_done_trials-last_n);
            to = n_done_trials+next_n;
          case 'from, to',
            from  = value(start_trial)-1;
            to = value(end_trial);
          otherwise error('whuh?');
      end;
      
      bot  = max(list(2,:))*(-1)-0.1;  top = max(list(1,:))+0.1;
      set(value(axesV1), 'XLim', [from to], 'YLim', [bot top]);
   
 case 'left_min',
    if Vpd_LeftMin <= 0,
        Vpd_LeftMin.value=0;
        Vpd_LeftMax.value=0;
        Vpd_RightMin.valu=0;
        Vpd_RightMax.value=0;
       warning('No need for center poke');
    elseif Vpd_LeftMin >Vpd_LeftMax
        Vpd_LeftMax.value=value(Vpd_LeftMin);
        warning('Vpd_Min should be shorter than Vpd_Max');
    end;
    switch value(Vpd_LRsynchro),
        case 'OFF',
            VpdsSection(obj, 'make_nonsynlist');
        case 'ON',
            Vpd_RightMin.value = value(Vpd_LeftMin);
            VpdsSection(obj, 'make_synlist');
    end;
    
 case 'left_max',
    if Vpd_LeftMax<=0,
        Vpd_LeftMin.value=0;
        Vpd_LeftMax.value=0;
        Vpd_RightMin.valu=0;
        Vpd_RightMax.value=0;
        warning('No need for center poke');
    elseif Vpd_LeftMax<Vpd_LeftMin
        Vpd_LeftMin.value=value(Vpd_LeftMax);
        warning('Vpd_Max should be longer than Vpd_Min');
    end;
    if Vpd_LeftMin==0,
        Vpd_LeftMin.value=value(Vpd_LeftMax);
    end;
    switch value(Vpd_LRsynchro),
        case 'OFF',
            VpdsSection(obj, 'make_nonsynlist');
        case 'ON',
            Vpd_RightMax.value = value(Vpd_LeftMax);
            VpdsSection(obj, 'make_synlist');
    end;
    
 case 'right_min',
    if Vpd_RightMin <= 0
        Vpd_LeftMin.value=0;
        Vpd_LeftMax.value=0;
        Vpd_RightMin.valu=0;
        Vpd_RightMax.value=0;
        warning('No need for CenterPoke');
    elseif Vpd_RightMin >Vpd_RightMax
        Vpd_RightMax.value=value(Vpd_RightMin);
        warning('Vpd_Min should be shorter than Vpd_Max');
    end;
    switch value(Vpd_LRsynchro),
        case 'OFF',
            VpdsSection(obj, 'make_nonsynlist');
        case 'ON',
            Vpd_LeftMin.value = value(Vpd_RightMin);
            VpdsSection(obj, 'make_synlist');
    end;    
      
  case 'right_max',
    if Vpd_RightMax<=0;
        Vpd_LeftMin.value=0;
        Vpd_LeftMax.value=0;
        Vpd_RightMin.valu=0;
        Vpd_RightMax.value=0;
        warning('No need for center poke!');
    elseif Vpd_RightMin<Vpd_RightMin
        Vpd_RightMin.value=value(Vpd_RightMax);
        warning('Vpd_Max should be longer than Vpd_Min');
    end;
    if Vpd_RighMin==0;
        VpdRightMin.value=value(VpdRightMax);  
    end;
    switch value(Vpd_LRsynchro),
        case 'OFF',
            VpdsSection(obj, 'make_nonsynlist');
        case 'ON',
            Vpd_LeftMax.value = value(Vpd_RightMax);
            VpdsSection(obj, 'make_synlist');
    end;
    
 case 'synchro_check',
     switch value(Vpd_LRsynchro),
        case 'OFF',
            VpdsSection(obj, 'make_nonsynlist');
        case 'ON',
            Vpd_RightMin.value=value(Vpd_LeftMin);
            Vpd_RightMax.value=value(Vpd_LeftMax);
            VpdsSection(obj, 'make_synlist');
        otherwise,
            error(['Don''t know how to deal with action ' value(Vpd_LRsynchro)]);
    end;

 case 'trial_limits', % ----  CASE TRIAL_LIMITS
   switch value(Trial_Limits),
    case 'latest',
      set([get_ghandle(last_n);    get_lhandle(last_n)],    'Visible', 'on');
      set([get_ghandle(next_n);    get_lhandle(next_n)],    'Visible', 'on');
      set([get_ghandle(start_trial);get_lhandle(start_trial)],'Visible','off');
      set([get_ghandle(end_trial);  get_lhandle(end_trial)],  'Visible','off');
    
    case 'from, to',      
      set([get_ghandle(last_n);    get_lhandle(last_n)],    'Visible','off');
      set([get_ghandle(next_n);    get_lhandle(next_n)],    'Visible','off');
      set([get_ghandle(start_trial);get_lhandle(start_trial)],'Visible','on');
      set([get_ghandle(end_trial);  get_lhandle(end_trial)],  'Visible','on');
    
    otherwise
      error(['Don''t recognize this trial_limits val: ' value(trial_limits)]);
   end;
   drawnow;
   
 otherwise,
   error(['Don''t know how to deal with action ' action]);
   
end;