function make_and_upload_state_matrix(obj, action)

GetSoloFunctionArgs;
%SoloFunction('make_and_upload_state_matrix', ...
%    'rw_args', 'RealTimeStates', ...
%    'ro_args', {'n_done_trials','ValveLeft', 'ValveRight', 'AfterShortPoke'...
%    'ValidPokeDuration', 'ValidAnswerDelay', 'ITImin', 'ITImax', 'Tone'});

switch action,
    case 'next_matrix',
        % Everything fine, skip init and proceed to next section of function

    case 'init'
        %amp = 0.095;
        %SoloParamHandle(obj, 'white_noise_len',   'value', 2);
        %SoloParamHandle(obj, 'white_noise_sound', 'value', ...
        %    amp*rand(1,floor(white_noise_len*50e6/1024)));

        %rpbox('loadrp3stereosound2', {[]; value(white_noise_sound)});

    otherwise,
        error(['Don''t know how to handle action ' action]);
end;

ntrials  = n_done_trials;
vvl     = ValveLeft;
vvr     = ValveRight;
vpd      = ValidPokeDuration;
vad      = ValidAnswerDelay;
iti      = (ITImax-ITImin)*rand + ITImin;
switch value(Tone)
    case 'OFF'
        start = 0;
        go = 0;
    case 'ON'
        start= 101;
        go = 1;
end;

if iti<=0,
    iti = 0.001;
end;

pstart      = 40;   % start of main program
rewardstart = 50;  % start of reward states program
ITI_state   = 90;

b  = pstart;      % base state for main program

%        Cin   Cout    Lin    Lout     Rin     Rout    Tup    Timer    Dout   Aout     
stm = [   b     b      b       b       b       b       b      0.01     0     0]; %state0

stm = [stm ; zeros(pstart-size(stm,1),10)]; %now stm has 40 rows

% State 35 for no-dead-time technology
stm(36,:) = [35 35   35 35   35 35    35  100 0 0]; 
RealTimeStates.state35 = 35;
RealTimeStates.dead_time = 35;

% Now to work
Wcpk = pstart;
CpkS = pstart+2;
SpkS = pstart+3;
Wapk = pstart+5;  % state in which we're waiting for a R or L poke

RealTimeStates.wait_for_cpoke = Wcpk;
RealTimeStates.cpoke = CpkS;
RealTimeStates.shortpoke = SpkS;
RealTimeStates.wait_for_apoke = Wapk;

LrwS = rewardstart+0;  % state that gives water on left  port
RrwS = rewardstart+1;  % state that gives water on right port

RealTimeStates.left_reward    = LrwS;
RealTimeStates.right_reward   = RrwS;

ItiS = ITI_state;

RealTimeStates.iti = ITI_state;

switch value(AfterShortPoke)
    case 'Try Again'
        Afsp=Wcpk+1;
        Ciwa=CpkS; %where to go on center poking at wait_for_answer state  
    case 'ITI'
        Afsp=ItiS;
        Ciwa=Wapk;   %where to go on center poking at wait_for_answer state
end;

Lapk=LrwS;  %left answer poke leads to left reward state
Rapk=RrwS;  %right answer poke leads to right reward state
switch value(SideBias)
    case 'N'           % no bias
        %nothing         
    case 'L'           % left bias 
        Lapk = Wapk;
    case 'R'           % right bias
        Rapk = Wapk;
end;
        
global fake_rp_box;

if vpd==0  %vpd = 0 means no need for center poke
    stm=[stm;
       Wapk    Wapk    Wapk   Wapk    Wapk   Wapk   Wapk    0.001   0       0] ; ... %state40: go to Wapk ASAP
    stm = [stm ; zeros(Wapk-size(stm,1),10)]; %now stm has 45 rows (max state 44)
       
    stm = [stm;    
        Wapk   Wapk   Lapk   Wapk    Rapk   Wapk    Wapk   Wapk     0   start] ; ... %now in Wapk(=state45): wait for r/l poke act
    
else
    stm = [stm ; ...
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1 0.001     0   start ; ... %state40: Wcpk wait for C poke
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1  100      0       0 ; ... %state41: wait for C poke
        CpkS   SpkS   CpkS   CpkS    CpkS   CpkS   Wapk    vpd      0       0 ;  ... %state42: CpkS Inside a center port 
        CpkS   SpkS   Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Afsp   0.001     0       0] ; ... %state43: SpkS Short Poke state 
    stm = [stm ; zeros(Wapk-size(stm,1),10)]; %now stm has 45 rows (max state 44)

    stm = [stm ; ...    
        Ciwa   Wapk   Lapk   Wapk    Rapk   Wapk    Wapk    vad      0      go] ; ... %now in Wapk(=state45): wait for r/l poke act
end

stm = [stm ; zeros(LrwS-size(stm,1),10)]; %now stm has 50 rows (max state 49)

%              Cin      Cout      Lin      Lout    Rin       Rout   Tup  Timer Dout Aout

% state_matrix for reward
stm =[ stm; ...
    LrwS   LrwS  LrwS   LrwS    LrwS   LrwS    ItiS    vvl      1        0 ; %now in LrwS
    RrwS   RrwS  RrwS   RrwS    RrwS   RrwS    ItiS    vvr      2        0]; %now in RrwS
stm = [stm ; zeros(ItiS-size(stm,1),10)]; %now stm has 90 rows (max state 89)

%state_matrix for ITI state
stm=[stm; ...
    ItiS   ItiS   ItiS   ItiS    ItiS   ItiS     35   iti     0       0 ];%ItiS(= state90)

% store for posterity
if ~exist('state_matrix', 'var'),
    SoloParamHandle(obj, 'state_matrix');
end;

state_matrix.value = stm;
rpbox('send_matrix', stm, 1);
rpbox('send_statenames', RealTimeStates);

% Store the latest RealTimeStates
push_history(RealTimeStates);

return;
