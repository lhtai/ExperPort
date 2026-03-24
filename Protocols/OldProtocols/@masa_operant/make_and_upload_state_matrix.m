function make_and_upload_state_matrix(obj, action)

GetSoloFunctionArgs;
%SoloFunction('make_and_upload_state_matrix', ...
%    'rw_args', 'RealTimeStates', ...
%    'ro_args', {'n_done_trials','ValveLeft', 'ValveRight', 'AfterShortPoke'...
%    'Cin_atWait', 'ValidAnswerDelay', 'ITImin', 'ITImax', 'Tone', ...
%    'VpdList', 'SideBias'});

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
vpdl     = VpdList(1,n_done_trials+1);
vpdr     = VpdList(2,n_done_trials+1);
vad      = ValidAnswerDelay;
iti      = (ITImax-ITImin)*rand + ITImin;
if iti<=0,
    iti = 0.001;
end;

global left1water;
global right1water;
lvid = left1water;
rvid = right1water;

switch value(Tone)
    case 'OFF'
        start =  0; golt = 0; gort = 0; gobt = 0;
    case 'ON'
        start= 101; golt = 1; gort = 2; gobt = 3;
end;

pstart      = 40;   % start of main program
rewardstart = 60;  % start of reward states program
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
SpkS = pstart+4; %short poke state
WlC = pstart+10;  % state in which we're waiting for a L poke in Center poke
WlO = pstart+11;  % state in which we're waiting for a L poke outside of the Center port
WrC = pstart+12;  % state in which we're waiting for a R poke in Center poke
WrO = pstart+13;  % state in which we're waiting for a R poke outside of the Center port
WlrC = pstart+14;  % state in which we're waiting for a R or L poke in Center poke
WlrO = pstart+15;  % state in which we're waiting for a R or L poke outside of Center port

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
    case 'ITI'
        Afsp=ItiS;
end;

switch value(Cin_atWait);
    case 'Try Again'
        Cilr=CpkS; Cil=CpkS; Cir=CpkS;
    case 'No effect'
        Cilr=WlrO; Cil=WlO; Cir=WrO;
end;

switch value(SideBias)
    case 'N'           % no bias
        Lalr=LrwS; Lal=LrwS; Lar=LrwS;
        Ralr=RrwS; Ral=RrwS; Rar=RrwS;         
    case 'L'           % left bias 
        Lalr=WlrO; Lal=WlO; Lar=WrO;
        Ralr=RrwS; Ral=RrwS; Rar=RrwS;
    case 'R'           % right bias
        Lalr=LrwS; Lal=LrwS; Lar=LrwS;
        Ralr=WlrO; Ral=WlO; Rar=WrO;
end;
        
global fake_rp_box;

svpd=min(vpdl, vpdr); %vpd of shorter side
avpd=abs(vpdl-vpdr);  %additional vpd for longer side

if (vpdl==0|vpdr==0),  %vpd = 0 means no need for center poke
    %in this case there is no start sound even if 'Tone' is 'ON'.
    stm=[stm;
       WlrO    WlrO    WlrO   WlrO    WlrO   WlrO   WlrO    0.001   0       0] ; ... %state40: go to WlrO ASAP
    stm = [stm ; zeros(WlrO-size(stm,1),10)]; %now stm has 55 rows (max state 54)
       
    stm = [stm;    
        WlrO   WlrO   Lalr   WlrO    Ralr   WlrO    WlrO   100     0   gobt] ; ... %now in WlrO(=state55): wait for r/l poke act
    
elseif (abs(vpdl-vpdr)<0.0001), %vpdl==vpdr
    stm = [stm ; ...
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1 0.001     0   start ; ... %state40: Wcpk wait for C poke
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1  100      0       0 ; ... %state41: wait for C poke
        CpkS   SpkS   CpkS   CpkS    CpkS   CpkS   WlrC    vpdl     0       0 ;  ... %state42: CpkS Inside a center port 
        Afsp   SpkS   Afsp   Afsp    Afsp   Afsp   Afsp   0.001     0       0] ; ... %state43: SpkS Short Poke state 
    stm = [stm ; zeros(WlrC-size(stm,1),10)]; %now stm has 54 rows (max state 53)

    stm = [stm ; ...    
        Cilr   WlrO   WlrO   WlrO    WlrO   WlrO    WlrO    100     0    gobt ; ... %now in WlrC
        Cilr   WlrO   Lalr   WlrO    Ralr   WlrO    ItiS    vad     0       0]; ... %now in WlrO

elseif vpdl<vpdr,
    stm=[stm ; ...
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1 0.001     0   start ; ... %state40: Wcpk wait for C poke
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1  100      0       0 ; ... %state41: wait for C poke
        CpkS   SpkS   CpkS   CpkS    CpkS   CpkS   WlC    vpdl      0       0 ;  ... %state42: CpkS Inside a center port 
        Afsp   SpkS   Afsp   Afsp    Afsp   Afsp   Afsp   0.001     0       0]; ... %state43: SpkS Short Poke state 
    stm = [stm ; zeros(WlC-size(stm,1),10)]; %now stm has 50 rows (max state 49)

    stm=[stm ; ...
        Cil    WlO    WlO    WlO     WlO    WlO    WlrC   avpd      0    golt ; ... %now in WlC
        Cil    WlO    Lal    WlO     WlO    WlO    ItiS   vad       0       0 ; ... %now in WlO
          0      0      0      0       0      0       0     0       0       0 ;
          0      0      0      0       0      0       0     0       0       0 ; ... 
        Cilr   WlrC   WlrO   WlrO    WlrO   WlrO   WlrO   100       0    gort ; ...%now in WlrC
        Cilr   WlrO   Lalr   WlrO    Ralr   WlrO   ItiS   vad       0       0]; ...%now in WlrO

elseif vpdl>vpdr,
    stm=[stm ; ...
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1 0.001     0   start ; ... %state40: Wcpk wait for C poke
        CpkS   Wcpk+1 Wcpk+1 Wcpk+1  Wcpk+1 Wcpk+1 Wcpk+1  100      0       0 ; ... %state41: wait for C poke
        CpkS   SpkS   CpkS   CpkS    CpkS   CpkS   WrC    vpdr      0       0 ;  ... %state42: CpkS Inside a center port 
        Afsp   SpkS   Afsp   Afsp    Afsp   Afsp   Afsp   0.001     0       0]; ... %state43: SpkS Short Poke state 
    stm=[stm; zeros(WrC-size(stm,1),10); %now stm has 52 rows (max state 51)
    
    stm=[stm;
        Cir    WrO    WrO    WrO     WrO    WrO    WlrC   avpd      0   gort ; ... %now in WrC 
        Cir    WrO    WrO    WrO     Rar    WrO    ItiS   vad       0      0 ; ... %now in WrO
        Cilr   WlrC   WlrO   WlrO    WlrO   WlrO   WlrO   100       0   golt ; ... %now in WlrC
        Cilr   WlrO   Lalr   WlrO    Ralr   WlrO   ItiS   vad       0      0]; ...%now in WlrO
end

stm = [stm ; zeros(LrwS-size(stm,1),10)]; %now stm has 60 rows (max state 59)

%              Cin      Cout      Lin      Lout    Rin       Rout   Tup  Timer Dout Aout

% state_matrix for reward
stm =[ stm; ...
    LrwS   LrwS  LrwS   LrwS    LrwS   LrwS    ItiS    vvl   lvid        0 ; %now in LrwS
    RrwS   RrwS  RrwS   RrwS    RrwS   RrwS    ItiS    vvr   rvid        0]; %now in RrwS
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
