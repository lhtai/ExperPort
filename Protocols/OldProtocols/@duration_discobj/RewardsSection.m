function [x, y, timeout_count] = RewardsSection(obj, action, x, y);
%
% [x, y] = InitRewards_Display(x, y, obj);
%
% args:    x, y                 current UI pos, in pixels
%          obj                  A locsamp3obj object
%
% returns: x, y                 updated UI pos
%
% Updates (and stores) history of various measures of hit (or reward
% rates); e.g. Hit rate for Last 15 trials, # Right rewards, etc.,
% Also updates the on-screen hit-rate display
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

GetSoloFunctionArgs;
% SoloFunction('RewardsSection', 'rw_args', {'LastTrialEvents', 'hit_history'}, ...
%    'ro_args', {'RealTimeStates', 'side_list', 'n_done_trials', 'n_started_trials'});

switch action,
    case 'init',

        SoloParamHandle(obj, 'LeftRewards', 'value', zeros(1, maxtrials)); %next_row(y);
        SoloParamHandle(obj, 'RightRewards', 'value',zeros(1, maxtrials)); %next_row(y);
        DispParam(obj, 'Rewards',     0, x, y); next_row(y);
        SoloParamHandle(obj,'RewardTracker', 'value', 0);
        DispParam(obj, 'Trials',      0, x, y); next_row(y);
        SoloParamHandle(obj,'TrialTracker', 'value', 0);

        next_row(y);

        DispParam(obj, 'Last10',      0, x, y, 'labelfraction',0.2); next_row(y);
        DispParam(obj, 'Last30',      0, x, y, 'labelfraction', 0.2); next_row(y);
        DispParam(obj, 'Last65',      0, x, y, 'labelfraction', 0.2); next_row(y);
        DispParam(obj, 'Last100',      0, x, y, 'labelfraction', 0.2); next_row(y);

        % hit rate tracker
        SoloParamHandle(obj,'Last10num', 'value', 0);
        SoloParamHandle(obj, 'Last15num', 'value', 0);
        SoloParamHandle(obj,'Last30num', 'value', 0);
          SoloParamHandle(obj,'Last50num', 'value', 0);
        SoloParamHandle(obj,'Last65num', 'value', 0);
        SoloParamHandle(obj,'Last100num', 'value', 0);

        % timeout tracker
        SoloParamHandle(obj, 'timeout_count', 'value', zeros(1,maxtrials));
        SoloParamHandle(obj, 'to_rate_Last25', 'value', 0);
        SoloParamHandle(obj, 'to_rate_Last15', 'value', 0);
        SoloParamHandle(obj, 'to_rate_Last10', 'value', 0);

        % ITI poke tracker
        SoloParamHandle(obj,'iti_poke_count', 'value', zeros(1,maxtrials));
        SoloParamHandle(obj, 'poke_rate_Last15', 'value',0);

        % practise counter
        SoloParamHandle(obj, 'practice_ctr', 'value', 0);

        next_row(y,0.5);

        DeclareGlobals(obj, 'ro_args', {'Last10num', 'Last15num', ...
            'Last30num', 'Last65num', 'Last100num', 'to_rate_Last15', ...
                            'poke_rate_Last15', 'LeftRewards', 'RightRewards'});

        LastTrialevents.value = [];

        SubheaderParam(obj, 'hitrt_sbh', 'Hit History', x, y); next_row(y);

    case 'update',
        TrialTracker.value = value(TrialTracker) + 1;
        sides_till_now = side_list(1:n_done_trials);
        Trials.value = sprintf('%i (L:%i, R:%i) ', value(TrialTracker), sum(sides_till_now), length(find(sides_till_now == 0)));
        evs = value(LastTrialEvents);
        rts = value(RealTimeStates);

        % Find first left-right response after tone:
        u = find(evs(:,1)==rts.wait_for_apoke  & (evs(:,2)==3 | evs(:,2)==5));
        if isempty(u), % no wat-for-answer poke, must've been direct delivery
            % Find dirdel state and first left-right response after that
            u = [];
            for k = 1:length(rts.left_dirdel), if find(evs(:,1)==rts.left_dirdel(k)), u = 1; end; end;
            for k = 1:length(rts.right_dirdel), if find(evs(:,1)==rts.right_dirdel(k)), u =1; end; end;
            if isempty(u), error(['No wait-for-answer, no dir del state!']); end;
            u2 = find(evs(u(1):end,2)==3  |  evs(u(1):end,2)==5);
            if isempty(u2), error('No left-right answer after dir del state!'); end;
            u = u2(1) + u(1)-1;
        end;
        % Now, did we go right when right was correct or left when left was
        % correct?
        if  (evs(u(1),2)==3  &  side_list(n_done_trials)==1)
            rew= value(LeftRewards); rew(n_done_trials)=1; LeftRewards.value= rew;
            hit_history(n_done_trials) = 1;
        elseif (evs(u(1),2)==5  &  side_list(n_done_trials)==0),
            rew=value(RightRewards); rew(n_done_trials)=1; RightRewards.value=rew;
            hit_history(n_done_trials) = 1;
        else
            hit_history(n_done_trials) = 0;
        end;

        %       u1 = find(evs(:,1) == rts.left_reward);
        %       u2 = find(evs(:,1) == rts.right_reward);

        % Count rewards
        %        if ~isempty(u1), rew = value(LeftRewards); rew(n_done_trials)=1; LeftRewards.value  = rew;  end;
        %        if ~isempty(u2), rew = value(RightRewards); rew(n_done_trials)=1; RightRewards.value = rew; end;
        %      if ~isempty(u1) | ~isempty(u2),
        if hit_history(n_done_trials) == 1, RewardTracker.value = value(RewardTracker)+1; end;
        %     end;
        % update Reward View
        rew_val = sprintf('%i (L:%i, R: %i) ', value(RewardTracker), sum(value(LeftRewards)), sum(value(RightRewards)));
        Rewards.value = rew_val;

        % Update the GUI
        for del=[10 15 30 50 65 100],
            mn = max([1 n_done_trials-del]);
            muhits = mean(hit_history(mn:n_done_trials));

            % calculate side-specific hits/misses
            left_trials = sum(side_list(mn:n_done_trials));
            rew = value(LeftRewards); lefthits = sum(rew(mn:n_done_trials));
            if left_trials == 0, lefthits=0; else lefthits = lefthits/left_trials; end;

            tmp = side_list(mn:n_done_trials); right_trials = length(find(tmp==0));
            rew=value(RightRewards); righthits = sum(rew(mn:n_done_trials));
            if right_trials == 0, righthits = 0; else righthits = righthits/right_trials; end;

            eval(['Last' num2str(del) 'num.value = muhits;']);
            if ((del ~= 15) && (del~=50))
                muhits_str = sprintf('%2.1f (L: %2.1f, R: %2.1f) ', muhits*100, lefthits*100, righthits*100);
                eval(['Last' num2str(del) '.value = muhits_str;']);
            end;
        end;


        % reset the events store
        push_history(LastTrialEvents);
        LastTrialEvents.value = [];

        % now calculate all the values needed for automation
        pstruct = parse_trial(get_history(LastTrialEvents,value(TrialTracker)), get_history(RealTimeStates,value(TrialTracker)));
        % timeout count
        temp = value(timeout_count);
        temp(value(TrialTracker)) = rows(pstruct.timeout); timeout_count.value = temp;
        % iti poke count
        [co lo ro] = pokes_during_iti({pstruct});
        temp = value(iti_poke_count);
        temp(value(TrialTracker)) = rows(co{1}) + rows(lo{1}) + rows(ro{1});
        iti_poke_count.value = temp;

        % calculate timeout rate
        for del = [25 10 15],
            mn = max([1 n_done_trials-del]);
            eval(['to_rate_Last' num2str(del) '.value = mean(timeout_count(mn:n_done_trials));']);;
        end;

        mn = max([1 n_done_trials-16]);
        poke_rate_Last15.value = mean(iti_poke_count(mn:n_done_trials));
        fprintf(1,'TO Rate is: %2.2f, and Poke rate is: %2.2f\n', value(to_rate_Last15), value(poke_rate_Last15));

    otherwise,
        error(['Don''t know how to handle action ' action]);
end;





