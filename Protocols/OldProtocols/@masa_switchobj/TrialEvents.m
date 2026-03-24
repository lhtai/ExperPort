function [PokeStretch_history, StateStretch_history, ...
    PokeStretch, StateStretch, AlignOn, ...
    TrialData] = TrialEvents(obj, action);    
%  
%
%          obj                  A masa_operant_testobj object
%
% returns: x, y                 updated UI pos
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

GetSoloFunctionArgs;
% SoloFunction('TrialEvents', 'rw_args', {}, ...
%     'ro_args', {'RealTimeStates', 'n_done_trials', 'maxtrials'});

persistent lasttrialeventcounter machine

switch action,
    case 'init',
        SoloParamHandle(obj, 'LastTrialEvents', 'value', []);
        
        SoloParamHandle(obj, 'TrialData', 'value', struct( ...
            'cpoke', zeros(1,maxtrials), ...
            'choice', zeros(1,maxtrials), ...
            'short_poke', zeros(1,maxtrials), ...
            'response_time', zeros(1,maxtrials)));
        
        lasttrialeventcounter=1;
        
        SoloParamHandle(obj, 'PokeStretch','value', struct( ...
            'center', [], ...
            'left',   [], ...
            'right',  []));
        
        SoloParamHandle(obj, 'StateStretch', 'value', struct( ... %shoule be the same as RealTimestates
            'wait_for_cpoke',  [], ...  % Waiting for a center poke
            'cpoke',           [], ...  % Inside a center port
            'wait_for_apoke',  [], ...
            'short_poke',      [], ...
            'left_reward',     [], ...
            'right_reward',    [], ...
            'iti',             [], ...
            'state35',         []));
        
        SoloParamHandle(obj, 'AlignOn', 'value', struct( ...
            'Base', zeros(1,maxtrials), ...
            'WaitAnswer', zeros(1,maxtrials), ...
            'Answer', zeros(1,maxtrials)));
        
        SoloParamHandle(obj,'StateStretch_history');
        SoloParamHandle(obj,'PokeStretch_history');

       global fake_rp_box;
       global state_machine_server;

       if fake_rp_box==2,
           machine=RTLSM(state_machine_server);
       elseif fake_rp_box==3,
           machine=RPBox('getstatemachine');
       end;
%         SoloParamHandle(obj, 'Machine');
%         Machine.value=machine;

    case 'get',
