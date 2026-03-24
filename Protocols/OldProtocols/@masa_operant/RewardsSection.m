function [x, y, SideBias] = RewardsSection(obj, action, x, y);    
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
% SoloFunction('RewardsSection', 'rw_args', 'LastTrialEvents', ...
%    'ro_args', {'RealTimeStates', 'n_done_trials'});

switch action,
    case 'init',
        SoloParamHandle(obj, 'pstruct');
        MenuParam(obj, 'BiasCorrect', {'OFF', 'ON'}, 2, x, y); next_row(y);
        MenuParam(obj, 'Threshold', {6,7,8,9,10}, 10, x, y); next_row(y, 1.5);
        SoloParamHandle(obj, 'PAST10');
        PAST10.value=zeros(1, 10);
        SoloParamHandle(obj, 'SideBias');
        past10.value=zeros(1, 10);
        
        DispParam(obj, 'LeftRewards', 0, x, y); next_row(y);
        DispParam(obj, 'RightRewards',0, x, y); next_row(y);
%        DispParam(obj, 'Rewards',     0, x, y); next_row(y);
        DispParam(obj, 'Trials',      0, x, y); next_row(y);
        next_row(y);
        
        SoloParamHandle(obj, 'Reward', 'value', struct( ...
            'reward_time', zeros(1,100000), ...
            'reward_side', zeros(1,100000), ...
            'left_reward', zeros(1,100000), ...
            'right_reward', zeros(1,100000)));
        
%Initialize axes for plots
        SoloParamHandle(obj, 'axesR1', 'saveable', 0, ...
                  'value', axes('Position', [0.45 0.75 0.51 0.2]));
        xlabel('secs');
        set(value(axesR1), 'YTick', [-1 1], 'YTickLabel', {'Right', 'Left'});

        SoloParamHandle(obj, 'Rb', 'value', line([0], [0]), 'saveable', 0);
        set(value(b),  'Color', 'Rb', 'Marker', '.', 'LineStyle', 'none');
        
        SoloParamHandle(obj, 'axesR2', 'saveable', 0, ...
                  'value', axes('Position', [0.08 0.7 0.25 0.25]));
        set(value(axesR2), 'XLim', [-0.1 1], 'YLim', [-0.1 1]);
        SoloParamHandle(obj, 'Cumplot', 'value', plot(1, 1, 'b-'), 'saveable', 0);
        
%Initialize LastTrialEvents                
        LastTrialEvents.value = [];
        
%End of case 'init'

    case 'within_trial', %get and accumulate event every 350 ms
        Event = GetParam('rpbox', 'event', 'user');
        LastTrialEvents.value = [value(LastTrialEvents) ; Event]; 
        
    case 'update',
        evs = value(LastTrialEvents);
        %This seems to be necessary.
        if evs(end, 1)~=35,
            RewardsSection(obj, 'within_trial'); %get the last part of this trial
        end;
        
        pstruct.value = parse_trial(value(LastTrialEvents), RealTimeStates);
        
        Trials.value = Trials + 1;
        hit_history(n_done_trials)=1;
        
        if (rows(pstruct.left_reward)>1 | rows(pstruct.right_reward)>1),
            error('Reward delivery shoud be once per trial!');
        end;
        
        % Count rewards and Get Reward time and Reward side
        % Check side bias
        
        time=Reward.reward_time;
        side=Reward.reward_side;
        left=Reward.left_reward;
        right=Reward.right_reward;
        past10=value(PAST10);
        
        if rows(pstruct.left_reward)==1,
            time(value(Trials)) = pstruct.left_reward(1);
            side(value(Trials)) = 1; %'1' means left
            LeftRewards.value  = LeftRewards+1;
            past10=[past10(1, 2:10) 1]; %past10 = -10, -8, ...8, 10
        elseif rows(pstruct.right_reward)==1,
            time(value(Trials)) = pstruct.right_reward(1);
            side(value(Trials)) = -1; %'-1' means right
            RightRewards.value  = RightRewards+1;
            past10=[past10(1, 2:10) -1];
        else
            time(value(Trials)) = pstruct.cpoke(1);
            side(value(Trials)) = 0; %'0' means no reward
        end;
        
        left(value(Trials)) = value(LeftRewards);
        right(value(Trials)) = value(RightRewards);
        
        Reward.reward_time=time;
        Reward.reward_side=side;
        Reward.left_reward=left;
        Reward.right_reward=right;
        PAST10.value=past10;
        
        switch value(BiasCorrect)
            case 'OFF'
              SideBias.value = 'N';  
            case 'ON'
                if sum(past10==1)>=value(Threshold)   %sum(past10==1) is number of left reward.
                    SideBias.value = 'L';                          %sum(past10)=8 means 9 LEFT... 
                elseif sum(past10==(-1))>=value(Threshold)
                    SideBias.value = 'R';                          %sum(past10)=-10 means all RIGHT..        
                else
                    SideBias.value = 'N';
                end;
        end;
        RewardsSection(obj, 'update_plot');
    
    % end of case 'update'
    
    case 'update_plot'   
    % Update UIs        
        time=Reward.reward_time;
        side=Reward.reward_side;
        left=Reward.left_reward;
        right=Reward.right_reward;
        
        bldot = value(Rb); 
        set(bldot, 'XData', time(1:value(Trials)), 'YData', side(1:value(Trials)));
        from = 0;   to  = max(time)+1;
        bot  = -1.1;  top = 1.1;
        set(value(axesR1), 'XLim', [from to], 'YLim', [bot top]);

        set(value(Cumplot), 'XData', [0 left(1:value(Trials))], ...
                            'YData', [0 right(1:value(Trials))]);
        
        from2 =-0.1; to2=1+max(value(LeftRewards), value(RightRewards));
        bot2=-0.1; top2=to2;
        gridpts = [0:20:1000]; % must always contain 0
        set(value(axesR2), 'XTick', gridpts, 'XGrid','on','Xlim',[from2 to2], ...
                'YTick', gridpts, 'YGrid','on','Ylim',[bot2 top2]);   

% reset the events store
        push_history(LastTrialEvents);
        LastTrialEvents.value = [];
        
    otherwise,
        error(['Don''t know how to handle action ' action]);
end;    

%GetParam (within session get/reset in trial finished action) should be
%moved to another file
    

