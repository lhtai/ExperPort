function [x, y, SideBias] = StageSection(obj, action, x, y);    
%
%
% args:    x, y                 current UI pos, in pixels
%          obj                  A masa-operant_obj object
%
% returns: x, y                 updated UI pos
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

GetSoloFunctionArgs;
% SoloFunction('StageSection', ...
%              'rw_args',{'Beginner', 'Beginner_Int_Min','Beginner_Int_Max', ...
%              'VPDmin', 'VPDmax', ...
%              'ToneCue', 'BiasCorrect', 'ValidAnswerDelay', ...
%              'DelayToReward', 'SoundSPL', 'ChordSPL', 'ScheduleAutoChange'}, ...
%              'ro_args',{'n_done_trials', 'maxtrials', 'BiasCorrect','Threshold', ...
%                         'TrialData'});

persistent changeflag atleast num_aft_vpdchange num_aft_switch vpdstage ...
    good_switch block_type side leftbias rightbias
switch action,
    case 'init',
        fig=gcf;
        MenuParam(obj, 'StageParams', {'view', 'hidden'}, 1, x,y); next_row(y);
        set_callback(StageParams, {'StageSection', ...
            'tracker_param_view'});
        oldx=x; oldy=y; x=1; y=1;
        SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable',0);
        
