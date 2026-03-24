function [out] = TTL_Stimulator(varargin)

global exper fake_rp_box inputevents output_routing

if nargin > 0 
    action = lower(varargin{1});
else
    action = lower(get(gcbo,'tag'));
end

out=1;  
switch action
    case 'init',
        ModuleNeeds(me, {'rpbox'});
        SetParam(me,'priority','value',GetParam('rpbox','priority')+1);       
        fig = ModuleFigure(me,'visible','off');	
        
        hs = 100;
        h = 5;
        vs = 20;
        n = 0;

        n=n+.2;
        InitParam(me,'Input_Channel3','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel3','label','','string','Channel 3','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Output3_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6'},'value',1,'user',1,'pos',[h+hs*.8 n*vs hs*.5 vs]); 
        SetParamUI(me,'Output3_Channel','label','','enable','off','labelpos',[-hs*.6 vs*1 +hs*.05 0]);
        InitParam(me,'InitDelay3','ui','edit','value',20,'pos',[h+hs*1.55 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay3','label','','enable','off','labelpos',[-hs*.4 0 -hs*.29 0]);
        InitParam(me,'Sustain3','ui','edit','value',20,'pos',[h+hs*2.1 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain3','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Refraction3','ui','edit','value',20,'pos',[h+hs*2.68 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction3','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'n_pulse_per_trigger3','ui','edit','value',10,'user',10,'pos',[h+hs*3.3 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger3','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger3','ui','checkbox','pref',0,'value',1,'pos',[h+hs*3.7 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger3','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);
       
        n=n+1.3;
        InitParam(me,'Input_Channel2','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel2','label','','string','Channel 2','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Output2_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6'},'value',1,'user',1,'pos',[h+hs*.8 n*vs hs*.5 vs]); 
        SetParamUI(me,'Output2_Channel','label','','enable','off','labelpos',[-hs*.6 vs*1 +hs*.05 0]);
        InitParam(me,'InitDelay2','ui','edit','value',20,'pos',[h+hs*1.55 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Sustain2','ui','edit','value',30,'pos',[h+hs*2.1 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Refraction2','ui','edit','value',20,'pos',[h+hs*2.68 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'n_pulse_per_trigger2','ui','edit','value',10,'user',10,'pos',[h+hs*3.3 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger2','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger2','ui','checkbox','pref',0,'value',1,'pos',[h+hs*3.7 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger2','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);

        n=n+1.3;
        InitParam(me,'Input_Channel1','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel1','label','Input','string','Channel 1','labelpos',[-hs*.55 vs*1 -hs*.34 0]);
        InitParam(me,'Output1_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6'},'value',1,'user',1,'pos',[h+hs*.8 n*vs hs*.5 vs]);
        SetParamUI(me,'Output1_Channel','label','Output_Ch','enable','off','labelpos',[-hs*.6 vs*1 +hs*.05 0]);
        InitParam(me,'InitDelay1','ui','edit','value',20,'pos',[h+hs*1.55 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay1','label','Init. Delay','enable','off','labelpos',[-hs*.45 vs*1 +hs*.18 0]);
        InitParam(me,'Sustain1','ui','edit','value',30,'pos',[h+hs*2.1 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain1','label','Sustain','enable','off','labelpos',[-hs*0.4 vs*1 +hs*.1 0]);
        InitParam(me,'Refraction1','ui','edit','value',20,'pos',[h+hs*2.68 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction1','label','Refraction','enable','off','labelpos',[-hs*0.48 vs*1 +hs*.2 0]);
        InitParam(me,'n_pulse_per_trigger1','ui','edit','value',10,'user',10,'pos',[h+hs*3.3 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger1','label','n_pulse','enable','off','labelpos',[-hs*0.43 vs*1 +hs*.09 0]);
        InitParam(me,'inf_pulse_per_trigger1','ui','checkbox','pref',0,'value',1,'pos',[h+hs*3.7 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger1','label','Inf -ctrl by input','enable','off','labelpos',[-9 -vs*.4 hs*.26 vs*.5]);

        RP = rpbox('getstatemachine');
        RP = SetInputEvents(RP, [inputevents{GetParam('RPBox','port_number')}(1:6) zeros(1,9)], 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        RP = SetOutputRouting(RP, [output_routing(1:2);struct('type', 'sched_wave', 'data', '')]);
        output_routing=GetOutputRouting(RP);
        %SetScheduledWaves(machine, [trig_id(2^id for use) wave_in_col wave_out_col(-1:none) dioline(-1:none) sound_trig(0:none) pre on refrac])
        %         RP = SetScheduledWaves(RP,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        RP = SetStateMatrix(RP, [0 0  0 0  0 0  zeros(1,9) 0 180 0 0 0]);
        RP = rpbox('setstatemachine', RP);
        send_matrix;
        set(fig,'pos',[140 461-n*vs hs*5 (n+7)*vs],'visible','on');

    case {'input_channel1' 'input_channel2' 'input_channel3'}
        Ch=action(end);
        if GetParam(me,action)
            SetParamUI(me,['Output' Ch '_Channel'],'enable','on');
            SetParamUI(me,['InitDelay' Ch],'enable','on');
            SetParamUI(me,['Sustain' Ch],'enable','on');
            SetParamUI(me,['Refraction' Ch],'enable','on');
            SetParamUI(me,['inf_pulse_per_trigger' Ch],'enable','on');
            eval([me '(''inf_pulse_per_trigger' Ch ''');']);
        else
            SetParamUI(me,['Output' Ch '_Channel'],'enable','off');
            SetParamUI(me,['InitDelay' Ch],'enable','off');
            SetParamUI(me,['Sustain' Ch],'enable','off');
            SetParamUI(me,['Refraction' Ch],'enable','off');
            SetParamUI(me,['n_pulse_per_trigger' Ch],'enable','off');
            SetParamUI(me,['inf_pulse_per_trigger' Ch],'enable','off');
        end
        send_matrix;
    
    case {'inf_pulse_per_trigger1' 'inf_pulse_per_trigger2' 'inf_pulse_per_trigger3'}
        list_n_pls='n_pulse_per_trigger';
        list_n_pls=[list_n_pls action(end)];
        if GetParam(me,action)
            if GetParam(me,action,'user')==0
                SetParam(me,list_n_pls,'user',GetParam(me,list_n_pls));
            end
            SetParam(me,list_n_pls,'value',Inf);
            SetParamUI(me,list_n_pls,'enable','off');
            SetParam(me,action,'user',1);
        else
            SetParam(me,list_n_pls,GetParam(me,list_n_pls,'user'));
            SetParamUI(me,list_n_pls,'enable','on');
            SetParam(me,action,'user',0);
        end
        send_matrix;
        
    case {'output1_channel','output1_channe2','output1_channe3','initdelay1','initdelay2','initdelay3',...
            'sustain1','sustain2','sustain3','refraction1','refraction2','refraction3'}
        send_matrix;
        
        
    case 'trialready'

    case 'trialend'
        
    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        send_matrix;
        Message('control','');
        
    case 'update'
%         Event=Getparam('rpbox','event','user'); % [state,chan,event time]
%         for i=1:size(Event,1)
%             if Event(i,2)==1        %tone poke in
%                 SetParam(me,'TonePokeDur','user1',Event(i,3));
%                 SetParam(me,'nTonePoke',GetParam(me,'nTonePoke')+1);
%             elseif Event(i,2)==2    %tone poke out
%                 TonePokeDurUser1=GetParam(me,'TonePokeDur','user1');
%                 SetParam(me,'TonePokeDur','user2',Event(i,3));
%                 TonePokeDur=(Event(i,3)-TonePokeDurUser1)*1000;
%                 SetParam(me,'TonePokeDur',TonePokeDur);
%             end
%         end

        
        
    case 'state512'
        send_matrix;

    case 'close'
        RP = rpbox('getstatemachine');
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) pre on refrac])
        RP = SetInputEvents(RP, inputevents{GetParam('RPBox','port_number')}(1:6), 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        output_routing=[output_routing(1:2)];
        RP = SetOutputRouting(RP, output_routing);
        if fake_rp_box~=3
            RP = ClearScheduledWaves(RP);
        end
        RP = SetStateMatrix(RP, [0 0 0 0 0 0 0 180 0 0 ]);
        rpbox('setstatemachine', RP);
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=send_matrix(varargin)
global output_routing
out=0;
RP=GetParam('rpbox', 'RP');
out_ch_list=[-1 [0 1 2 3 4 5 6]+str2double(output_routing{1}.data(1:strfind(output_routing{1}.data,'-')-1))];
out1=out_ch_list(GetParam(me,'Output1_Channel'));
out2=out_ch_list(GetParam(me,'Output2_Channel'));
out3=out_ch_list(GetParam(me,'Output3_Channel'));
dly1=GetParam(me,'InitDelay1')/1000;
dly2=GetParam(me,'InitDelay2')/1000;
dly3=GetParam(me,'InitDelay3')/1000;
on1=GetParam(me,'Sustain1')/1000;
on2=GetParam(me,'Sustain2')/1000;
on3=GetParam(me,'Sustain3')/1000;
rfr1=(GetParam(me,'Refraction1')-1)/1000;
rfr2=(GetParam(me,'Refraction2')-1)/1000;
rfr3=(GetParam(me,'Refraction3')-1)/1000;
RP = rpbox('getstatemachine');
RP = SetScheduledWaves(RP,[0  6 -1  -1  0 dly1 .001     0;...
                           1 -1  7 out1 0   0  on1      0;...
                           2 -1  8  -1  0   0  on1+rfr1 0;...
                           3  9 -1  -1  0 dly2 .001     0;...
                           4 -1 10 out2 0   0  on2      0;...
                           5 -1 11  -1  0   0  on2+rfr2 0;...
                           6 12 -1  -1  0 dly3 .001     0;...
                           7 -1 13 out3 0   0  on3      0;...
                           8 -1 14  -1  0   0  on3+rfr3 0;]);  %sched_wave for fixed stimulus duration
RP = rpbox('setstatemachine', RP);
RPbox('send_matrix',state_matrix);
out=1;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_matrix(varargin)
% varargin={dd,vpd,rad,wpt,tns,tnd,tmo}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
global right1water left1water right2water left2water right1led left1led left2led right2led center1led
allled=center1led+left1led+right1led;
c1l=center1led;
out_ch_list=[-1 0 1 2 3 4 5 6];

for i=1:3
    Ch=num2str(i);
    o_ch(i)=out_ch_list(GetParam(me,['Output' Ch '_Channel']));
    dly(i)=(GetParam(me,['InitDelay' Ch]))/1000;
    on(i) =(GetParam(me,['Sustain' Ch])+200)/1000;
    rfr(i)=(GetParam(me,['Refraction' Ch])+200)/1000;
    nPz(i)=GetParam(me,['n_pulse_per_trigger' Ch]);
    iPz(i)=GetParam(me,['inf_pulse_per_trigger' Ch]);
end
onr=on+rfr;
t1=GetParam(me,'input_channel1')*1;
t2=GetParam(me,'input_channel2')*4;
t3=GetParam(me,'input_channel3')*7;
state_transition_matrix =[ ...
%  Cin Cout L1in L1out R1in R1out WIn WvO WvO WIn WvO WvO WIn WvO WvO TimeUp Timer DIO  Snd SchWV
   t1    0   t2    0    t3    0    0   0   0   0   0   0   0   0   0   10    9999   0    0   0;   % State 0 "Pre-State"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0   1;   % State 1 "initial delay"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0   6;   % State 2 "turn on output 1"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0   0;   % State 3 "refractory"

   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0   8;   % State 4 "initial delay"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0  48;   % State 5 "turn on output 2"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0   0;   % State 6 "refractory"

   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0  64;   % State 7 "initial delay"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0 384;   % State 8 "turn on output 2"
   t1   11   t2   12    t3   13    2   3   2   5   6   5   8   9   8   10    9999   0    0   0;   % State 9 "refractory"

   10   10   10   10    10   10   10  10  10  10  10  10  10  10  10  512   .001    0    0 -511;   % State 10 ""
   11   11   11   11    11   11   11  11  11  11  11  11  11  11  11   3    .001    0    0   -7;   % State 11 ""
   12   12   12   12    12   12   12  12  12  12  12  12  12  12  12   6    .001    0    0  -56;   % State 12 ""
   13   13   13   13    13   13   13  13  13  13  13  13  13  13  13   9    .001    0    0 -448;]; % State 13 ""
out=state_transition_matrix;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];
