function [x, y] = DisplaySection(obj, action, x, y);    
%
%
% args:    x, y                 current UI pos, in pixels
%          obj                  A masa-operant_obj object
%
% returns: x, y                 updated UI pos
%
% Updates (and stores) history of various measures of hit (or reward
% rates); e.g. Hit rate for Last 20 trials, # Right rewards, etc.,
% Also updates the on-screen hit-rate display
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

GetSoloFunctionArgs;
% SoloFunction('DisplaySection', ...
%              'rw_args',{}, ...
%              'ro_args', {'n_done_trials', 'maxtrials', ...
%              'RewardList', 'TrialData'});

persistent start_line_y choice_line_y cum_line_x cum_line_y l_bar_x l_bar_y ...
    r_bar_x r_bar_y no_choice_x no_choice_y changeflag

switch action,
    case 'init',
        fig=gcf;
        MenuParam(obj, 'MainDisplay', {'view', 'hidden'}, 1, x,y); next_row(y);
        set_callback(MainDisplay, {'DisplaySection', 'view'});
        oldx=x; oldy=y; x=1; y=1;
        SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable',0);
        
        screen_size = get(0, 'ScreenSize');
        set(value(myfig),'Position',[screen_size(3)-610 screen_size(4)-350 600 300]); 
        set(value(myfig), ...
            'Visible', 'on', 'MenuBar', 'none', 'Name', 'Main Display', ...
            'NumberTitle', 'off', 'CloseRequestFcn', ...
            ['DisplaySection(' class(obj) '(''empty''), ''hide'')']);
        
        DispParam(obj, 'RightRewards',0, x, y); next_row(y);
        DispParam(obj, 'LeftRewards', 0, x, y); next_row(y);
        next_column(x);y=1;
        DispParam(obj, 'Trials',      0, x, y); next_row(y,1.5);
        
        MenuParam(obj, 'Graph_Limits', {'latest', 'from, to'}, 1, x, y);
        next_row(y);
        set_callback(Graph_Limits, {'DisplaySection', 'graph_limits' ; ...
       'DisplaySection', 'axes_result1'});
        x2=x; y2=y;
        SoloParamHandle(obj, 'last_n', 'label', 'last', 'type', 'numedit', ...
       'value', 25, 'position', [x y 80 20]);
        SoloParamHandle(obj, 'next_n', 'label', 'next_n', 'type', 'numedit', ...
       'value', 5, 'position', [x+90 y 80 20]);
   
        x=x2; y=y2;
        SoloParamHandle(obj, 'start_time','label', 'start_T', 'type', 'numedit', ...
       'value', 1, 'position', [x y 80 20]);
        SoloParamHandle(obj, 'end_time','label', 'end_T', 'type', 'numedit', ...
       'value', 200, 'position', [x+90 y 80 20]); next_row(y);
        set_callback({last_n,next_n,start_time,end_time}, {'DisplaySection', 'axes_result1'});
   
        set([get_ghandle(start_time);get_lhandle(start_time)], 'Visible', 'off');
        set([get_ghandle(end_time);get_lhandle(end_time)], 'Visible', 'off');
         