%         screen_size = get(0, 'ScreenSize');
        set(value(myfig),'position',[150   400   200    40]); 
        set(value(myfig), ...
            'Visible', 'on', 'MenuBar', 'none', 'Name', 'Stage Parameters', ...
            'NumberTitle', 'off', 'CloseRequestFcn', ...
            ['StageSection(' class(obj) '(''empty''), ''tracker_param_hide'')']);
        
        DispParam(obj, 'SideBias', 'N',x,y);next_row(y);
        MenuParam(obj, 'Stage', {1,2,3,4,5,6,7,8},1,x,y);next_row(y);
        set_callback(Stage, {'StageSection', 'changeflag'});
        
        changeflag=0;
        atleast=0;
        num_aft_vpdchange=0;
        num_aft_switch=0;
        vpdstage=0;
        good_switch=0;
        block_type=(rand<=0.5)+2;
        leftbias=0;
        rightbias=0;
        
        figure(fig);x=oldx;y=oldy;
        
    case 'track_and_check',
        choice=TrialData.choice;
        cpoke=TrialData.cpoke;
        sh_poke=TrialData.short_poke;
        %check bias
        if strcmp(value(BiasCorrect),'ON'),
            if choice(n_done_trials)==1,
                leftbias=leftbias+1;
                rightbias=0;
            elseif choice(n_done_trials)==2,
                leftbias=0;
                rightbias=rightbias+1;
            end;
            if leftbias>=value(Threshold),
                SideBias.value='L';
            elseif rightbias>=value(Threshold),
                SideBias.value='R';
            else,
                SideBias.value='N';
            end;
        end;
        switch value(Stage),
            case 1,
                atleast=atleast+1;
                if atleast<40,
                    return;
                end;
                if length(find(choice(n_done_trials-39:n_done_trials)==1| ...
                        choice(n_done_trials-39:n_done_trials)==2))>=36,
                    StageSection(obj, 'go_stage2');
                end;
            case 2,
                atleast=atleast+1;
                if atleast<20,
                    return;
                end;
                if length(find(choice(n_done_trials-19:n_done_trials)==1| ...
                        choice(n_done_trials-19:n_done_trials)==2))>=18,
                    StageSection(obj, 'go_stage3');
                end;
             case 3,
                atleast=atleast+1;
                if atleast<20,
                    return;
                end;
                if length(find(choice(n_done_trials-19:n_done_trials)==1| ...
                        choice(n_done_trials-19:n_done_trials)==2))>=18,
                    StageSection(obj, 'go_stage4');
                end;
             case 4,
                atleast=atleast+1;
                if atleast<20,
                    return;
                end;
                if length(find(choice(n_done_trials-19:n_done_trials)==1| ...
                        choice(n_done_trials-19:n_done_trials)==2))>=18,
                    StageSection(obj, 'go_stage5');
                end;
             case 5,
                atleast=atleast+1;
                if atleast<20,
                    return;
                end;
                if length(find(choice(n_done_trials-19:n_done_trials)==1| ...
                        choice(n_done_trials-19:n_done_trials)==2))>=18,
                    if length(find(cpoke(n_done_trials-19:n_done_trials)==1))>=18,
                        StageSection(obj, 'go_stage6');
                    end;
                end;
             case 6,
                num_aft_vpdchange=num_aft_vpdchange+1;
                num_aft_switch=num_aft_switch+1;
                
                if num_aft_vpdchange>=20,
                    if length(find(sh_poke(n_done_trials-19:n_done_trials)==1))<=6,
                        vpdstage=min(4,vpdstage+1);
                        StageSection(obj, 'go_stage6');
                        num_aft_vpdchange=0;
                    end;
                end;
                if num_aft_switch>=20,
                    if length(find(choice(n_done_trials-19:n_done_trials)==large_side))>=16,
                        if num_aft_switch<=30, good_switch=good_switch+1;end;
                        block_type=5-block_type; %switch large_side
                        StageSection(obj, 'go_stage6');
                        num_aft_switch=0;
                    end;
                end;
                if (vpdstage>=4&good_switch>=4),
                    StageSection(obj, 'go_stage7');
                end;
             case 7,

             case 8,
                 %nothing
        end;
 case 'changeflag',
     changeflag=1;
 case 'check_changeflag',
     if changeflag==1,
         StageSection(obj, 'change');
         changeflag=0;
     end;
 case 'change',
     switch value(Stage),
         case 1, StageSection(obj,'go_stage1');
         case 2, StageSection(obj,'go_stage2');
         case 3, StageSection(obj,'go_stage3');
         case 4, StageSection(obj,'go_stage4');
         case 5, StageSection(obj,'go_stage5');
         case 6, StageSection(obj,'go_stage6');
         case 7, StageSection(obj,'go_stage7');
         case 8, StageSection(obj,'go_stage8');
     end;
 case 'go_stage1',
     atleast=0;
     Beginner.value='ON';
     ToneCue.value='OFF';
     ValidAnswerDelay.value=20;
     BiasCorrect.value='OFF';
     Beginner_Int_Min.value=0;
     Beginner_Int_Max.value=5;
     DelayToReward.value=0.2;
     ChordSPL.value=60;
     ScheduleAutoChange.value='OFF';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=1;
 case 'go_stage2',
     atleast=0;
     Beginner.value='ON';
     ToneCue.value='ON';
     ValidAnswerDelay.value=20;
     BiasCorrect.value='OFF';
     Beginner_Int_Min.value=5;
     Beginner_Int_Max.value=10;
     DelayToReward.value=0.2;
     SoundSPL.value=44;
     ChordSPL.value=60;
     ScheduleAutoChange.value='OFF';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=2;
 case 'go_stage3',
     atleast=0;
     Beginner.value='ON';
     ToneCue.value='ON';
     ValidAnswerDelay.value=20;
     BiasCorrect.value='OFF';
     Beginner_Int_Min.value=10;
     Beginner_Int_Max.value=20;
     DelayToReward.value=0.2;
     SoundSPL.value=48;
     ChordSPL.value=60;
     ScheduleAutoChange.value='OFF';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=3;
  case 'go_stage4',
     atleast=0;
     Beginner.value='ON';
     BiasCorrect.value='ON';
     ValidAnswerDelay.value=10;
     Beginner_Int_Min.value=30;
     Beginner_Int_Max.value=60;
     DelayToReward.value=0.2;
     SoundSPL.value=52;
     ChordSPL.value=60;
     ScheduleAutoChange.value='OFF';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=4;
  case 'go_stage5',
     atleast=0;
     Beginner.value='ON';
     ToneCue.value='ON';
     ValidAnswerDelay.value=5;
     BiasCorrect.value='ON';
     Beginner_Int_Min.value=100;
     Beginner_Int_Max.value=300;
     DelayToReward.value=0.2;
     SoundSPL.value=56;
     ChordSPL.value=60;
     ScheduleAutoChange.value='OFF';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=5;
  case 'go_stage6',
     atleast=0;
     Beginner.value='OFF';
     ToneCue.value='ON';
     ValidAnswerDelay.value=5;
     if vpdstage==0,VPDmin.value=0.001;VPDmax.value=0.1;
     else, VPDmin.value=vpdstage*0.1;VPDmax.value=vpdstage*0.2;
     end;         
     BiasCorrect.value='OFF';
     DelayToReward.value=0.3;
     SoundSPL.value=60;
     ChordSPL.value=60;
     BlockType.value=block_type;
     ScheduleAutoChange.value='OFF';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=6;
  case 'go_stage7',
     atleast=0;
     Beginner.value='OFF';
     ValidAnswerDelay.value=5;
     VPDmin.value=0.4;VPDmax.value=0.8;
     BiasCorrect.value='OFF';
     DelayToReward.value=0.4;
     SoundSPL.value=60;
     ChordSPL.value=60;
     ScheduleAutoChange.value='ON';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=7; 
  case 'go_stage8',
     atleast=0;  
     Beginner.value='OFF';
     ToneCue.value='ON';
     ValidAnswerDelay.value=5;
     VPDmin.value=0.4;VPDmax.value=0.8;
     BiasCorrect.value='OFF';
     DelayToReward.value=0.5;
     SoundSPL.value=60;
     ChordSPL.value=60;
     ScheduleAutoChange.value='ON';
     ScheduleSection(obj, 'changeflag');
     DisplaySection(obj, 'changeflag');
     Stage.value=8;
 case 'tracker_param_view',
     switch value(StageParams)
         case 'hidden',
             set(value(myfig), 'Visible', 'off');
         case 'view',
             set(value(myfig), 'Visible', 'on');
     end;
        
 case 'tracker_param_hide',
     StageParams.value='hidden';
     set(value(myfig), 'Visible', 'off');
 case 'delete',
     delete(value(myfig));
    
 otherwise,
        error(['Don''t know how to handle action ' action]);
end;    
  

