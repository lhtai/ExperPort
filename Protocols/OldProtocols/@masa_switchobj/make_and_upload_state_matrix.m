function make_and_upload_state_matrix(obj, action)

GetSoloFunctionArgs;
% SoloFunction('make_and_upload_state_matrix', ...
%     'rw_args', 'RealTimeStates', ...
%     'ro_args', {'n_done_trials','ValveLeftSmall', 'ValveLeftLarge', ...
%     'ValveRightSmall', 'ValveRightLarge', 'RewardList', ...
%     'DelayToReward', ...
%     'AfterBiasChoice', 'ITICpokeSuppress', ...
%     'LightCue', 'CenterLight', 'ToneCue', 'Chord', 'Noise', ...
%     'ITImin', 'ITImax', 'VPDmin', 'VPDmax', 'ValidAnswerDelay', ...
%     'Beginner', 'Beginner_Int_Min', 'Beginner_Int_Max', 'SideBias'});

switch action,
    case 'next_matrix',
%         % Everything fine, skip init and proceed to next section of function

    case 'init',
    
    case 'reinit' %call this case during the first trial might cause some troubles
        if n_done_trials>0, return; end;

    otherwise,
        error(['Don''t know how to handle action ' action]);
end;

%pass value of SoloParamHandle to local value
%parameters from ParamsSection
vvl_s     = ValveLeftSmall;
vvl_l     = ValveLeftLarge;
vvr_s     = ValveRightSmall;
vvr_l     = ValveRightLarge;
vpd       = (VPDmax-VPDmin)*rand + VPDmin;
vcd       = ValidChoiceDelay;
vdd       = ValidDrinkDelay;
d2rw      = DelayToReward;
iti       = (ITImax-ITImin)*rand + ITImin;

%parameters from ScheduleSection
watvol_l  = RewardList(1,n_done_trials+1);
watvol_r  = RewardList(2,n_done_trials+1);

if iti<0.004,
    iti = 0.004;
end;

%get digital output ID number
global left1water;
global right1water;
lvid = left1water;
rvid = right1water;

cledid = 2;
lledid = 8;
rledid = 32;

%assign state number to state name
base = 40;   % start state
itie = base;
wcpk = base+5;
cpks = base+10;
spks = base+15;
wapk = base+20;  % state in which we're waiting for a L poke in Center poke

lrws = base+30;  % state that gives water on left  port
rrws = base+40;  % state that gives water on right port

itis = base+50;

%water volume of next trial
%input value to vvl & vvr
if watvol_l==1, vvl=vvl_s;
elseif watvol_l==2, vvl=vvl_l;
end;

if watvol_r==1, vvr=vvr_s;
elseif watvol_r==2, vvr=vvr_l;
end;

%%%% controlable settings
switch value(SideLight), %Do you use Side Light?
    case 'OFF'
        l_lit=0; r_lit=0;
    case 'ON'
        l_lit=lledid; r_lit=rledid;
end;

switch value(CenterLight), %Do you use Center Light?
    case 'OFF'
        c_lit=0;
    case 'ON'
        c_lit=cledid;
end;

switch value(CueTone), %Do you use Cue Tone?
    case 'OFF'
        cutn = 0 ;
    case 'ON'
        cutn = 1;
end;

switch value(GoTone), %Do you want to play chord?
    case 'OFF'
        gotn =  0;
    case 'ON'
        gotn= 100;
end;

% switch value(ITICpokeSuppress), %Do you mind rat's center poking in ITI period?
%     case 'OFF',
%         iticin=32;
%     case 'ON',
%         iticin=33;
% end;
iticin=32;

lans=lrwS;
rans=rrwS;
switch value(SideBias),
    case 'N'           % no bias
        %nothing
    case 'L'           % left bias
        lans=wapk;
    case 'R'           % right bias
        rans=wapk;
end;

switch value(Beginner), %Does this rat beginner?
    case 'ON',
        balm=2^1;
        intvl = rand*(value(Beginner_Int_Max)-value(Beginner_Int_Min)) + ...
         value(Beginner_Int_Min);
    case 'OFF',
        balm=0;
        intvl=0.001; %no use
end;

%Save state number
RealTimeStates.wait_for_cpoke = [wcpk];
RealTimeStates.cpoke          = [cpks];
RealTimeStates.wait_for_apoke = [wapk:wapk+2];
RealTimeStates.left_reward  = [lrws:lrws+4];
RealTimeStates.right_reward = [rrws:rrws+4];
RealTimeStates.iti = [32:34 itie itis];
RealTimeStates.state35 = 35;

%now make state matrix
%at first, state 0 - 35
stm = zeros(100,13);
stm(:,10)=0.001; % in case for transition to unprepared state

%        Cin   Cout  Lin    Lout     Rin    Rout  Alin  Alout  Tup  Timer  Dout Aout Altrig    
stm(1,:) = ...
      [  base base  base   base     base   base  base  base   base 0.001    0     0 0]; %state0

