function [out] = TTL_Stimulator_4port(varargin)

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
        InitParam(me,'Input_Channel4','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel4','label','','string','Channel 4','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Output4_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.66 n*vs hs*.46 vs]);
        SetParamUI(me,'Output4_Channel','label','','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output4_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.21 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output4_test','label','','string','Laser off','enable','off');
        InitParam(me,'Pulse4_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.76 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse4_test','label','','string','Off','enable','off');
        InitParam(me,'InitDelay4','ui','edit','value',20,'pos',[h+hs*2.11 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay4','label','','enable','off','labelpos',[-hs*.4 0 -hs*.29 0]);
        InitParam(me,'Sustain4','ui','edit','value',20,'pos',[h+hs*2.66 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain4','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Refraction4','ui','edit','value',20,'pos',[h+hs*3.21 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction4','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Frequency4','ui','disp','value',20,'pref',0,'pos',[h+hs*3.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency4','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger4','ui','edit','value',10,'user',[],'user1',10,'pos',[h+hs*4.25 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger4','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger4','ui','checkbox','pref',0,'value',1,'pos',[h+hs*4.65 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger4','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);

        n=n+1.3;
        InitParam(me,'Input_Channel3','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel3','label','','string','Channel 3','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Output3_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.66 n*vs hs*.46 vs]); 
        SetParamUI(me,'Output3_Channel','label','','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output3_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.21 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output3_test','label','','string','Laser off','enable','off');
        InitParam(me,'Pulse3_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.76 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse3_test','label','','string','Off','enable','off');
        InitParam(me,'InitDelay3','ui','edit','value',20,'pos',[h+hs*2.11 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay3','label','','enable','off','labelpos',[-hs*.4 0 -hs*.29 0]);
        InitParam(me,'Sustain3','ui','edit','value',20,'pos',[h+hs*2.66 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain3','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Refraction3','ui','edit','value',20,'pos',[h+hs*3.21 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction3','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Frequency3','ui','disp','value',20,'pref',0,'pos',[h+hs*3.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency3','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger3','ui','edit','value',10,'user',[],'user1',10,'pos',[h+hs*4.25 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger3','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger3','ui','checkbox','pref',0,'value',1,'pos',[h+hs*4.65 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger3','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);
       
        n=n+1.3;
        InitParam(me,'Input_Channel2','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel2','label','','string','Channel 2','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Output2_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.66 n*vs hs*.46 vs]); 
        SetParamUI(me,'Output2_Channel','label','','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output2_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.21 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output2_test','label','','string','Laser off','enable','off');
        InitParam(me,'Pulse2_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.76 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse2_test','label','','string','Off','enable','off');
        InitParam(me,'InitDelay2','ui','edit','value',20,'pos',[h+hs*2.11 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Sustain2','ui','edit','value',30,'pos',[h+hs*2.66 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Refraction2','ui','edit','value',20,'pos',[h+hs*3.21 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Frequency2','ui','disp','value',20,'pref',0,'pos',[h+hs*3.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency2','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger2','ui','edit','value',10,'user',[],'user1',10,'pos',[h+hs*4.25 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger2','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger2','ui','checkbox','pref',0,'value',1,'pos',[h+hs*4.65 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger2','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);

        n=n+1.3;
        InitParam(me,'Input_Channel1','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.6 vs]); 
        SetParamUI(me,'Input_Channel1','label','Input','string','Channel 1','labelpos',[-hs*.55 vs*1 -hs*.34 0]);
        InitParam(me,'Output1_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.66 n*vs hs*.46 vs]);
        SetParamUI(me,'Output1_Channel','label','Out_Ch','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output1_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.21 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output1_test','label','Out_Test','string','Laser off','enable','off','labelpos',[-hs*.61 vs*1 +hs*.34 -2]);
        InitParam(me,'Pulse1_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.76 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse1_test','label','Pulse','string','Off','enable','off','labelpos',[-hs*.41 vs*1 +hs*.34 -2]);
        InitParam(me,'InitDelay1','ui','edit','value',20,'pos',[h+hs*2.11 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay1','label','Init. Delay','enable','off','labelpos',[-hs*.43 vs*1 +hs*.18 0]);
        InitParam(me,'Sustain1','ui','edit','value',30,'pos',[h+hs*2.66 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain1','label','Sustain','enable','off','labelpos',[-hs*0.4 vs*1 +hs*.1 0]);
        InitParam(me,'Refraction1','ui','edit','value',20,'pos',[h+hs*3.21 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction1','label','Refraction','enable','off','labelpos',[-hs*0.48 vs*1 +hs*.2 0]);
        InitParam(me,'Frequency1','ui','disp','value',20,'pref',0,'pos',[h+hs*3.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency1','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger1','ui','edit','value',10,'user',[],'user1',10,'pos',[h+hs*4.25 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger1','label','n_pulse','enable','off','labelpos',[-hs*0.45 vs*1 +hs*.09 0]);
        InitParam(me,'inf_pulse_per_trigger1','ui','checkbox','pref',0,'value',1,'pos',[h+hs*4.65 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger1','label','Inf -ctrl by input','enable','off','labelpos',[-9 -vs*.4 hs*.26 vs*.5]);
        
        RP = rpbox('getstatemachine');
        RP = SetInputEvents(RP, [inputevents{GetParam('RPBox','port_number')}(1:8) zeros(1,12)], 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        RP = SetOutputRouting(RP, [output_routing(1:2);struct('type', 'sched_wave', 'data', '')]);
        output_routing=GetOutputRouting(RP);
        %SetScheduledWaves(machine, [trig_id(2^id for use) wave_in_col wave_out_col(-1:none) dioline(-1:none) sound_trig(0:none) pre on refrac])
        %         RP = SetScheduledWaves(RP,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        RP = SetStateMatrix(RP, [0 0  0 0  0 0  0 0 zeros(1,12) 0 180 0 0 0]);
        RP = rpbox('setstatemachine', RP);
        update_frequency;
        send_matrix;
        set(fig,'pos',[140 461-n*vs hs*5.4 (n+3)*vs],'visible','on');

    case {'input_channel1' 'input_channel2' 'input_channel3' 'input_channel4'}
        Ch=action(end);
        if GetParam(me,action)
            SetParamUI(me,['Output' Ch '_Channel'],'enable','on');
            SetParamUI(me,['Output' Ch '_test'],'enable','on');
            SetParamUI(me,['Pulse' Ch '_test'],'enable','on');
            SetParamUI(me,['InitDelay' Ch],'enable','on');
            SetParamUI(me,['Sustain' Ch],'enable','on');
            SetParamUI(me,['Refraction' Ch],'enable','on');
            SetParamUI(me,['inf_pulse_per_trigger' Ch],'enable','on');
            eval([me '(''inf_pulse_per_trigger' Ch ''');']);
        else
            SetParamUI(me,['Output' Ch '_Channel'],'enable','off');
            SetParamUI(me,['Output' Ch '_test'],'enable','off');
            SetParamUI(me,['Pulse' Ch '_test'],'enable','off');
            SetParamUI(me,['InitDelay' Ch],'enable','off');
            SetParamUI(me,['Sustain' Ch],'enable','off');
            SetParamUI(me,['Refraction' Ch],'enable','off');
            SetParamUI(me,['n_pulse_per_trigger' Ch],'enable','off');
            SetParamUI(me,['inf_pulse_per_trigger' Ch],'enable','off');
        end
        send_matrix;
        update_frequency;
        
    case {'output1_test' 'output2_test' 'output3_test' 'output4_test'}
        Ch=action(7);
        out_ch_list=[-1 0 1 2 3 4 5 6];
        out_ch=out_ch_list(GetParam(me,['Output' Ch '_Channel']));
        if GetParam(me,action) && out_ch>-1
            rpbox('bit',out_ch,1);
            SetParamUI(me,action,'backgroundcolor',[0 1 1],'string','Laser On');
        elseif out_ch>-1
            rpbox('bit',out_ch,0);
            SetParamUI(me,action,'string','Laser Off');
        else
            SetParam(me,action,0);
        end
        
    case {'pulse1_test' 'pulse2_test' 'pulse3_test' 'pulse4_test'}
        Ch=action(6);
        ch=str2num(Ch);
        out_ch_list=[-1 0 1 2 3 4 5 6];
        out_ch=out_ch_list(GetParam(me,['Output' Ch '_Channel']));
        InitDelayState=[1 4 7 10];
        StopState=[14 15 16 17];
        if GetParam(me,action) && out_ch>-1
            rpbox('ForceState',InitDelayState(ch));
            SetParamUI(me,action,'backgroundcolor',[0 1 1],'string','On');        
        elseif out_ch>-1
            rpbox('ForceState',StopState(ch));
            SetParamUI(me,action,'string','Off');
        else
            SetParam(me,action,0);
        end
        
        
    case {'inf_pulse_per_trigger1' 'inf_pulse_per_trigger2' 'inf_pulse_per_trigger3' 'inf_pulse_per_trigger4'}
        list_n_pls='n_pulse_per_trigger';
        list_n_pls=[list_n_pls action(end)];
        if GetParam(me,action) %pulse#=inf, triggered by input
            if GetParam(me,action,'user')==0
                SetParam(me,list_n_pls,'user1',GetParam(me,list_n_pls));
            end
            SetParam(me,list_n_pls,'value',0);
            SetParamUI(me,list_n_pls,'enable','inactive');
            SetParam(me,action,'user',1);
        else    %pulse#=n_pulse
            SetParam(me,list_n_pls,GetParam(me,list_n_pls,'user1'));
            SetParamUI(me,list_n_pls,'enable','on');
            SetParam(me,action,'user',0);
        end
        send_matrix;
        
    case {'output1_channel','output2_channel','output3_channel','output4_channel','initdelay1','initdelay2','initdelay3','initdelay4',...
            'sustain1','sustain2','sustain3','sustain4','refraction1','refraction2','refraction3','refraction4'}
        send_matrix;
        update_frequency;
        
    case 'trialready'

    case 'trialend'
        
    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        send_matrix;
        update_frequency;
        SetParam(me,'n_pulse_per_trigger1','value',0,'user',[]);
        SetParam(me,'n_pulse_per_trigger2','value',0,'user',[]);
        SetParam(me,'n_pulse_per_trigger3','value',0,'user',[]);
        SetParam(me,'n_pulse_per_trigger4','value',0,'user',[]);
        Message('control','');
        
    case 'update'
        Event=Getparam('rpbox','event','user'); % [state,chan,event time]
        for i=1:size(Event,1)
            if Event(i,2)==1        %input_ch #1 in
                SetParam(me,'n_pulse_per_trigger1',0);
            elseif Event(i,2)==2
                if GetParam(me,'n_pulse_per_trigger1')>0
                    user=GetParam(me,'n_pulse_per_trigger1','user');
                    SetParam(me,'n_pulse_per_trigger1','user',[user,GetParam(me,'n_pulse_per_trigger1')]);
                end
            elseif Event(i,2)==3        %input_ch #2 in
                SetParam(me,'n_pulse_per_trigger2',0);
            elseif Event(i,2)==4
                if GetParam(me,'n_pulse_per_trigger2')>0
                    user=GetParam(me,'n_pulse_per_trigger2','user');
                    SetParam(me,'n_pulse_per_trigger2','user',[user,GetParam(me,'n_pulse_per_trigger2')]);
                end
            elseif Event(i,2)==5        %input_ch #3 in
                SetParam(me,'n_pulse_per_trigger3',0);
            elseif Event(i,2)==6
                if GetParam(me,'n_pulse_per_trigger3')>0
                    user=GetParam(me,'n_pulse_per_trigger3','user');
                    SetParam(me,'n_pulse_per_trigger3','user',[user,GetParam(me,'n_pulse_per_trigger3')]);
                end
            elseif Event(i,2)==7        %input_ch #4 in
                SetParam(me,'n_pulse_per_trigger4',0);
            elseif Event(i,2)==8                
                if GetParam(me,'n_pulse_per_trigger4')>0
                    user=GetParam(me,'n_pulse_per_trigger4','user');
                    SetParam(me,'n_pulse_per_trigger4','user',[user,GetParam(me,'n_pulse_per_trigger4')]);
                end
            elseif Event(i,2)==10
                SetParam(me,'n_pulse_per_trigger1',GetParam(me,'n_pulse_per_trigger1')+1);
            elseif Event(i,2)==13
                SetParam(me,'n_pulse_per_trigger2',GetParam(me,'n_pulse_per_trigger2')+1);
            elseif Event(i,2)==16
                SetParam(me,'n_pulse_per_trigger3',GetParam(me,'n_pulse_per_trigger3')+1);
            elseif Event(i,2)==19
                SetParam(me,'n_pulse_per_trigger4',GetParam(me,'n_pulse_per_trigger4')+1);
            end
        end

    case 'state512'
        send_matrix;

    case 'close'
        RP = rpbox('getstatemachine');
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) pre on refrac])
        RP = SetInputEvents(RP, inputevents{GetParam('RPBox','port_number')}(1:(GetParam('RPBox','port_number')+2)*2), 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        output_routing=[output_routing(1:2)];
        RP = SetOutputRouting(RP, output_routing);
        if fake_rp_box~=3
            RP = ClearScheduledWaves(RP);
        end
        RP = SetStateMatrix(RP, [zeros(1,(GetParam('RPBox','port_number')+2)*2) 0 180 0 0 ]);
        rpbox('setstatemachine', RP);
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_frequency
on1=GetParam(me,'Sustain1');
on2=GetParam(me,'Sustain2');
on3=GetParam(me,'Sustain3');
on4=GetParam(me,'Sustain4');
rfr1=(GetParam(me,'Refraction1'));
rfr2=(GetParam(me,'Refraction2'));
rfr3=(GetParam(me,'Refraction3'));
rfr4=(GetParam(me,'Refraction4'));
Setparam(me,'Frequency1',(1000/(on1+rfr1)) );
Setparam(me,'Frequency2',(1000/(on2+rfr2)) );
Setparam(me,'Frequency3',(1000/(on3+rfr3)) );
Setparam(me,'Frequency4',(1000/(on4+rfr4)) );

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=send_matrix(varargin)
global output_routing
out=0;
RP=GetParam('rpbox', 'RP');
out_ch_list=[-1 [0 1 2 3 4 5 6]+str2double(output_routing{1}.data(1:strfind(output_routing{1}.data,'-')-1))];
out1=out_ch_list(GetParam(me,'Output1_Channel'));
out2=out_ch_list(GetParam(me,'Output2_Channel'));
out3=out_ch_list(GetParam(me,'Output3_Channel'));
out4=out_ch_list(GetParam(me,'Output4_Channel'));
dly1=GetParam(me,'InitDelay1')/1000;
dly2=GetParam(me,'InitDelay2')/1000;
dly3=GetParam(me,'InitDelay3')/1000;
dly4=GetParam(me,'InitDelay4')/1000;
on1=GetParam(me,'Sustain1')/1000;
on2=GetParam(me,'Sustain2')/1000;
on3=GetParam(me,'Sustain3')/1000;
on4=GetParam(me,'Sustain4')/1000;
rfr1=(GetParam(me,'Refraction1')-1)/1000;
rfr2=(GetParam(me,'Refraction2')-1)/1000;
rfr3=(GetParam(me,'Refraction3')-1)/1000;
rfr4=(GetParam(me,'Refraction4')-1)/1000;
RP = rpbox('getstatemachine');
RP = SetScheduledWaves(RP,[0  8 -1  -1  0 dly1 .001     0;...
                           1 -1  9 out1 0   0  on1      0;...
                           2 -1 10  -1  0   0  on1+rfr1 0;...
                           3 11 -1  -1  0 dly2 .001     0;...
                           4 -1 12 out2 0   0  on2      0;...
                           5 -1 13  -1  0   0  on2+rfr2 0;...
                           6 14 -1  -1  0 dly3 .001     0;...
                           7 -1 15 out3 0   0  on3      0;...
                           8 -1 16  -1  0   0  on3+rfr3 0;...
                           9 17 -1  -1  0 dly4 .001     0;...
                          10 -1 18 out4 0   0  on4      0;...
                          11 -1 19  -1  0   0  on4+rfr4 0;]);  %sched_wave for fixed stimulus duration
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
out_ch_list=[-1 0 1 2 3 4 5 6 7];

for i=1:4
    Ch=num2str(i);
    o_ch(i)=out_ch_list(GetParam(me,['Output' Ch '_Channel']));
    dly(i)=(GetParam(me,['InitDelay' Ch]))/1000;
    on(i) =(GetParam(me,['Sustain' Ch])+200)/1000;
    rfr(i)=(GetParam(me,['Refraction' Ch])+200)/1000;
    nPz(i)=GetParam(me,['n_pulse_per_trigger' Ch]);
    iPz(i)=GetParam(me,['inf_pulse_per_trigger' Ch]);
end
onr=on+rfr;
n1=GetParam(me,'input_channel1')*1;
n2=GetParam(me,'input_channel2')*4;
n3=(0:12)*(GetParam('ttl_Stimulator_4port','input_channel3')==0)+GetParam(me,'input_channel3')*7;
n4=(0:12)*(GetParam('ttl_Stimulator_4port','input_channel4')==0)+GetParam(me,'input_channel4')*10;
ss1=14;
ss2=15;
ss3=16;
ss4=17;
s1=(0:12)*(GetParam('ttl_Stimulator_4port','input_channel1')==0)+GetParam(me,'input_channel1')*ss1;
s2=(0:12)*(GetParam('ttl_Stimulator_4port','input_channel2')==0)+GetParam(me,'input_channel2')*ss2;
s3=(0:12)*(GetParam('ttl_Stimulator_4port','input_channel3')==0)+GetParam(me,'input_channel3')*ss3;
s4=(0:12)*(GetParam('ttl_Stimulator_4port','input_channel4')==0)+GetParam(me,'input_channel4')*ss4;
o1=2;o2=5;o3=8;o4=11;
r1=3;r2=6;r3=9;r4=12;

state_transition_matrix =[ ...
% Cin Cout   L1in L1out    R1in  R1out   L2in  L2out  WIn WvO WvO WIn WvO WvO WIn WvO WvO WIn WvO WvO TimeUp Timer DIO Snd SchWV
   n1    0     n2    0     n3(1)    0    n4(1)   0      0   0   0   0   0   0   0   0   0   0   0   0   13   999999  0   0    0;   % State 0 "Pre-State"

   n1   s1(2)  n2   s2(2)  n3(2)  s3(2)  n4(2)  s4(2)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    1;   % State 1 "initial delay (n1)"
   n1   s1(3)  n2   s2(3)  n3(3)  s3(3)  n4(3)  s4(3)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    6;   % State 2 "turn on output 1 (o1)"
   n1   s1(4)  n2   s2(4)  n3(4)  s3(4)  n4(4)  s4(4)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    0;   % State 3 "refractory 1 (r1)"

   n1   s1(5)  n2   s2(5)  n3(5)  s3(5)  n4(5)  s4(5)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    8;   % State 4 "initial delay (n2)"
   n1   s1(6)  n2   s2(6)  n3(6)  s3(6)  n4(6)  s4(6)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0   48;   % State 5 "turn on output 2 (o2)"
   n1   s1(7)  n2   s2(7)  n3(7)  s3(7)  n4(7)  s4(7)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    0;   % State 6 "refractory 2 (r2)"

   n1   s1(8)  n2   s2(8)  n3(8)  s3(8)  n4(8)  s4(8)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0   64;   % State 7 "initial delay (n3)"
   n1   s1(9)  n2   s2(9)  n3(9)  s3(9)  n4(9)  s4(9)  o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0  384;   % State 8 "turn on output 3 (o3)"
   n1   s1(10) n2   s2(10) n3(10) s3(10) n4(10) s4(10) o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    0;   % State 9 "refractory 3 (r3)"

   n1   s1(11) n2   s2(11) n3(11) s3(11) n4(11) s4(11) o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0  512;   % State 10 "initial delay (n4)"
   n1   s1(12) n2   s2(12) n3(12) s3(12) n4(12) s4(12) o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0 3072;   % State 11 "turn on output 4 (o4)"
   n1   s1(13) n2   s2(13) n3(13) s3(13) n4(13) s4(13) o1  r1  o1  o2  r2  o2  o3  r3  o3  o4  r4  o4   13   999999  0   0    0;   % State 12 "refractory 4 (r4)"

   13    13    13    13      13     13     13    13     13  13  13  13  13  13  13  13  13  13  13  13  512   .001    0   0 -4095;   % State 13 ""
  ss1   ss1   ss1   ss2     ss1    ss3    ss1   ss4    ss1 ss1 ss1 ss1 ss1 ss1 ss1 ss1 ss1 ss1 ss1 ss1  r1    .001    0   0    -7;   % State 14 "stop output 1(ss1)"
  ss2   ss1   ss2   ss2     ss2    ss3    ss2   ss4    ss2 ss2 ss2 ss2 ss2 ss2 ss2 ss2 ss2 ss2 ss2 ss2  r2    .001    0   0   -56;   % State 15 "stop output 2(ss2)"
  ss3   ss1   ss3   ss2     ss3    ss3    ss3   ss4    ss3 ss3 ss3 ss3 ss3 ss3 ss3 ss3 ss3 ss3 ss3 ss3  r3    .001    0   0  -448;   % State 16 "stop output 3(ss3)"
  ss4   ss1   ss4   ss2     ss4    ss3    ss4   ss4    ss4 ss4 ss4 ss4 ss4 ss4 ss4 ss4 ss4 ss4 ss4 ss4  r4    .001    0   0 -3584;]; % State 17 "stop output 4(ss4)"
out=state_transition_matrix;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];
