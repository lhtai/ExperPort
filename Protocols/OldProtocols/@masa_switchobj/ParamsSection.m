function [x, y, ValveLeftSmall, ValveLeftLarge, ValveRightSmall, ValveRightLarge, ...
    AfterBiasChoice, ValidChoiceDelay, ValidDrinkDelay, DelayToReward, ...
    Beginner, Beginner_Int_Min, Beginner_Int_Max, ...
    VPDmin, VPDmax, ITImin, ITImax, SideLight, CenterLight, ...
    GoTone, CueTone, BiasCorrect, Threshold, RegretTone] ...
    = ParamsSection(obj, action, x, y);
%
% args:    obj                  A masa_operant_test2obj object
%          action               'init'
%          x, y                 current UI pos, in pixels
%                    
% returns: x, y             updated UI pos
%          ValveLeft         handle to length, in secs, of PumpLeft
%          ValveRight        handle to length, in secs, of PumpRight
%          AfterBiasChoice
%          ValidAnswerDelay  handle to length
%          ITImin         handle to length, in secs, of minimum ITI
%          ITImax         handle to length, in secs, of maximum ITI 
%
% Simply initialises UI elements parameterisings
%
GetSoloFunctionArgs;
%SoloFunction('ParamsSection', 'rw_args', {}, 'ro_args', {});

switch action,
 case 'init',
     
   fig=gcf;
   MenuParam(obj, 'BasicParams', {'hidden','view'},1,x,y);next_row(y);
   set_callback(BasicParams, {'ParamsSection', 'basic_param_view'});
   
   oldx=x; oldy=y; x=5; y=5;
   SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable',0);

   PushButtonParam(obj, 'Reinitialize', x, y);
   set_callback(Reinitialize, {'make_and_upload_state_matrix', 'reinit'});
   next_row(y,1.5)
   EditParam(obj, 'ValveRightLarge',  0.05, x, y);  next_row(y);
   set_callback(ValveRightLarge, {'ParamsSection', 'valverightlarge'});
   EditParam(obj, 'ValveRightSmall',  0.05, x, y);  next_row(y);
   set_callback(ValveRightSmall, {'ParamsSection', 'valverightsmall'});
   EditParam(obj, 'ValveLeftLarge', 0.05, x, y);  next_row(y);
   set_callback(ValveLeftLarge, {'ParamsSection', 'valveleftlarge'});
   EditParam(obj, 'ValveLeftSmall', 0.05, x, y);  next_row(y);
   set_callback(ValveLeftSmall, {'ParamsSection', 'valveleftsmall'});
   next_row(y, 0.5);
   
   MenuParam(obj, 'Beginner_Int_Max',{'5','10','20','60','300'},1,x,y);next_row(y);
   MenuParam(obj, 'Beginner_Int_Min',{'0','5','10','30','100'},1,x,y);next_row(y);
   set_callback({Beginner_Int_Max, Beginner_Int_Min}, ...
       {'ParamsSection', 'beginner_interval'});
   MenuParam(obj, 'Beginner',{'OFF','ON'},2,x,y);next_row(y);
   next_row(y,0.5);
   
%    MenuParam(obj, 'ITICpokeSuppress', {'OFF','ON'}, 1, x, y); next_row(y);
   EditParam(obj, 'ITImax', 3, x, y); next_row(y);
   EditParam(obj, 'ITImin', 3, x, y); next_row(y);
   next_column(x); y=5;
   
   MenuParam(obj, 'VPDmax', {0.001, 0.1, 0.2, 0.4, 0.6, 0.8}, 0.001, x, y);
   next_row(y);
   MenuParam(obj, 'VPDmin', {0.001, 0.1, 0.2, 0.3, 0.4}, 0.001, x, y);
   next_row(y);

   MenuParam(obj, 'AfterBiasChoice', {'No effect', 'ITI'}, 1, x, y);next_row(y);
   MenuParam(obj, 'DelayToReward', {0.2,0.3,0.4,0.5,0.6,0.8,1.0}, 0.2, x, y);
   next_row(y);
   MenuParam(obj, 'ValidDrinkDelay', {1, 2, 3, 5, 10, 20}, 20, x, y);next_row(y, 1.5);
   MenuParam(obj, 'ValidChoiceDelay', {1, 2, 3, 5, 10, 20}, 20, x, y);next_row(y, 1.5);
   MenuParam(obj, 'GoTone', {'OFF','ON'}, 2, x, y); next_row(y);
   MenuParam(obj, 'CueTone', {'OFF', 'ON'}, 1, x, y); next_row(y, 1.5);
   MenuParam(obj, 'SideLight', {'ON', 'OFF'}, 1, x, y); next_row(y);
   MenuParam(obj, 'CenterLight', {'ON', 'OFF'}, 1, x, y); next_row(y, 1.5);
   
   MenuParam(obj, 'BiasCorrect', {'OFF', 'ON'}, 2, x, y); next_row(y);
   MenuParam(obj, 'Threshold', {6,7,8,9,10}, 10, x, y); next_row(y, 1.5);
   
   set(value(myfig), ...
      'Visible', 'off', 'MenuBar', 'none', 'Name', 'Basic Parameters', ...
      'NumberTitle', 'off', 'CloseRequestFcn', ...
      ['ParamsSection(' class(obj) '(''empty''), ''basic_param_hide'')']);
  set(value(myfig), 'Position', [670 30 410 300]);
  x=oldx; y=oldy; figure(fig);
        
    case 'valverightlarge',
        if value(ValveRightLarge)<=0,
            ValveRightLarge.value=0.001;
        end;
        if value(ValveRightLarge)<value(ValveRightSmall),
            ValveRightSmall.value=value(ValveRightLarge);
        end;
    case 'valverightsmall',
        if value(ValveRightSmall)<=0,
            ValveRightSmall.value=0;
        end;
        if value(ValveRightSmall)>value(ValveRightLarge),
            ValveRightLarge.value=value(ValveRightSmall);
        end;
    case 'valveleftlarge',
        if value(ValveLeftLarge)<+0,
            ValveLeftLarge.value=0.001;
        end;
        if value(ValveLeftLarge)<value(ValveLeftSmall),
            ValveLeftSmall.value=value(ValveLeftLarge);
        end;
    case 'valveleftsmall',
        if value(ValveLeftSmall)<0,
            ValveLeftSmall.value=0;
        end;
        if value(ValveLeftSmall)>value(ValveLeftLarge),
            ValveLeftLarge.value=value(ValveLeftSmall);
        end;
        
    case 'beginner_interval',
        if value(Beginner_Int_Min)>value(Beginner_Int_Max),
            Beginner_Int_Min.value=0;
        end;

    case 'basic_param_view',
        switch value(BasicParams)
            case 'hidden',
                set(value(myfig), 'Visible', 'off');

            case 'view',
                set(value(myfig), 'Visible', 'on');
        end;
        
    case 'basic_param_hide',
        BasicParams.value='hidden';
        set(value(myfig), 'Visible', 'off');
        
    case 'delete'
        delete(value(myfig));
        
 otherwise,
   error(['Don''t know how to deal with action ' action]);
   
end;