%        machine=value(Machine);
       eventcounter=GetEventCounter(machine);
       events=GetEvents(machine,lasttrialeventcounter,eventcounter);
       lasttrialeventcounter=eventcounter; %lasttrialeventcounter(persistent) for next trial
       LastTrialEvents.value=events;

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    cinID=1; coutID=2; linID=4; loutID=8; rinID=16; routID=32; ainID=64; toutID=256;
    %%%%%%%%%%Data_for_StatePatch&PokeLine%%%%%%%%%%%%%
       %First, Data for PokeLine
       fname_poke=fieldnames(value(PokeStretch));
       for i=1:3,
           in_times=events(find(events(:,2)==2^(2*i-2)),3);
           out_times=events(find(events(:,2)==2^(2*i-1)),3);
           if ~isempty(out_times),
               ind=find(in_times<out_times(1)); %search for out before in (in within last trial)
               if isempty(ind),
                   in_times=[events(1,3);in_times]; %case out assoc with last_trial in, add trial start time on top of Cin!
               end;
           end;
           if ~isempty(in_times),
               ind=find(out_times>=in_times(end)); % search for in after out (in assoc with next-trial out)
               if isempty(ind),
                   out_times=[out_times;events(end,3)]; %case in assoc with next-trial out, add trial end time at the bottom of Cout!
               end;
           end;
           if size(in_times,1)~=size(out_times,1),
               warning('Ins, Outs number don''t match after correction');
               min_size=min(size(in_times,1),size(out_times,1));
               in_times=in_times(1:min_size);
               out_times=out_times(1:min_size);
               events
               i
           end;
           PokeStretch.(fname_poke{i})=[in_times out_times];
       end;
       PokeStretch_hitory{value(n_done_trials)}=value(PokeStretch);
       
       %Second, Data for State
       rts=value(RealTimeStates);
       fname_state=fieldnames(value(StateStretch));
       for i=1:size(fname_state,1),
           state01=ismember(events(:,4),rts.(fname_state{i}));
           if ~isempty(state01),
               ind_start=find(diff(state01)==1);
               if ~isempty(ind_start), ind_start=ind_start+1;end;
               if state01(1), ind_start=[1;ind_start];end;
               ind_stop=find(diff(state01)==-1);
               if ~isempty(ind_stop), ind_stop=ind_stop+1;end;
               if state01(end), ind_stop=[ind_stop;size(state01,1)];end;
           end;
           StateStretch.(fname_state{i})=[events(ind_start,3) events(ind_stop,3)];
       end;
       StateStretch_hitory{value(n_done_trials)}=value(StateStretch);
       
    %%%%%%%%%%Trial Data extraction%%%%%%%%%%
       rts=value(RealTimeStates);
       cpoke=TrialData.cpoke; choice=TrialData.choice;
       sh_poke=TrialData.short_poke;res_time=TrialData.response_time;
       
       idx_spk=find(events(:,4)==rts.short_poke(1));
       if ~isempty(idx_spk), sh_poke(n_done_trials)=1;end;
       
       idx_wcpk=find(events(:,4)==rts.wait_for_cpoke(1));
       if ~isempty(idx_wcpk),
           AlignOn.Base(n_done_trials)=events(idx_wcpk(1),3);
       else, warning('No Wait for CPoke State!');
       end;
       idx_waps=find(events(:,4)==rts.wait_for_apoke(1)); %search for centerpoke state
       if ~isempty(idx_waps),
           AlignOn.WaitAnswer(n_done_trials)=events(idx_waps(1),3);
           if events(idx_waps(1),2)==toutID,
               cpoke(n_done_trials)=1;
           elseif events(idx_waps(1),2)==ainID,
               cpoke(n_done_trials)=0;
           else,
               warning(['unexpected transition to cpoke state! id:' ...
                   num2str(events(idx_cin(1),2))]);
           end;
           idx_ans=find(ismember(events(idx_waps(1):end,4), ...
               [rts.left_reward rts.right_reward rts.iti(1)]));
           if ~isempty(idx_ans),
               idx_ans=idx_waps(1)+idx_ans(1)-1;
               AlignOn.Answer(n_done_trials)=events(idx_ans,3);
               if ismember(events(idx_ans,4),rts.left_reward),
                   res_time(n_done_trials)=events(idx_ans,3)-events(idx_waps(1),3);
                   choice(n_done_trials)=1; %choice left
               elseif ismember(events(idx_ans,4),rts.right_reward),
                   res_time(n_done_trials)=events(idx_ans,3)-events(idx_waps(1),3);
                   choice(n_done_trials)=2; %choice right
               elseif events(idx_ans,4)==rts.iti(1),
                   res_time(n_done_trials)=0;
                   choice(n_done_trials)=0;
               else,
                   warning(['don''t know this state' num2str(events(idx_ans,4))]);
               end;
           else, warning('Nither answer nor iti???');
           end;
       else, warning('No Wait for answer state');
       end;
       
       TrialData.cpoke=cpoke; TrialData.choice=choice;
       TrialData.short_poke=sh_poke; TrialData.response_time=res_time;
        
    case 'push_history_then_reset',
        push_history(LastTrialEvents);
        LastTrialEvents.value=[];
        
        push_history(PokeStretch);
        fname_poke=fieldnames(value(PokeStretch));
        for i=1:3, PokeStretch.(fname_poke{i})=[];end;
        
        push_history(StateStretch);
        fname_state=fieldnames(value(StateStretch));
        for i=1:size(fname_state,1),StateStretch.(fname_state{i})=[];end;
        
    case 'delete',
%         machine=value(Machine);
        if (~isa(machine, 'SoftSMMarkII')), 
            Close(machine);
        end;
    otherwise,
        error(['Don''t know how to deal with action ' action]);
end;    