function out=RPbox(varargin)
global exper fake_rp_box inputevents output_routing state_machine_server state_machine_ID
global private_hack_ignore_next_ready_to_start_trial
% What is the above hack variable? As currently configured through RPBox.m,
% all parts of a 'State512' call must be finished before
% ReadyToStartTrial(statemachine) is called. (In RPBox.m, ReadyToStartTrial
% is represented by a call to invokeWrapper(RP, 'SoftTrg', 10) at the end
% of rpbox('State512').) But that means that there might be a bunch of
% things being done *after* the next trial's state matrix has already been
% sent and the trial is ready to go, yet the trial doesn't start yet. If
% you send the state matrix with 4 arguments, rpbox('send_matrix', mtrx,
% arg3, arg4), where arg3 is the regular 3rd argument (see
% @RTLSM/SetStateMatrix.m for an explanation of that 3rd arg), then, when
% arg4 ~= 0, ReadyToStartTrial will be called immediately after sending the
% matrix and the behavior box will start the new trial immediately. This
% hack_variable will be set to 1, and the next ReadyToStartTrial call (from
% rpbox('State512')'s call to invokeWrapper(RP, 'SoftTrg', 10), will be
% ignored. When the call to invokeWrapper(Rp, 'SoftTrg', 10) is completed,
% the hack variable is reset to 0, no matter what its value before that
% call (see invokeWrapper.m).
%
% BOTTOM LINE FOR A USER: If you want to reduce your in-between-trials dead
% time, don't send your state matrix with rpbox('send_matrix', mtrx, arg3),
% but send it with rpbox('send_matrix', mtrx, arg3, 1). The rest will be
% taken care of for you. (arg3 should be whatever you were using before).
%   If you are one of those users that sends their state matrix using the
% @RTLSM object directly, through its SendStateMatrix.m method, then sorry:
% can't help you. Switch to dispatcher.
%   --Carlos.
%

if nargin > 0
    if isobject(varargin{1}) && strcmp(varargin{1}.Type,'Analog Input')
        action = 'RPtrig';
    else
        action = lower(varargin{1});
    end
else
    action = lower(get(gcbo,'tag'));
end

switch action

    case 'init'
        Message('control','Initializing RPBox');
        fig = ModuleFigure(me,'visible','off');
        hP = findobj(fig, 'Tag', 'ContainerPanel');
        hs = 100;
        h = 5;
        vs = 20;
        n = 0;

        n=n+.5;
        InitParam(me,'protocol_path','value',[pwd filesep 'Protocols']);
        InitParam(me,'LastTrialEventCounter','value',0);
        InitParam(me,'Trial_Events','value',[],'save',1);
        InitParam(me,'NewEvent','value',0);

        InitParam(me,'UpdatePeriod','ui','edit','value',350,'pref',0,'pos',[h n*vs hs*.7 vs]); n=n+1;
        SetParamUI(me,'UpdatePeriod','label','Update (ms)');
        InitRPTimer;
        InitParam(me,'EventTime','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'EventTime','label','Event Time');
        n=n+1;
        InitParam(me,'RunRPx','value',0,'ui','togglebutton','pref',0,'units','normal','pos',[hs*1.55 (n-2)*vs hs*.9 vs*3]);
        SetParamUI(me,'RunRPx','string','RunRPx','backgroundcolor',[0 .9 0],'fontweight','bold','fontsize',12,'fontname','Arial','label','');
        InitParam(me,'Run','value',0);

        InitParam(me,'Event','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'Event','label','State/Chan');
        n=n+1;
        InitParam(me,'EventCounter','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'EventCounter','label','Event Counter');
        InitParam(me,'LastEventCounter','Value',0);
        n=n+1;
        InitParam(me,'Clock','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'Clock','label','Clock');
        SetParam(me,'Clock','trial',zeros(3000,3).*NaN);
        n=n+1;
        InitParam(me,'State','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'State','label','State');

        n=n+1;
        InitParam(me,'Trial','ui','disp','value',1,'pref',0,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'Trial','label','Trial');
        n=n+1;
        InitParam(me,'updating','value',0);
        InitParam(me,'ProcessingState512', 'value', 0);
        InitParam(me,'RPDevice','value','');
        InitParam(me,'RPBitsOut','vlaue',[]);
        InitParam(me, 'RunStartEnabled', 'value', 1);
        InitForceTimeUp;
        InitBits; n=n+2.3;
        InitParam(me,'Protocols','ui','popupmenu','list',{' '},'value',1,'user',1,'pos',[h n*vs hs*1.7 vs]);
        n=n+1.2;
        InitParam(me,'Port_Number','ui','popupmenu','list',{'3 ports','4 ports','5 ports'},'value',1,'user',[3,4,5],'pos',[h n*vs hs*.7 vs]);
        n=n+1;
        InitRP;
        UpdateBits;
        pMenu;    % setup menu for protocols

        % message box
        InitParam(me,'message','ui','disp','value','Message shows up here','pos',[h n*vs hs*2+56 vs]);
        n = n+1;

        set(fig,'pos',[65 461-n*vs hs*2+60 n*vs],'visible','on');
        Message('control','');

    case 'trialready'
        SetParam(me,'message','');

    case 'load'
        LoadParams(me);
        if ExistParam(me, 'RP')
            SetParam(me,'RP',[]);
            InitRP;
            RP=GetParam(me,'RP');
            EventCounter=GetEventCounter(RP);
            SetParam(me,'LastEventCounter',EventCounter);
            SetParam(me,'LastTrialEventCounter',EventCounter);
        end
        if ExistParam(me, 'RPSound')
            InitRPSound;
        end
        %update bits GUI handle
        fig=findobj('type','figure','tag',me);
        hP = findobj(fig, 'Tag', 'ContainerPanel');
        nbit=length(findobj('parent',hP,'tag', 'Bit'));
        for i=1:nbit
            exper.rpbox.bit_h(i)=findobj('parent',hP,'tag', 'Bit','user',i-1);
        end
        InitRPTimer;
        SetParam(me,'RunRPx',0);
        SetParamUI(me,'RunRPx','backgroundcolor',[0 0.9 0],'string','RunRPx');
        SetParam(me,'Run','value',0);

    case 'update'
        if ExistParam(me, 'RP') && GetParam(me,'updating')==0
            RP=GetParam(me, 'RP');
            SetParam(me,'NewEvent',0);
            LastEventCounter= GetParam(me,'LastEventCounter');
            SetParam(me,'updating',1);
            State           = GetState(RP);
            EventCounter    = GetEventCounter(RP);
            Clock           = GetTime(RP);
            SetParam(me,'updating',0);
            SetParam(me,'State',State);
            SetParam(me,'Clock',Clock);
            % Input columns sometimes include SchedWaves, so it isn't
            % always 1:7. so we do this (the extra one is for Tup):
            nInputCols = length(GetInputEvents(RP))+1;
            localProcessingState512 = GetParam(me, 'ProcessingState512');
            localFoundState512Flag  = 0;

            if EventCounter>LastEventCounter
                % not backwards compatible with the old state machines under RP boxes by Tucker Davis Technologies.
                % Events = [state, chan, time, new_state]
                Events = GetEvents(RP, LastEventCounter+1, EventCounter);
                % Input columns sometimes include SchedWaves, so it isn't
                % always 1:11. so we do this (the extra one is for Tup):
                SetParam(me,'NewEvent',1);
                SetParam(me,'EventCounter',EventCounter);
                n_event=EventCounter-LastEventCounter;
                state    =zeros(1,n_event)*NaN;
                chan     =state;
                evnt_t   =state;
                new_state=state;
                event_n=1;

                for i=1:n_event
                    chan_chk = find(bitget(Events(i,2), 1:nInputCols));
                    state(event_n)  = Events(i,1);
                    evnt_t(event_n) = Events(i,3);
                    new_state(event_n) = Events(i,4);
                    if new_state(event_n) == 512
                        if localProcessingState512==0,
                            localFoundState512Flag = 1;
                        else
                        end
                    elseif new_state(event_n) == 0
                        if localProcessingState512==1,
                            localProcessingState512 = 0;
                            SetParam(me, 'ProcessingState512', 0);
                        end;
                    end;
                    if length(chan_chk)>1
                        SetParam(me,'message','more than one input at the same time');
                        for j=1:length(chan_chk)
                            state(event_n)     = Events(i,1);
                            chan(event_n)      = chan_chk(j);
                            evnt_t(event_n)    = Events(i,3);
                            new_state(event_n) = Events(i,4);
                            event_n=event_n+1;
                        end
                    elseif chan_chk
                        chan(event_n)=chan_chk(1);
                        event_n=event_n+1;
                    else
                        % SetParam(me,'message','event too fast to be detected','error');
                        chan(event_n)=0;
                        event_n=event_n+1;
                    end
                end
                SetParam(me,'Event','value',[num2str(state(end)) ' / ' num2str(chan(end))],'user',[state',chan',evnt_t',new_state']);
                SetParam(me,'EventTime','value',evnt_t(end));
                SetParam(me,'LastEventCounter',EventCounter);
            else
                SetParam(me,'Event','user',[]);
            end
            list=GetParam(me,'protocols','list');
            CallModules(list(GetParam(me,'protocols')),'update');

            if localFoundState512Flag
                if localProcessingState512==0,
                    SetParam(me, 'ProcessingState512', 1);
                    RPbox('state512');
                else
                end;
            elseif State == 0
                if localProcessingState512==1,
                    SetParam(me, 'ProcessingState512', 0);
                end;
            end;
        else
            SetParam(me,'message',['waiting to update,t=' num2str(GetParam('rpbox','Clock'))]);
        end
        rpTimer=GetParam(me,'rpTimer');
        if strcmp(get(rpTimer,'Running'),'off') && GetParam(me,'Run','value')
            start(rpTimer);
        elseif ~GetParam(me,'Run','value')
            SetParam(me, 'ProcessingState512', 0);
            SetParam(me,'RunRPx',0);
            RPbox('runrpx');
        end

    case 'state512'
        RP      =   GetParam(me, 'RP');
        Trial   =   GetParam(me,'Trial');
        Trial_Events          = GetParam(me,'Trial_Events');
        LastTrialEventCounter = GetParam(me,'LastTrialEventCounter');
        EventCounter          = GetEventCounter(RP);
        SetParam(me,'LastTrialEventCounter',EventCounter);
        n_events              = EventCounter-LastTrialEventCounter;
        nInputCols            = length(GetInputEvents(RP))+1;
        tevent = zeros(n_events,5)*NaN;
        event_n=1;
        TrialEvent       = GetEvents(RP,max(1,LastTrialEventCounter), EventCounter);
        for i=1:n_events
            tevent(event_n,1)=Trial;            %trial
            tevent(event_n,2)=TrialEvent(i,3);  %event time
            tevent(event_n,3)=TrialEvent(i,1);  %state
            tevent(event_n,5)=TrialEvent(i,4);  %new_state
            event_chan=find(bitget(TrialEvent(i,2),1:nInputCols));
            if length(event_chan)>1
                SetParam(me,'message','more than one input at the same time');
                for j=1:length(event_chan)
                    tevent(event_n,1)=Trial;            %trial
                    tevent(event_n,2)=TrialEvent(i,3);  %event time
                    tevent(event_n,3)=TrialEvent(i,1);  %state
                    tevent(event_n,4)=event_chan(j);    %chan
                    tevent(event_n,5)=TrialEvent(i,4);  %new_state
                    event_n=event_n+1;
                end
            elseif event_chan
                tevent(event_n,4)=event_chan(1);        %chan
                event_n=event_n+1;
            else
                % SetParam(me,'message','event too fast to be detected','error');
                tevent(event_n,4)=0;                    %chan
                event_n=event_n+1;
            end
        end
        SetParam(me,'Trial_Events',[Trial_Events ;tevent]);

        % for synchronizing pc and RP clock
          trial_clock=GetParam(me,'Clock','trial');
          pc_clock=hat;
          rp_clock = GetTime(RP);
          pc_clock2=hat;
          if (pc_clock2-pc_clock)*1000<55 % mSec
              trial_clock(Trial,:)=[pc_clock rp_clock pc_clock];
          end
          SetParam(me,'Clock','trial',trial_clock);
        %         SaveParamsTrial(me);
        protocols=GetParam('RPbox','protocols','list');
        CallModule(protocols{GetParam('RPbox','protocols')},'State512');
        %ReadyToStartTrial(RP);
        % put in code from invokeWrapper.m -- includes hack var which
        % ignores 'ready-to-start' signal
        if ~isempty(private_hack_ignore_next_ready_to_start_trial)  &&  ...
            private_hack_ignore_next_ready_to_start_trial == 1
        elseif GetParam(me,'Run','value')
            tic;
            RP = ReadyToStartTrial(RP);
            toc
        end;
        private_hack_ignore_next_ready_to_start_trial = 0;

        SetParam(me,'Trial',Trial+1);

    case 'close'
        SetParam('Control','Run',0);
        Control('Run');
        RP=GetParam(me, 'RP');
        Halt(RP);

    case 'reset'
        set(GetParam(me,'RunRpx','h'),'enable','inactive');
        SetParam(me,'message','RP reseting');
        Message('control','wait for RP (RP2/RM1) reseting');
        InitRP;
        UpdateBits;
        SetParam(me,'Trial',1);
        SetParam(me,'State',0);
        SetParam(me,'Clock',0);
        SetParam(me,'Clock','trial',zeros(3000,3).*NaN);
        SetParam(me,'EventCounter',0);
        SetParam(me,'Event',0);
        SetParam(me,'EventTime',0);
        SetParam(me,'LastEventCounter',0);
        SetParam(me,'LastTrialEventCounter',0);
        SetParam(me,'Trial_Events',[]);
        SetParam(me,'updating',0);
        SetParam(me,'message','RP reseted');
        Message('control','');
        ClearParamTrials(me);
        set(GetParam(me,'RunRPx','h'),'enable','on');

    case 'trigger'
        if ExistParam(me, 'RP')
            RP=GetParam(me, 'RP');
            Run(RP);
            if GetParam('control','trial')==1 && GetParam('control','slice')==1
                ForceTimeUp(RP);    % Trigger to generate a timeup event to go back to state 0
            end
        end

    case 'runstart_enable',  SetParam(me, 'RunStartEnabled', 1);

    case 'runstart_disable', SetParam(me, 'RunStartEnabled', 0);

    case 'runrpx'
        rehash;
        rpTimer=GetParam(me,'rpTimer');
        if GetParam(me,'RunRPx') && GetParam(me, 'RunStartEnabled')
            SetParamUI(me,'RunRPx','backgroundcolor',[0.9 0 0],'string','Running...');
            UpdatePeriod=GetParam(me,'UpdatePeriod')/1000; % update period in sec
            set(rpTimer,'Period',UpdatePeriod,'StartDelay',UpdatePeriod);    % set the requested update period
            SetParam(me,'Run','value',1);
            RPbox('trigger');
            start(rpTimer);
        else
            stop(rpTimer);
            SetParamUI(me,'RunRPx','backgroundcolor',[0 0.9 0],'string','RunRPx');
            RPbox('pause');
            SetParam(me,'Run','value',0);
            % auto_save
            pID         = GetParam(me,'protocols');
            pList       = GetParam('RPbox','protocols','list');
            filename = sprintf('%s_autosave.mat',[GetParam('control','expid') '_' pList{pID} '_' datestr(now,'mm-dd_HH_MM')]);
            pathname = GetParam('control','datapath');
            save([pathname '\' filename], 'exper');
        end

    case {'halt_RP','pause'}
        if ExistParam(me, 'RP')
            RP=GetParam(me, 'RP');
            Halt(RP);
        end

    case 'send_matrix'
        SetParam(me,'updating',1);
        if nargin==2,     send_matrix(varargin{2});
        elseif nargin==3, send_matrix(varargin{2}, varargin{3});
        elseif nargin==4
          if varargin{4}~=0
            send_matrix(varargin{2}, varargin{3});
            RP = GetParam(me,'RP');
            RP = ReadyToStartTrial(RP);
            RPbox('setstatemachine', RP);
            private_hack_ignore_next_ready_to_start_trial = 1;
            % See comments at top of RPBox.m for what the above hack variable is
          else
            send_matrix(varargin{2}, varargin{3});
          end;
        else              error('rp_box send_matrix needs one or two args, not more')
        end;
        SetParam(me,'updating',0);

    case 'send_statenames'
        send_statenames(varargin{2});

    case {'loadrpsound' 'loadrp3stereosound'}
        if nargin==2
            LoadRPSound(varargin{2});
        elseif nargin==3
            LoadRPSound(varargin{2},varargin{3});
        elseif nargin==4
            LoadRPSound(varargin{2},varargin{3},varargin{4});
        end
    case {'loadrpsound1' 'loadrp3stereosound1'}
        LoadRPSound(varargin{2}, 1);

    case {'loadrpsound2' 'loadrp3stereosound2'}
        LoadRPSound(varargin{2}, 2);

    case {'loadrpsound3' 'loadrp3stereosound3'}
        LoadRPSound(varargin{2}, 3);

        % ---

    case 'setsamplerate'
        SetSampleRate(varargin{2});

    case 'bit'
        % handle callback from the status panel or called with syntax:
        % RPbox('bit',value);       % 	value is 0 or 1
        % RPbox('bit',bits,value);  % 	bit is from 0 to 7
        if nargin <2
            % called from the object
            val = get(gcbo,'Value');
            h = gcbo;
            bit = get(h,'user');
        else
            % called from a function
            if nargin < 3
                val = varargin{2};
                bit = find(ones(size(val)))-1;
                h   = exper.rpbox.bit_h(bit+1);
            else
                bit = varargin{2};
                val = varargin{3};
                h   = exper.rpbox.bit_h(bit+1);
            end
        end

        RPBitsOut=GetParam(me,'RPBitsOut');
        for i=1:length(val)
            if RPBitsOut(bit(i)+1)>=0
                %change the color of the button
                if val(i)
                    if mod(bit(i),2)
                        set(h(i),'BackgroundColor',[1 1 0],'value',1);
                        RPBitsOut(bit(i)+1)=1;
                    else
                        set(h(i),'BackgroundColor',[1 0 0],'value',1);
                        RPBitsOut(bit(i)+1)=1;
                    end
                else
                    set(h(i),'BackgroundColor',get(gcf,'color'),'value',0);
                    RPBitsOut(bit(i)+1)=0;
                end
                % set the bit
                Bits_HighVal=bin2dec(sprintf('%d%d%d%d%d%d%d%d',RPBitsOut(31:-1:1).*RPBitsOut(31:-1:1)>0));
                if ExistParam('RPbox', 'RP')
                    RP=GetParam('RPbox', 'RP');
                    BypassDout(RP, Bits_HighVal);
                end
            end
        end
        SetParam(me,'RPBitsOut',RPBitsOut);

    case 'force_timeup'
         if ExistParam('RPbox','RP')
            RP=GetParam('RPbox', 'RP');
            ForceTimeUp(RP);
         end

    case 'forcestate0',
        if ExistParam('RPbox','RP')
            RP=GetParam('RPbox', 'RP');
            ForceState0(RP);
        end

    case 'forcestate',
        if ExistParam('RPbox','RP')
            RP=GetParam('RPbox', 'RP');
            ForceState(RP,varargin{2});
        end

    case 'port_number'
        if nargin==1
            name = questdlg('Would you like to close current protocol?');
            if strcmp(name,'Yes')
                SetParam(me,'protocols',1);
                eval([me '(''protocols'')']);
            end
        elseif nargin==2
            SetParam(me,'protocols',1);
            eval([me '(''protocols'')']);
            SetParam('RPbox','port_number',varargin{2});
        end
        UpdateRP(inputevents{GetParam(me,'port_number')},output_routing);
        pMenu;

    case 'protocols'
        pID         = GetParam(me,'protocols');
        pList       = GetParam('RPbox','protocols','list');

        % Sometimes the saved preferences muck with this thing, and it
        % has the wrong value on startup-- let's make sure that it is
        % in range:
        userID      = GetParam(me,'protocols','user');
        if userID > length(pList), userID = 1; end;

        LastProtocol= pList{userID};
        NewProtocol = pList{pID};
        if ~strcmpi(LastProtocol,'')
            if isfield(exper, lower(LastProtocol)),
                ModuleClose(LastProtocol);
            end;
        end
        if ~strcmpi(NewProtocol,'')
            if ismember(fake_rp_box, [2 3 4]),
                RP=GetParam('RPbox', 'RP');
                RP = Initialize(RP);
                RP = Run(RP);
                SetParam(me,'EventCounter',0);
                SetParam(me,'Event',0);
                SetParam(me,'EventTime',0);
                SetParam(me,'LastEventCounter',0);
                SetParam(me,'LastTrialEventCounter',0);
                SetParam(me,'Trial_Events',[]);
            end;
            ModuleInit(NewProtocol);
        end
        SetParam(me, 'ProcessingState512', 0);
        SetParam(me,'protocols','value',pID,'user',pID);
        SetParam(me,'message','load protocol');

    case {'initrpsound' 'initrp3stereosound'}
        InitRPSound;

    case {'initrp'}
        InitRP;

    case 'getsoundmachine'
        out = GetParam(me, 'RPSound');

    case 'getstatemachine'
        out = GetParam(me, 'RP');

    case 'setsoundmachine'
        SetParam(me, 'RPSound', varargin{2});
        out = varargin{2};

    case 'setstatemachine'
        SetParam(me,'RP',varargin{2});
        out = varargin{2};

    case 'get_state_matrix_nrows',
        if fake_rp_box ==0, out = 512; else out = 513; end;


end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function send_matrix(m, flag)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% m is the state matrix including timer, dio and ao values
% each row has:
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO
% there can be 1 to 512 rows, the 513th row is end of trial, added here
if size(m,1) > 512
    SetParam(me,'message','Warning: state 512 will be overwritten!','error');
end

if nargin<2, flag=0; end;
max_rows = RPbox('get_state_matrix_nrows');

% fill out the full state matrix into 513 rows
[rows columns]=size(m);
M=zeros(max_rows,columns); % max_rows of states and same input channel number
M(1:rows,1:columns)=m;

RP = RPbox('getstatemachine');
n_inputs=length(GetInputEvents(RP));

if flag==0,
    M(513,1:n_inputs)=512;
    M(513,n_inputs+2)=9999;
 %  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO
 %  512  512  512 512  512  512    0   99999  0  0]; % State 512 "End Of Trial"
else
end;

RP=GetParam(me, 'RP');
global fake_rp_box;
if fake_rp_box >= 2,
    SetStateMatrix(RP, M);
else
    error('this rpbox.m doesn''t work on old RPx machine/FakeRP-lunghao1/2');
end;


% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% function x = CallProtocol(protocol,func)
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % this is the function that calls the correct protocol
% global exper;
% feval(protocol,func);
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function pMenu
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
port_number_user=GetParam(me,'port_number','user');
port_number=port_number_user(GetParam(me,'port_number'));

if port_number==3
    w=dir([GetParam('RPbox','protocol_path') '\*.m']);
    wpn{1}='';
    for n=1:length(w)
        if ~strcmp(w(n).name(end-5:end-2),'port')
            wpn{length(wpn)+1} = w(n).name(1:end-2);
        end
    end
elseif port_number==4
    w=dir([GetParam('RPbox','protocol_path') '\*4port.m']);
    wpn{1}='';
    for n=1:length(w)
        wpn{length(wpn)+1} = w(n).name(1:end-2);
    end
elseif port_number==5
    w=dir([GetParam('RPbox','protocol_path') '\*5port.m']);
    wpn{1}='';
    for n=1:length(w)
        wpn{length(wpn)+1} = w(n).name(1:end-2);
    end
end
SetParam(me,'Protocols','value',1,'list',wpn);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function InitRP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%	Initialize RP (Realtime Processor) and load the finite state machine
%   If an RP object already exists; make sure it's done playing & def writing

global exper fake_rp_box state_machine_server state_machine_ID sound_machine_ID inputevents output_routing

if ExistParam(me, 'RP') && isobject(GetParam(me, 'RP'))
    RP = GetParam(me, 'RP');
    try [num host port] = GetStateMachine(RP);
    catch
        SetParam(me, 'RP',[]);
        eval([me '(''initrp'')']);
        return
    end
    if num==state_machine_ID && strcmp(host,state_machine_server) && port==3333 && ...
            prod(double(GetInputEvents(exper.rpbox.param.rp.value)==inputevents{GetParam(me,'port_number')}))==1
        Initialize(RP);
    else
        SetParam(me, 'RP',[]);
        eval([me '(''initrp'')']);
    end
else
    InitParam(me,'RP','value',[]);
    if fake_rp_box == 2, % RT-Linux State Machine
        RP = RTLSM(state_machine_server,3333,state_machine_ID);
    else
        error('This version of RPbox supports only RT-linux statemachine');
    end
    SetParam(me,'RPBitsOut',zeros(1,31));
    RP = SetInputEvents(RP,inputevents{GetParam(me,'port_number')}, 'ai');
    if isempty(output_routing)
        output_routing = { struct('type','dout','data', '0-30'); ...
          struct('type','ext','data',sprintf('%d',sound_machine_ID)) };
    end
    RP = SetOutputRouting(RP, output_routing);
    RP = SetJumpState(RP,512);
    SetParam(me,'RPDevice','value','RTLSM');
    SetParam(me,'RP',RP);
end

function UpdateRP(inputevents ,output_routing)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
global exper
if ExistParam(me, 'RP')
    SetParam(me,'RPBitsOut',zeros(1,31));
    RP = GetParam(me, 'RP');
    RP = SetInputEvents(RP, inputevents, 'ai');
    RP = SetOutputRouting(RP, output_routing);
    RP = SetJumpState(RP,512);
    SetParam(me,'RPDevice','value','RTLSM');
    SetParam(me,'RP',RP);
    Initialize(RP);
else
    Error('Can not update RP. It need to be initialized first!');
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function InitBits
%setup corresponding DIO out GUI buttons according to RPDevice
global exper
fig=findobj('type','figure','tag','rpbox');
hP = findobj(fig, 'Tag', 'ContainerPanel');
if ~isempty(fig)
    for i=2:2:31 % Max # of Dio outs
        name = sprintf('%d', i-1);
        % status panel
        h = uicontrol(hP,'string',name,'style','toggle','pos',[((i/2-1)*16)+5 155 16 16], ...
            'value', 0, 'tag', 'Bit', 'user', i-1, 'callback', callback, ...
            'BackgroundColor', get(fig,'color'));

        % save a set of handles to the toggles, which in turn
        % reference the bits
        exper.rpbox.bit_h(i) = h;
    end
    for i=1:2:31 % Max # of Dio outs
        name = sprintf('%d', i-1);
        % status panel
        h = uicontrol(hP,'string',name,'style','toggle','pos',[(((i-1)/2)*16)+5 175 16 16], ...
            'value', 0, 'tag', 'Bit', 'user', i-1, 'callback', callback, ...
            'BackgroundColor', get(fig,'color'));

        % save a set of handles to the toggles, which in turn
        % reference the bits
        exper.rpbox.bit_h(i) = h;
    end
    uicontrol(hP,'string','BitsOut','style','text','tag','RPDeviceBits',...
        'pos',[190 135 60 16],'BackgroundColor', get(fig,'color'));
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function UpdateBits
%Update corresponding DIO out GUI buttons according to RPDevice
global exper

RPDevice=GetParam(me,'RPDevice');
BitsAvailable=ones(1,31);
BitsAvailable(find(GetParam(me,'RPBitsOut')==-1))=0;
enable_str={'off','on'};
fig=findobj('type','figure','tag','rpbox');
if ~isempty(fig)
    for i=1:31 % Max # of Dio outs
        set(exper.rpbox.bit_h(i),'enable',enable_str{BitsAvailable(i)+1});
    end
    set(findobj(fig,'tag','RPDeviceBits'),'string',[RPDevice ' BitsOut'])
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=InitRPTimer
global exper
rpTimer=timerfind;
if isobject(rpTimer)
    delete(rpTimer);
end
rpTimer=timer('TimerFcn','updatetime=clock;','StopFcn','RPbox(''update'');','ErrorFcn','RPbox(''update'');','Period',GetParam(me,'UpdatePeriod')/1000,'ExecutionMode','fixedDelay','TasksToExecute',1);
if ExistParam(me,'rptimer')
    SetParam(me,'rpTimer','value',rpTimer);
else
    InitParam(me,'rpTimer','value',rpTimer);
end
out=1;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function InitForceTimeUp
%setup TimeUp GUI buttons
fig=findobj('type','figure','tag','rpbox');
hP = findobj(fig, 'Tag', 'ContainerPanel');
if ~isempty(fig)
    uicontrol(hP,'string','TimeUp','style','text','tag','RPDeviceAO',...
        'pos',[180 95 60 16],'BackgroundColor', get(fig,'color'));
    % status panel
    h = uicontrol(hP,'string','T','style','push','pos',[160 95 16 16], ...
        'value', 0, 'tag', 'force_timeup', 'user', 1, 'callback', callback, ...
        'BackgroundColor', get(fig,'color'));

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function InitRPSound

global exper fake_rp_box sound_machine_server sound_machine_ID sound_machine_port
if ExistParam(me, 'RPSound')&& isobject(GetParam(me, 'RPSound'))
    RPS=GetParam(me, 'RPSound');
else
    InitParam(me,'RPSound','value',[]);
    if fake_rp_box == 2,
        RPS = RTLSoundMachine(sound_machine_server,sound_machine_port,sound_machine_ID);
    else
        error('This version of RPbox supports only RT-linux statemachine');
    end
end

if ismember(fake_rp_box, 2)
    RPS = SetSampleRate(RPS, 200000);
else
    RPS = SetSampleRate(RPS, 48828);
end
    SetParam(me, 'RPSound',RPS);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%    LoadRPSound
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function LoadRPSound(beep, id, side)   % loads beep(id) sounds. id is an optional param and may be a vector

RPS=GetParam('RPbox', 'RPSound');
if size(beep{1},2)==2, beep{1} = beep{1}'; end; % turn it into a rows matrix
if length(beep)>=2 && rows(beep{2})>cols(beep{2}), beep{2} = beep{2}'; end;
if length(beep)>=3 && rows(beep{3})>cols(beep{3}), beep{3} = beep{3}'; end;
if nargin<2, id = 1:length(beep); end;

global fake_rp_box;
for i=1:length(id)
    if nargin==3
        RPS = LoadSound(RPS, id(i), beep{i},side);
    elseif id(i)==1 && ismember(fake_rp_box, [0 1 3 4]),
        RPS = LoadSound(RPS, 1, beep{1}(1,:), 'left');
        if size(beep{1},1)>1
            RPS = LoadSound(RPS, 1, beep{1}(2,:), 'right');
        end
    else
        RPS = LoadSound(RPS, id(i), beep{id(i)});
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [mfilename ';'];
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [id] = findRnum(cellname, str)
id = find(strcmp(cellname(1,:), str));
return;