%%%%% ITI. %%%%%
stm(33:35,:) = [iticin 32 32 32 32 32 32 32 35 iti-0.003 0 0      0 ; % normal iti
                33     33 33 33 33 33 33 33 34 0.001     0 -noise 0 ; % after error cin 
                33     34 34 34 34 34 34 34 35 iti-0.002 0  noise 0]; % after error cout
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      
% State 35 (start and end of ITI)
stm(36,:) = [33 35   35 35   35 35  35   35   32  0.001 0 0 0];       
        
global fake_rp_box;

%now main matrix
%state matrix for wait_for_center_poke
stm(itie+1,:) = ... %state40
   [itie   itie   itie   itie    itie   itie   itie    itie    wcpk   0.001  0 -noise balm]; ... %state40: end of ITI
    
stm(wcpk+1,:) = ... %state(45-46)
   [cpks   wcpk   wcpk   wcpk    wcpk   wcpk   wapk    wcpk    wcpk   10   0     0    0]; ... %state41: wcpk wait for C poke
  
stm(cpkS+1,:) = ... %state50 
   [cpkS   wcpk   cpks   cpks    cpks   cpks   cpks    cpks    wapk   vpd    c_lit  0  0] ; ... %cpks

stm(wapk+1,:) = ... %state60
   [wapk   wapk   lans   wapk    rans   wapk   wapk    wapk   itis   vcd   c_lit  gotn   -balm]; ... %now in Wait for Answer Poke State   

% state_matrix for reward
stm(lrws+1:lrws+4+1,:) = ... %state(70-74)
   [lrws   lrws   lrws   lrws+2  lrws   lrws    lrws+4 lrws   lrws    0     l_lit    tone 1; %InsideWaterPort
    lrws+1 lrws+1 lrws+1 lrws+2  lrws+1 lrws+1  lrws+4 lrws+1 lrws+1  0     l_lit       0 0; %ReenterWaterPort
    lrws+2 lrws+2 lrws+1 lrws+2  lrws+2 lrws+2  lrws+3 lrws+2 lrws+2  0     l_lit       0 0; %OutsideWaterPort
    lrws+3 lrws+3 lrws+4 lrws+3  lrws+3 lrws+3  lrws+3 lrws+3 itis    vad   l_lit       0 0; %OutsideWaterPort(wateravailable)
    lrws+4 lrws+4 lrws+4 lrws+4  lrws+4 lrws+4  lrws+4 lrws+4 itis    vvl   l_lit+lvid  0 0];%DeliverWater

if vvl<=0, stm(lrws+1:lrws+4+1,7)=itis; stm(wapk+2,3)=itis;end;

stm(rrws+1:rrws+4+1,:) = ... %state(80-84)
   [rrws   rrws   rrws   rrws    rrws   rrws+2  rrws+4 rrws   rrws    0     r_lit    tone 1; %now in rrws
    rrws+1 rrws+1 rrws+1 rrws+1  rrws+1 rrws+2  rrws+4 rrws+1 rrws+1  0     r_lit       0 0; %now in rrws+1
    rrws+2 rrws+2 rrws+2 rrws+2  rrws+1 rrws+2  rrws+3 rrws+2 rrws+2  0     r_lit       0 0;
    rrws+3 rrws+3 rrws+3 rrws+3  rrws+4 rrws+3  rrws+3 rrws+3 itis    vad   r_lit       0 0;
    rrws+4 rrws+4 rrws+4 rrws+4  rrws+4 rrws+4  rrws+4 rrws+4 itis    vvr   r_lit+rvid  0 0];

if vvr<=0, stm(rrws+1:rrws+4+1,7)=itis;stm(wapk+2,5)=itis; end; %if no reward go itis after reward delay

%state_matrix for ITI state
stm(itis+1,:) = ... %state90
   [itis   itis   itis   itis    itis   itis    itis   itis   35      0.001 0      noise -1]; %itis (=state90)

% store for posterity
if ~exist('state_matrix', 'var'),
    SoloParamHandle(obj, 'state_matrix');
end;

state_matrix.value = stm;
% rpbox('send_matrix', stm, 1);
% rpbox('send_statenames', RealTimeStates);

fsm = rpbox('getstatemachine');
switch class(fsm),
    case 'RTLSM',
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col dioline(-1:none) pre on refrac])
        fsm = SetInputEvents(fsm, [1 -1 2 -2 3 -3 0 0], 'ai');
        fsm = SetScheduledWaves(fsm, [0 6 7 -1 d2rw  0.001 0.001;   %SchedWaves for reward
                                      1 6 7 -1 intvl 0.001 0.001]); %SchedWaves for beginner
        fsm = SetStateMatrix(fsm, stm);
    case 'SoftSMMarkII',
        stm([lrws+1, lrws+1+1, lrws+2+1],[9:10])=[lrws+4 d2rw;lrws+4 d2rw; itis d2rw];
        stm([rrws+1, rrws+1+1, rrws+2+1],[9:10])=[rrws+4 d2rw;rrws+4 d2rw; itis d2rw]; 
        stm=[stm(:,1:6) stm(:,9:12)];
        fsm = SetStateMatrix(fsm, stm);
    otherwise, error(['don''t know this class' class(fsm)]);
end;
fsm = rpbox('setstatemachine', fsm);

% Store the latest RealTimeStates
push_history(RealTimeStates);

return;
