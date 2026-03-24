function [x, y, RewardList, ScheduleList, ScheduleAutoChange] = ...
    ScheduleSection(obj, action , x, y);    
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
% SoloFunction('ScheduleSection','rw_args',{}, ...
%     'ro_args',{'n_done_trials', 'maxtrials'});

persistent changeflag pseudorandomblock
switch action,
    case 'init',
        fig=gcf;
        MenuParam(obj, 'ScheduleParams', {'view', 'hidden'}, 1, x,y); next_row(y);
        set_callback(ScheduleParams, {'ScheduleSection', ...
            'schedule_param_view'});
        oldx=x; oldy=y; x=1; y=1;
        SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable',0);
        
%         screen_size = get(0, 'ScreenSize');
        set(value(myfig),'position', [460   350   200   120]); 
        set(value(myfig), ...
            'Visible', 'on', 'MenuBar', 'none', 'Name', 'Schedule Parameters', ...
            'NumberTitle', 'off', 'CloseRequestFcn', ...
            ['ScheduleSection(' class(obj) '(''empty''), ''schedule_param_hide'')']);
        
        EditParam(obj, 'RepeatRate_Num',1,x,y);next_row(y);
        EditParam(obj, 'RepeatRate_Den',2,x,y);next_row(y);
        
        PushbuttonParam(obj, 'Change', x, y); next_row(y,1.5);
        set_callback(Change, {'ScheduleSection','change_button'});
        
        MenuParam(obj, 'ScheduleAutoChange', {'OFF','ON'},1,x,y);next_row(y);
        set_callback(ScheduleAutoChange, ...
            {'ScheduleSection','changeflag'; ...
            'ScheduleSection', 'sched_autochange' ; ...
            'DisplaySection', 'changeflag'});
        MenuParam(obj, 'BlockType',{'S/S', 'S/L', 'L/S', 'L/L'},4,x,y);next_row(y);
        set_callback(BlockType, {'ScheduleSection', 'changeflag'});
        
        SoloParamHandle(obj,'RewardList','value',2*ones(2,maxtrials)); %at first all large
        SoloParamHandle(obj,'ScheduleList','value',ones(2,maxtrials));
        pseudorandomblock=10;
        ScheduleSection(obj, 'change');
        changeflag=0;
        
        figure(fig);x=oldx;y=oldy;
    case 'changeflag'
        changeflag=1;
    case 'check_changeflag',
        if changeflag==1,
            ScheduleSection(obj, 'change');
            changeflag=0;
        end;
    case 'change_button',
        if n_done_trials==0,
            ScheduleSection(obj,'change');
            DisplaySection(obj,'change');
        else,
            changeflag=1;
            DisplaySection(obj,'changeflag');
        end;
    case 'change',
        switch value(ScheduleAutoChange),
            case 'OFF',
                ScheduleSection(obj, 'change_manual');
            case 'ON',
                ScheduleSection(obj, 'change_auto');
        end;
    case 'change_manual',
        %change RewardList & ScheduleList 
        rewardlist=value(RewardList);
        schedlist=value(ScheduleList);
        switch value(BlockType),
            case 'S/S', blocktype=1;
            case 'S/L', blocktype=2;
            case 'L/S', blocktype=3;
            case 'L/L', blocktype=4;
        end;
        
        rem_trials=value(maxtrials)-value(n_done_trials);
        
        schedlist(n_done_trials+1:maxtrials)=blocktype;
        ScheduleList.value=schedlist; %New ScheduleList
        
        switch blocktype,
            case 1,
                rewardlist(:,n_done_trials+1:maxtrials)=1;
            case 2,
                rewardlist(1,n_done_trials+1:maxtrials)=1;
                rewardlist(2,n_done_trials+1:maxtrials)=2;
            case 3,
                rewardlist(1,n_done_trials+1:maxtrials)=2;
                rewardlist(2,n_done_trials+1:maxtrials)=1;
            case 4,
                rewardlist(:,n_done_trials+1:maxtrials)=2;
        end;
        RewardList.value=rewardlist; %New RewardList
        
 case 'change_auto',
     %use variable Schedule block
     %change RewardList & ScheduleList
     rewardlist=value(RewardList);
     schedlist=value(ScheduleList);
     n_blocktype=value(BlockType);%1:S/S, 2:S/L, 3:L/S, 4:L/L,
     repeatrate=value(RepeatRate_Num)/value(RepeatRate_Den);
     
     rem_trials=maxtrials-n_done_trials;
     
     n0=0;
     
     for i=1:remtrials,
        if rand<repeatrate,
           schedlist(1,n_done_trials+i)=schedlist(1,n_done_trials+i-1);
        else,
            schedlist(1,n_done_trials+i)=ceil(rand*4);
        end;
     end;
     schedlist(n_done_trials+1:maxtrials)=templist(1:rem_trials);
     ScheduleList.value=schedlist; %New ScheduleList
     
     ind_1=find(schedlist(n_done_trials+1:maxtrials)==1);
     ind_2=find(schedlist(n_done_trials+1:maxtrials)==2);
     ind_3=find(schedlist(n_done_trials+1:maxtrials)==3);
     ind_4=find(schedlist(n_done_trials+1:maxtrials)==4);
     
     rewardlist(:,ind_1+n_done_trials)=repmat([1;1],1,length(ind_1));
     rewardlist(:,ind_2+n_done_trials)=repmat([1;2],1,length(ind_2));
     rewardlist(:,ind_3+n_done_trials)=repmat([2;1],1,length(ind_3));
     rewardlist(:,ind_4+n_done_trials)=repmat([2;2],1,length(ind_4));
     RewardList.value=rewardlist; %New RewardList
 
 case 'sched_autochange',
     switch value(ScheduleAutoChange),
         case 'ON', set([get_ghandle(BlockType);get_lhandle(BlockType)],'Visible','off');
         case 'OFF', set([get_ghandle(BlockType);get_lhandle(BlockType)],'Visible','on');
     end;
     
     
 case 'schedule_param_view',
     switch value(ScheduleParams)
         case 'hidden',
             set(value(myfig), 'Visible', 'off');
         case 'view',
             set(value(myfig), 'Visible', 'on');
     end;
        
 case 'schedule_param_hide',
     ScheduleParams.value='hidden';
     set(value(myfig), 'Visible', 'off');
 case 'delete',
     delete(value(myfig));
    
   otherwise,
        error(['Don''t know how to handle action ' action]);
end;    
  