%Initialize axes for plots
        SoloParamHandle(obj, 'axes1', 'saveable', 0, ...
                  'value', axes('Position', [0.35 0.3 0.64 0.65]));
        xlabel('trials');
        
        SoloParamHandle(obj, 'ChoiceLine', 'value', line([0], [0.5]), 'saveable', 0);
        set(value(ChoiceLine),  'Color', 'b', 'Marker', 'none', 'LineStyle', '-', ...
            'LineWidth', 2);
        SoloParamHandle(obj, 'StartChoiceLine', 'value', line([0], [0.5]), 'saveable', 0);
        set(value(StartChoiceLine),  'Color', [0.6784 0.9216 1.0000], ...
            'Marker','none','LineStyle', '-', 'LineWidth', 2);
        SoloParamHandle(obj, 'PossibleLRewLine', 'value', ...
            patch(zeros(4,1), 1.1*ones(4,1), 'w'), 'saveable', 0);
        set(value(PossibleLRewLine),  'EdgeColor', 'r');
        SoloParamHandle(obj, 'PossibleRRewLine', 'value', ...
            patch(zeros(4,1), -1.1*ones(4,1), 'w'), 'saveable', 0);
        set(value(PossibleRRewLine),  'EdgeColor', 'g');
        SoloParamHandle(obj, 'ActualLRewBar', 'value', ...
            patch(zeros(4,1), zeros(4,1), [0.9 0 0]), 'saveable', 0);
        set(value(ActualLRewBar), 'EdgeColor', 'r');
        SoloParamHandle(obj, 'ActualRRewBar', 'value', ...
            patch(zeros(4,1), zeros(4,1), [0 0.8 0]), 'saveable', 0);
        set(value(ActualRRewBar), 'EdgeColor', 'g');
        SoloParamHandle(obj, 'NoChoiceLine', 'value', line([0], [0.5]), 'saveable', 0);
        set(value(NoChoiceLine), 'Color','k','Marker','x','LineStyle','none');
        
        set(value(axes1), 'XLim', [0 maxtrials], 'YLim', [-0.5 1.5], ...
            'YTick', [0 1], 'YTickLabel', {'Right', 'Left'});
        
        SoloParamHandle(obj, 'axes2', 'saveable', 0, ...
                  'value', axes('Position', [0.08  0.34  0.2  0.58]));
        set(value(axes2), 'XLim', [-0.1 1], 'YLim', [-0.1 1], ...
            'PlotBoxAspectRatio', [1 1 1]);
        xlabel('right');ylabel('left');
        SoloParamHandle(obj, 'CumChoiceLine', 'value', line([0], [0]), 'saveable', 0);
        set(value(CumChoiceLine),'Color','b','Marker','none','LineStyle','-');
        
        start_line_x=[0];
        start_line_y=[0.5];
        choice_line_x=[];
        choice_line_y=[];
        cum_line_x=[0];
        cum_line_y=[0];
        l_bar_x=[];
        l_bar_y=[];
        r_bar_x=[];
        r_bar_y=[];
        no_choice_x=[];
        no_choice_y=[];
        
        x=oldx; y=oldy; figure(fig);
        
        DisplaySection(obj, 'change');
        changeflag=0;
        
    case 'axes_result1',           
        switch value(Graph_Limits);
            case 'latest',
                    from  = max(0, n_done_trials-last_n)-0.6;
                    to = from + value(last_n)+value(next_n)+0.6;
            case 'from, to',
                from  = value(start_time)-0.6;
                to = value(end_time)+0.6;
                if from >= to,
                    to = from +10.6;
                    end_time.value=from+10;
                end;
          otherwise error('whuh?');
        end;           

        bot  = -0.5;  top = 1.8;
        set(value(axes1), 'XLim', [from to], 'YLim', [bot top]);

    case 'update_result1',     
        choice=TrialData.choice(1:n_done_trials);
        reward_list=value(RewardList);reward_list=reward_list(:,1:n_done_trials);
        choice_line=value(ChoiceLine);
        start_choice_line=value(StartChoiceLine);
        l_bar=value(ActualLRewBar);
        r_bar=value(ActualRRewBar);
        no_choice=value(NoChoiceLine);
        
        if n_done_trials<=10,
            choice_ratio=0.5+length(find(choice==1))*0.05- ...
                length(find(choice==2))*0.05;
            start_line_y=[start_line_y choice_ratio];
            set(start_choice_line,'xdata',[0:n_done_trials],'ydata',start_line_y);
        end;
        if n_done_trials>=10,
            choice_ratio=0.5+length(find(choice(end-9:end)==1))*0.05- ...
               length(find(choice(end-9:end)==2))*0.05;
            choice_line_y=[choice_line_y choice_ratio];
            set(choice_line,'xdata',[10:n_done_trials],'ydata',choice_line_y);
        end;
        
        if choice(n_done_trials)==1, %left
            l_bar_x=[l_bar_x n_done_trials+[-0.5;0.5;0.5;-0.5]];
            l_bar_y=[l_bar_y 1.1+[0;0;reward_list(1,end)*0.15;reward_list(1,end)*0.15]];
            set(l_bar,'xdata', l_bar_x, 'ydata', l_bar_y);
        elseif choice(n_done_trials)==2, %right
            r_bar_x=[r_bar_x n_done_trials+[-0.5;0.5;0.5;-0.5]];
            r_bar_y=[r_bar_y -0.1-[0;0;reward_list(2,end)*0.15;reward_list(2,end)*0.15]];
            set(r_bar,'xdata', r_bar_x, 'ydata', r_bar_y);
        elseif choice(n_done_trials)==0,
            no_choice_x=[no_choice_x n_done_trials];
            no_choice_y=[no_choice_y 0.5];
            set(no_choice, 'xdata', no_choice_x, 'ydata', no_choice_y);
        end;        
        
        switch value(Graph_Limits);
            case 'latest',
                    from  = max(0, n_done_trials-last_n)-0.6;
                    to = from + value(last_n)+value(next_n)+0.6;
            case 'from, to',
                from  = value(start_time)-0.6;
                to = value(end_time)+0.6;
                if from >= to,
                    to = from +10.6;
                    end_time.value=from+10;
                end;
          otherwise error('whuh?');
        end;           
     
        bot  = -0.5;  top = 1.8;
        set(value(axes1), 'XLim', [from to], 'YLim', [bot top]);
        
    case 'update_result2'       
        choice=TrialData.choice(1:n_done_trials);
        cumulative_line=value(CumChoiceLine);
        
        cum_left=cum_line_y(end)+(choice(end)==1);
        cum_right=cum_line_x(end)+(choice(end)==2);
        cum_line_x=[cum_line_x cum_right];
        cum_line_y=[cum_line_y cum_left];
        
        set(cumulative_line, 'xdata', cum_line_x, 'ydata', cum_line_y);
        
        from2 =-0.1; to2=1+max(cum_left, cum_right);
        bot2=-0.1; top2=to2;
        gridpts = [0:50:1000]; % must always contain 0
        set(value(axes2), 'XTick', gridpts, 'XGrid','on','Xlim',[from2 to2], ...
                'YTick', gridpts, 'YGrid','on','Ylim',[bot2 top2]); 
            
        %update DispParam
        LeftRewards.value=cum_left;
        RightRewards.value=cum_right;
        Trials.value=n_done_trials;
        
    case 'redraw_results',
        %%% redraw result 1 %%%%%%%%%%%%%%%%%%%%%%%%
        choice=TrialData.choice(1:n_done_trials);
        reward_list=value(RewardList);reward_list=reward_list(:,1:n_done_trials);
        choice_line=value(ChoiceLine);
        start_choice_line=value(StartChoiceLine);
        l_bar=value(ActualLRewBar);
        r_bar=value(ActualRRewBar);
        no_choice=value(NoChoiceLine);
        cumulative_line=value(CumChoiceLine);
                
        if n_done_trials<=10,
            choice(find(choice==1))=0.05; choice(find(choice==2))=-0.05;
            for i=1:n_done_trials,
                start_line_y=start_line_y+ ...
                    [zeros(1,i) choice(1:n_done_trials-(i-1))]; %include x=0;y=0
            end;
            start_line_y=start_line_y+0.5;
            set(start_choice_line,'xdata',[0:n_done_trials],'ydata',start_line_y);
        end;
        if n_done_trials>10,
            choice(find(choice==1))=0.05; choice(find(choice==2))=-0.05;
            temp_line_y=0.5*ones(1,n_done_trials+1);
            for i=1:10,
                temp_line_y=temp_line_y+[zeros(1,i) choice(1:n_done_trials-(i-1))];
            end;
            start_line_y=temp_line_y(1:11); %1:11 correspondes to x=0:10
            choice_line_y=temp_line_y(11:end);
            set(start_choice_line,'xdata',[0:10],'ydata',start_line_y);
            set(choice_line,'xdata',[10:n_done_trials],'ydata',choice_line_y);
        end;
        
        %left
        ind_left=find(choice==0.05);
        l_bar_x=[ind_left-0.5;ind_left+0.5;ind_left+0.5;ind_left-0.5];
        l_bar_y=1.1+[zeros(2,length(ind_left));repmat(reward_list(1,ind_left)*0.15,2,1)];
        set(l_bar,'xdata', l_bar_x, 'ydata', l_bar_y);
        
        %right
        ind_right=find(choice==-0.05);
        r_bar_x=[ind_right-0.5;ind_right+0.5;ind_right+0.5;ind_right-0.5];
        r_bar_y=-0.1-[zeros(2,length(ind_right));repmat(reward_list(2,ind_right)*0.15,2,1)];
        set(r_bar,'xdata', r_bar_x, 'ydata', r_bar_y);
        
        %no choice
        no_choice_x=find(choice==0);
        no_choice_y=0.5*ones(1,length(find(choice==0)));
        set(no_choice, 'xdata', no_choice_x, 'ydata', no_choice_y);
     
        
        switch value(Graph_Limits);
            case 'latest',
                    from  = max(0, n_done_trials-last_n)-0.6;
                    to = from + value(last_n)+value(next_n)+0.6;
            case 'from, to',
                from  = value(start_time)-0.6;
                to = value(end_time)+0.6;
                if from >= to,
                    to = from +10.6;
                    end_time.value=from+10;
                end;
          otherwise error('whuh?');
        end;           
     
        bot  = -0.5;  top = 1.8;
        set(value(axes1), 'XLim', [from to], 'YLim', [bot top]);
        
        %%% redraw result 2 %%%%%%%%%%%%%%%%%%%%%%%%       
        cum_line_x=cumsum(choice==-0.05);
        cum_line_y=cumsum(choice==0.05);
        
        set(cumulative_line, 'xdata', cum_line_x, 'ydata', cum_line_y);
        
        from2 =-0.1; to2=1+max(cum_line_x(end), cum_line_y(end));
        bot2=-0.1; top2=to2;
        gridpts = [0:50:1000]; % must always contain 0
        set(value(axes2), 'XTick', gridpts, 'XGrid','on','Xlim',[from2 to2], ...
                'YTick', gridpts, 'YGrid','on','Ylim',[bot2 top2]); 
        
    case 'changeflag',
        changeflag=1;
        
    case 'check_changeflag',
        if changeflag==1,
            DisplaySection(obj, 'change');
            changeflag=0;
        end;
        
    case 'change',
        reward_list=value(RewardList);
        
        l_line=value(PossibleLRewLine);
        r_line=value(PossibleRRewLine);
                
        l_line_x=[0.5:maxtrials-0.5;1.5:maxtrials+0.5;
            1.5:maxtrials+0.5;0.5:maxtrials-0.5];
        l_line_y=1.1+[zeros(2,maxtrials);
            reward_list(1,1:maxtrials)*0.15;reward_list(1,1:maxtrials)*0.15];
        set(l_line, 'xdata', l_line_x, 'ydata', l_line_y);
        
        r_line_x=[0.5:maxtrials-0.5;1.5:maxtrials+0.5;
            1.5:maxtrials+0.5;0.5:maxtrials-0.5];
        r_line_y=-0.1-[zeros(2,maxtrials);
            reward_list(2,1:maxtrials)*0.15;reward_list(2,1:maxtrials)*0.15];
        set(r_line, 'xdata', r_line_x, 'ydata', r_line_y);
        
    case 'graph_limits', % ----  CASE TRIAL_LIMITS
        switch value(Graph_Limits),
            case 'latest',
                set([get_ghandle(last_n);    get_lhandle(last_n)],    'Visible', 'on');
                set([get_ghandle(next_n);    get_lhandle(next_n)],    'Visible', 'on');
                set([get_ghandle(start_time);get_lhandle(start_time)],'Visible','off');
                set([get_ghandle(end_time);  get_lhandle(end_time)],  'Visible','off');

            case 'from, to',
                set([get_ghandle(last_n);    get_lhandle(last_n)],    'Visible','off');
                set([get_ghandle(next_n);    get_lhandle(next_n)],    'Visible','off');
                set([get_ghandle(start_time);get_lhandle(start_time)],'Visible','on');
                set([get_ghandle(end_time);  get_lhandle(end_time)],  'Visible','on');

            otherwise,
                error(['Don''t recognize this trial_limits val: ' value(graph_limits)]);
        end;
        drawnow;
      
       case 'view',
           switch value(MainDisplay)
               case 'hidden',
                   set(value(myfig), 'Visible', 'off');
               case 'view',
                   set(value(myfig), 'Visible', 'on');
           end;

       case 'hide',
           RewardPlots.value='hidden';
           set(value(myfig), 'Visible', 'off');

       case 'delete'
           delete(value(myfig));
 
   otherwise,
        error(['Don''t know how to handle action ' action]);
end;    
  

