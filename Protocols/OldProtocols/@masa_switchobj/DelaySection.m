function [x, y, DelayToTone, DelayToReward]= ...
    DelaySection(obj, action, x, y);
%
% args:    obj                  A masa_opeerantobj object
%          action               'init'
%          x, y                 current UI pos, in pixels
%                    
% returns: x, y             updated UI pos
%
% Simply initialises UI elements parameterisings
%
GetSoloFunctionArgs;
% SoloFunction('DelaySection','rw_args',{}, ...
%     'ro_args',{'n_done_trials', 'maxtrials', 'Beginner'});

persistent tone_order changeflag

switch action,
 case 'init',
   %DelaySection Parameters Window
   fig=gcf;
   MenuParam(obj, 'DelayParams', {'view', 'hidden'}, 2, x,y); next_row(y);
   set_callback(DelayParams, {'DelaySection', 'delay_param_view'});
   old_x=x; old_y=y; x=5; y=5;
   SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable',0);
   
   %DelaySection Parameters 
   MenuParam(obj, 'DelayToReward', {0.2,0.3,0.4,0.5,0.6,0.8,1.0}, 0.2, x, y);next_row(y);
   EditParam(obj, 'DelayToTone', 0.2, x, y);next_row(y);
   MenuParam(obj, 'CueTone', {'ON','OFF'},1, x, y);next_row(y);
   
   set(value(myfig), ...
       'Visible', 'off', 'MenuBar', 'none', 'Name', 'Delay Parameters', ...
       'NumberTitle', 'off', 'CloseRequestFcn', ...
       ['DelaySection(' class(obj) '(''empty''), ''delay_param_hide'')']);
   set(value(myfig), 'position', [460   490   200    70]);
   x=old_x; y=old_y; figure(fig);

%End of case 'init'
        
 case 'delay_param_view',
     switch value(DelayParams)
         case 'hidden',
             set(value(myfig), 'Visible', 'off');
         case 'view',
             set(value(myfig), 'Visible', 'on');
     end;
        
 case 'delay_param_hide',
     DelayParams.value='hidden';
     set(value(myfig), 'Visible', 'off');       
        
 case 'delete'
     delete(value(myfig));

 otherwise,
   error(['Don''t know how to deal with action ' action]);
   
end;