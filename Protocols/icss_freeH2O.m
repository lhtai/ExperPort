function out = icss_freeH2O(varargin)
% self stimulation
global exper fake_rp_box inputevents output_routing

if nargin > 0 
    action = lower(varargin{1});
else
    action = lower(get(gcbo,'tag'));
end

out=1;  
switch action
    case 'restore_event'
        if nargin >1
            restore_event(varargin{2});
        else
            restore_event;
        end

    case 'init',
        ModuleNeeds(me, {'rpbox'});
        SetParam(me,'priority','value',GetParam('rpbox','priority')+1);       
        fig = ModuleFigure(me,'visible','off');	
        
        hs = 100;
        h = 5;
        vs = 20;
        n = 0;

        n=n+.2;
        InitParam(me,'Train_Refraction','ui','edit','value',1,'pos',[h+hs*3.31 n*vs hs*.3 vs]);
        SetParamUI(me,'Train_Refraction','label','','enable','on','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'self_set_stimport','ui','checkbox','pref',0,'value',0,'pos',[h+hs*4.75 n*vs hs*.15 vs]);
        SetParamUI(me,'self_set_stimport','label','self ctrl StimPort','enable','on','labelpos',[-9 -vs*.4 hs*.26 vs*.5]);
        
        n=n+1.3;
        InitParam(me,'Input_Channel3','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.58 vs]); 
        SetParamUI(me,'Input_Channel3','label','','string','Right','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Port3_LED','ui','checkbox','pref',0,'value',1,'pos',[h+hs*.59 n*vs hs*.15 vs]);
        InitParam(me,'Output3_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.76 n*vs hs*.46 vs]); 
        SetParamUI(me,'Output3_Channel','label','','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output3_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.31 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output3_test','label','','string','Laser off','enable','off');
        InitParam(me,'Pulse3_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.86 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse3_test','label','','string','Off','enable','off');
        InitParam(me,'InitDelay3','ui','edit','value',0,'pos',[h+hs*2.21 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay3','label','','enable','off','labelpos',[-hs*.4 0 -hs*.29 0]);
        InitParam(me,'Sustain3','ui','edit','value',5,'pos',[h+hs*2.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain3','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Refraction3','ui','edit','value',45,'pos',[h+hs*3.31 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction3','label','','enable','off','labelpos',[-hs*0.4 0 -hs*.29 0]);
        InitParam(me,'Frequency3','ui','disp','value',20,'pref',0,'pos',[h+hs*3.86 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency3','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger3','ui','edit','value',20,'user',20,'pos',[h+hs*4.35 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger3','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger3','ui','checkbox','pref',0,'value',0,'pos',[h+hs*4.75 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger3','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);
        InitParam(me,'right_H2O_valveDur','ui','edit','value',30,'pos',[h+hs*5.3 n*vs hs*.3 vs]);
        SetParamUI(me,'right_H2O_valveDur','label','ms','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'n_right_H2O','ui','edit','value',0,'pref',0,'pos',[h+hs*5.85 n*vs hs*.3 vs]);
        SetParamUI(me,'n_right_H2O','label','','enable','off','labelpos',[-3 0 -hs*.25 -vs*.2]);
        
        n=n+1.3;
        InitParam(me,'Input_Channel2','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.58 vs]); 
        SetParamUI(me,'Input_Channel2','label','','string','Left','labelpos',[-hs*.55 vs*1 -hs*.34 -vs*.2]);
        InitParam(me,'Port2_LED','ui','checkbox','pref',0,'value',1,'pos',[h+hs*.59 n*vs hs*.15 vs]);
        InitParam(me,'Output2_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.76 n*vs hs*.46 vs]); 
        SetParamUI(me,'Output2_Channel','label','','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output2_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.31 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output2_test','label','','string','Laser off','enable','off');
        InitParam(me,'Pulse2_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.86 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse2_test','label','','string','Off','enable','off');
        InitParam(me,'InitDelay2','ui','edit','value',0,'pos',[h+hs*2.21 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Sustain2','ui','edit','value',5,'pos',[h+hs*2.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Refraction2','ui','edit','value',45,'pos',[h+hs*3.31 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction2','label','ms','enable','off','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'Frequency2','ui','disp','value',20,'pref',0,'pos',[h+hs*3.86 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency2','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger2','ui','edit','value',20,'user',20,'pos',[h+hs*4.35 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger2','label','','enable','off','labelpos',[-3 -vs*.2 -hs*.29 0]);
        InitParam(me,'inf_pulse_per_trigger2','ui','checkbox','pref',0,'value',0,'pos',[h+hs*4.75 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger2','label','Inf','enable','off','labelpos',[-9 -vs*.2 0 0]);
        InitParam(me,'left_H2O_valveDur','ui','edit','value',30,'pos',[h+hs*5.3 n*vs hs*.3 vs]);
        SetParamUI(me,'left_H2O_valveDur','label','ms','labelpos',[-3 0 -hs*.15 -vs*.2]);
        InitParam(me,'n_left_H2O','ui','edit','value',0,'pref',0,'pos',[h+hs*5.85 n*vs hs*.3 vs]);
        SetParamUI(me,'n_left_H2O','label','n_H2O','enable','off','labelpos',[-hs*0.4 vs*1 +hs*.09 0]);
        
        n=n+1.3;
        InitParam(me,'Input_Channel1','ui','togglebutton','pref',0,'value',0,'pos',[h n*vs hs*.58 vs]); 
        SetParamUI(me,'Input_Channel1','label','NosePoke','string','Center','labelpos',[-hs*.66 vs*1 -hs*.1 0]);
        InitParam(me,'Port1_LED','ui','checkbox','pref',0,'value',1,'pos',[h+hs*.59 n*vs hs*.15 vs]);
        SetParamUI(me,'Port1_LED','label','LED','enable','on','labelpos',[-hs*.27 vs*1 +hs*.05 0]);
        InitParam(me,'Output1_Channel','ui','popupmenu','list',{'none','0','1','2','3','4','5','6','7'},'value',1,'user',1,'pos',[h+hs*.76 n*vs hs*.46 vs]);
        SetParamUI(me,'Output1_Channel','label','Out_Ch','enable','off','labelpos',[-hs*.5 vs*1 +hs*.05 0]);
        InitParam(me,'Output1_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.31 n*vs-1 hs*.52 vs+2]); 
        SetParamUI(me,'Output1_test','label','Out_Test','string','Laser off','enable','off','labelpos',[-hs*.61 vs*1 +hs*.34 -2]);
        InitParam(me,'Pulse1_test','ui','togglebutton','pref',0,'value',0,'pos',[h+hs*1.86 n*vs-1 hs*.3 vs+2]); 
        SetParamUI(me,'Pulse1_test','label','Pulse','string','Off','enable','off','labelpos',[-hs*.41 vs*1 +hs*.34 -2]);
        InitParam(me,'InitDelay1','ui','edit','value',0,'pos',[h+hs*2.21 n*vs hs*.3 vs]);
        SetParamUI(me,'InitDelay1','label','Init. Delay','enable','off','labelpos',[-hs*.43 vs*1 +hs*.18 0]);
        InitParam(me,'Sustain1','ui','edit','value',5,'pos',[h+hs*2.76 n*vs hs*.3 vs]);
        SetParamUI(me,'Sustain1','label','Sustain','enable','off','labelpos',[-hs*0.4 vs*1 +hs*.1 0]);
        InitParam(me,'Refraction1','ui','edit','value',45,'pos',[h+hs*3.31 n*vs hs*.3 vs]);
        SetParamUI(me,'Refraction1','label','Refraction','enable','off','labelpos',[-hs*0.48 vs*1 +hs*.2 0]);
        InitParam(me,'Frequency1','ui','disp','value',20,'pref',0,'pos',[h+hs*3.86 n*vs hs*.3 vs]);
        SetParamUI(me,'Frequency1','label','Hz','labelpos',[-9 -vs*.2 -hs*.15 0]);
        InitParam(me,'n_pulse_per_trigger1','ui','edit','value',20,'user',20,'pos',[h+hs*4.35 n*vs hs*.3 vs]);
        SetParamUI(me,'n_pulse_per_trigger1','label','n_pulse','enable','off','labelpos',[-hs*0.45 vs*1 +hs*.09 0]);
        InitParam(me,'inf_pulse_per_trigger1','ui','checkbox','pref',0,'value',0,'pos',[h+hs*4.75 n*vs hs*.15 vs]);
        SetParamUI(me,'inf_pulse_per_trigger1','label','Inf -ctrl by input','enable','off','labelpos',[-9 -vs*.4 hs*.26 vs*.5]);
        InitParam(me,'H2O_ITI','ui','edit','value',5,'pos',[h+hs*5.3 n*vs hs*.3 vs]);
        SetParamUI(me,'H2O_ITI','label','H2O ITI (sec) / valve dur','labelpos',[-hs*0.45 vs*1 +hs*.33 vs*.5]);
        
        InitParam(me,'timestamp_in1','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_in2','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_in3','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_stim1','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_stim2','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_stim3','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_left_H2O','value',zeros(1,100)*NaN);
        InitParam(me,'timestamp_right_H2O','value',zeros(1,100)*NaN);
        InitParam(me,'first_pokein_time','value',0);
        
        
        RP = rpbox('getstatemachine');
        RP = SetInputEvents(RP, [inputevents{GetParam('RPBox','port_number')}(1:6) zeros(1,12)], 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        RP = SetOutputRouting(RP, [output_routing(1:2);struct('type', 'sched_wave', 'data', '')]);
        output_routing=GetOutputRouting(RP);
        %SetScheduledWaves(machine, [trig_id(2^id for use) wave_in_col wave_out_col(-1:none) dioline(-1:none) sound_trig(0:none) pre on refrac])
        %         RP = SetScheduledWaves(RP,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        RP = SetStateMatrix(RP, [0 0  0 0  0 0 zeros(1,12) 0 180 0 0 0]);
        RP = rpbox('setstatemachine', RP);
        update_frequency;
        send_matrix;
        plot_cum_pokes;
        set(fig,'pos',[140 461-n*vs hs*6.4 (n+15)*vs],'visible','on');

    case {'input_channel1' 'input_channel2' 'input_channel3'}
        Ch=action(end);
        bgcolor={[0 0 1],[0 1 0],[1 0 1]};
        enable_color=bgcolor{str2double(Ch)};
        if GetParam(me,action)
            setParamUI(me,action,'backgroundcolor',enable_color);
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
        
    case {'output1_test' 'output2_test' 'output3_test'}
        Ch=action(7);
        out_ch_list=[-1 0 1 2 3 4 5 6 7];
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
        
    case {'pulse1_test' 'pulse2_test' 'pulse3_test'}
        Ch=action(6);
        ch=str2num(Ch);
        out_ch_list=[-1 0 1 2 3 4 5 6 7];
        out_ch=out_ch_list(GetParam(me,['Output' Ch '_Channel']));
        InitDelayState=[1 4 7];
        StopState=[14 15 16];
        if GetParam(me,action) && out_ch>-1
            rpbox('ForceState',InitDelayState(ch));
            SetParamUI(me,action,'backgroundcolor',[0 1 1],'string','On');        
        elseif out_ch>-1
            rpbox('ForceState',StopState(ch));
            SetParamUI(me,action,'string','Off');
        else
            SetParam(me,action,0);
        end
        
        
    case {'inf_pulse_per_trigger1' 'inf_pulse_per_trigger2' 'inf_pulse_per_trigger3' }
        list_n_pls='n_pulse_per_trigger';
        list_n_pls=[list_n_pls action(end)];
        if GetParam(me,action) %pulse#=inf, triggered by input
            if GetParam(me,action,'user')==0
                SetParam(me,list_n_pls,'user',GetParam(me,list_n_pls));
            end
            SetParam(me,list_n_pls,'value',0);
            SetParamUI(me,list_n_pls,'enable','inactive');
            SetParam(me,action,'user',1);
        else    %pulse#=n_pulse
            SetParam(me,list_n_pls,GetParam(me,list_n_pls,'user'));
            SetParamUI(me,list_n_pls,'enable','on');
            SetParam(me,action,'user',0);
        end
        send_matrix;
        
    case {'output1_channel','output2_channel','output3_channel','initdelay1','initdelay2','initdelay3',...
            'sustain1','sustain2','sustain3','refraction1','refraction2','refraction3','train_refraction',...
            'n_pulse_per_trigger1','n_pulse_per_trigger2','n_pulse_per_trigger3','port1_led','port2_led','port3_led'}
        send_matrix;
        update_frequency;
        
    case 'trialready'

    case 'trialend'
        
    case 'load'
        ButtonName = questdlg('re-analyze trial_events data','data file loaded','Yes','No','No');
        if strcmp(ButtonName,'Yes')
            eval([me '(''restore_event'');']);
        else
            plot_cum_pokes;
        end
        
        
    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        send_matrix;
        update_frequency;
        SetParam(me,'n_left_H2O',0);
        SetParam(me,'n_right_H2O',0);
        SetParam(me,'n_pulse_per_trigger1',0);
        SetParam(me,'n_pulse_per_trigger2',0);
        SetParam(me,'n_pulse_per_trigger3',0);
        SetParam(me,'timestamp_in1','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_in2','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_in3','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_stim1','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_stim2','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_stim3','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_left_H2O','value',zeros(1,100)*NaN);
        SetParam(me,'timestamp_right_H2O','value',zeros(1,100)*NaN);
        SetParam(me,'first_pokein_time',0);
        SetParam(me,'input_channel1',0);
        SetParam(me,'input_channel2',0);
        SetParam(me,'input_channel3',0);
        eval([me '(''input_channel1'');']);
        eval([me '(''input_channel2'');']);
        eval([me '(''input_channel3'');']);
        clear_cum_pokes;
        Message('control','');
        
    case 'update'
        update_event;

    case 'state512'
        send_matrix;
        plot_cum_pokes;
        
    case 'plot_cum_pokes'
        plot_cum_pokes;
        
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
rfr1=(GetParam(me,'Refraction1'));
rfr2=(GetParam(me,'Refraction2'));
rfr3=(GetParam(me,'Refraction3'));
Setparam(me,'Frequency1',(1000/(on1+rfr1)) );
Setparam(me,'Frequency2',(1000/(on2+rfr2)) );
Setparam(me,'Frequency3',(1000/(on3+rfr3)) );

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_event
Clock=GetParam('rpbox','Clock');
timestamp_left_H2O=GetParam(me,'timestamp_left_H2O');
n_timestamp_left_H2O=sum(~isnan(timestamp_left_H2O));
timestamp_right_H2O=GetParam(me,'timestamp_right_H2O');
n_timestamp_right_H2O=sum(~isnan(timestamp_right_H2O));
if n_timestamp_right_H2O==0
    if n_timestamp_right_H2O==length(n_timestamp_right_H2O)
        timestamp_right_H2O=[timestamp_right_H2O zeros(1,100)*NaN];
    end
    timestamp_right_H2O(n_timestamp_right_H2O+1)=Clock;
    SetParam(me,'timestamp_right_H2O',timestamp_right_H2O);
    rpbox('ForceState',14);
    SetParam(me,'n_right_H2O',n_timestamp_right_H2O+1);
elseif n_timestamp_left_H2O==0
    if (Clock-timestamp_right_H2O(n_timestamp_right_H2O) )> GetParam(me,'H2O_ITI') 
        if n_timestamp_left_H2O==length(n_timestamp_left_H2O)
            timestamp_left_H2O=[timestamp_left_H2O zeros(1,100)*NaN];
        end
        timestamp_left_H2O(n_timestamp_left_H2O+1)=Clock;
        SetParam(me,'timestamp_left_H2O',timestamp_left_H2O);
        rpbox('ForceState',13);
        SetParam(me,'n_left_H2O',n_timestamp_left_H2O+1);
    end
elseif (Clock-timestamp_left_H2O(n_timestamp_left_H2O) )> GetParam(me,'H2O_ITI')&& timestamp_right_H2O(n_timestamp_right_H2O)<timestamp_left_H2O(n_timestamp_left_H2O)
    if n_timestamp_right_H2O==length(n_timestamp_right_H2O)
        timestamp_right_H2O=[timestamp_right_H2O zeros(1,100)*NaN];
    end
    timestamp_right_H2O(n_timestamp_right_H2O+1)=Clock;
    SetParam(me,'timestamp_right_H2O',timestamp_right_H2O);
    rpbox('ForceState',14);
    SetParam(me,'n_right_H2O',n_timestamp_right_H2O+1);
elseif (Clock-timestamp_right_H2O(n_timestamp_right_H2O) )> GetParam(me,'H2O_ITI') && timestamp_right_H2O(n_timestamp_right_H2O)>timestamp_left_H2O(n_timestamp_left_H2O)
    if n_timestamp_left_H2O==length(n_timestamp_left_H2O)
        timestamp_left_H2O=[timestamp_left_H2O zeros(1,100)*NaN];
    end
    timestamp_left_H2O(n_timestamp_left_H2O+1)=Clock;
    SetParam(me,'timestamp_left_H2O',timestamp_left_H2O);
    rpbox('ForceState',13);
    SetParam(me,'n_left_H2O',n_timestamp_left_H2O+1);
end

Event=Getparam('rpbox','event','user'); % [state,chan,event time, next state]
plot_cum_pokes_flag=0;
for i=1:size(Event,1)
    if GetParam(me,'first_pokein_time')==0
        if Event(i,2)==3
            SetParam(me,'first_pokein_time',Event(i,3));
            if GetParam(me,'self_set_stimport')
                SetParam(me,'input_channel2',0);
                SetParam(me,'input_channel3',1);
                eval([me '(''input_channel2'');']);
                eval([me '(''input_channel3'');']);
            end
        elseif Event(i,2)==5
            SetParam(me,'first_pokein_time',Event(i,3));
            if GetParam(me,'self_set_stimport')
                SetParam(me,'input_channel2',1);
                SetParam(me,'input_channel3',0);
                eval([me '(''input_channel2'');']);
                eval([me '(''input_channel3'');']);
            end
        end
    elseif (Event(i,3)-GetParam(me,'first_pokein_time'))> 7260 % 91 minute
        rpbox('ForceState',15);
        SetParam('rpbox','Run',0);
        for bit_i=0:7
            rpbox('bit',bit_i,0);
        end
    end
    if Event(i,2)==1 %input_ch #1 in
        if GetParam(me,'inf_pulse_per_trigger1')
            SetParam(me,'n_pulse_per_trigger1',0);
        end
        timestamp_in1=GetParam(me,'timestamp_in1');
        n_timestamp_in1=sum(~isnan(timestamp_in1));
        if n_timestamp_in1==length(timestamp_in1)
            timestamp_in1=[timestamp_in1 zeros(1,100)*NaN];
        end
        timestamp_in1(n_timestamp_in1+1)=Event(i,3);
        SetParam(me,'timestamp_in1',timestamp_in1);
        plot_cum_pokes_flag=1;
    elseif Event(i,2)==3 %input_ch #2 in
        if GetParam(me,'inf_pulse_per_trigger2')
            SetParam(me,'n_pulse_per_trigger2',0);
        end
        timestamp_in2=GetParam(me,'timestamp_in2');
        n_timestamp_in2=sum(~isnan(timestamp_in2));
        if n_timestamp_in2==length(timestamp_in2)
            timestamp_in2=[timestamp_in2 zeros(1,100)*NaN];
        end
        timestamp_in2(n_timestamp_in2+1)=Event(i,3);
        SetParam(me,'timestamp_in2',timestamp_in2);
        plot_cum_pokes_flag=1;
    elseif Event(i,2)==5 %input_ch #3 in
        if GetParam(me,'inf_pulse_per_trigger3')
            SetParam(me,'n_pulse_per_trigger3',0);
        end
        timestamp_in3=GetParam(me,'timestamp_in3');
        n_timestamp_in3=sum(~isnan(timestamp_in3));
        if n_timestamp_in3==length(timestamp_in3)
            timestamp_in3=[timestamp_in3 zeros(1,100)*NaN];
        end
        timestamp_in3(n_timestamp_in3+1)=Event(i,3);
        SetParam(me,'timestamp_in3',timestamp_in3);
        plot_cum_pokes_flag=1;
    elseif Event(i,2)==7 %stim_ch #1 on
        timestamp_stim1=GetParam(me,'timestamp_stim1');
        n_timestamp_stim1=sum(~isnan(timestamp_stim1));
        if n_timestamp_stim1==length(timestamp_stim1)
            timestamp_stim1=[timestamp_stim1 zeros(1,100)*NaN];
        end
        timestamp_stim1(n_timestamp_stim1+1)=Event(i,3);
        SetParam(me,'timestamp_stim1',timestamp_stim1);
        plot_cum_pokes_flag=1;
    elseif Event(i,2)==11 %stim_ch #2 on
        timestamp_stim2=GetParam(me,'timestamp_stim2');
        n_timestamp_stim2=sum(~isnan(timestamp_stim2));
        if n_timestamp_stim2==length(timestamp_stim2)
            timestamp_stim2=[timestamp_stim2 zeros(1,100)*NaN];
        end
        timestamp_stim2(n_timestamp_stim2+1)=Event(i,3);
        SetParam(me,'timestamp_stim2',timestamp_stim2);
        plot_cum_pokes_flag=1;
    elseif Event(i,2)==15 %stim_ch #3 on
        timestamp_stim3=GetParam(me,'timestamp_stim3');
        n_timestamp_stim3=sum(~isnan(timestamp_stim3));
        if n_timestamp_stim3==length(timestamp_stim3)
            timestamp_stim3=[timestamp_stim3 zeros(1,100)*NaN];
        end
        timestamp_stim3(n_timestamp_stim3+1)=Event(i,3);
        SetParam(me,'timestamp_stim3',timestamp_stim3);
        plot_cum_pokes_flag=1;
    elseif Event(i,2)==9 && GetParam(me,'inf_pulse_per_trigger1')
        SetParam(me,'n_pulse_per_trigger1',GetParam(me,'n_pulse_per_trigger1')+1);
    elseif Event(i,2)==13 && GetParam(me,'inf_pulse_per_trigger2')
        SetParam(me,'n_pulse_per_trigger2',GetParam(me,'n_pulse_per_trigger2')+1);
    elseif Event(i,2)==17 && GetParam(me,'inf_pulse_per_trigger3')
        SetParam(me,'n_pulse_per_trigger3',GetParam(me,'n_pulse_per_trigger3')+1);
    end
end
if plot_cum_pokes_flag
    plot_cum_pokes;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=send_matrix(varargin)
global output_routing
out=0;
% RP=GetParam('rpbox', 'RP');
first_DIOch=str2double(output_routing{1}.data(1:strfind(output_routing{1}.data,'-')-1));
out_ch_list=[-1 [0 1 2 3 4 5 6 7]+first_DIOch];
out1=out_ch_list(GetParam(me,'Output1_Channel'));
out2=out_ch_list(GetParam(me,'Output2_Channel'));
out3=out_ch_list(GetParam(me,'Output3_Channel'));
dly1=GetParam(me,'InitDelay1')/1000;
dly2=GetParam(me,'InitDelay2')/1000;
dly3=GetParam(me,'InitDelay3')/1000;
on1=GetParam(me,'Sustain1')/1000;
on2=GetParam(me,'Sustain2')/1000;
on3=GetParam(me,'Sustain3')/1000;
rfr0=GetParam(me,'Train_Refraction')/1000;
rfr1=(GetParam(me,'Refraction1')-1)/1000;
rfr2=(GetParam(me,'Refraction2')-1)/1000;
rfr3=(GetParam(me,'Refraction3')-1)/1000;
trn1=0.01*GetParam(me,'inf_pulse_per_trigger1')+(on1+rfr1)*GetParam(me,'n_pulse_per_trigger1')*(GetParam(me,'inf_pulse_per_trigger1')==0);
trn2=0.01*GetParam(me,'inf_pulse_per_trigger2')+(on2+rfr2)*GetParam(me,'n_pulse_per_trigger2')*(GetParam(me,'inf_pulse_per_trigger2')==0);
trn3=0.01*GetParam(me,'inf_pulse_per_trigger3')+(on3+rfr3)*GetParam(me,'n_pulse_per_trigger3')*(GetParam(me,'inf_pulse_per_trigger3')==0);
cled=(first_DIOch+1)*GetParam(me,'Port1_LED');
lled=(first_DIOch+3)*GetParam(me,'Port2_LED');
rled=(first_DIOch+5)*GetParam(me,'Port3_LED');
lH2O=(first_DIOch+2);
rH2O=(first_DIOch+4);
rDur=GetParam(me,'right_H2O_valveDur')/1000;
lDur=GetParam(me,'left_H2O_valveDur')/1000;
RP = rpbox('getstatemachine');

%SetScheduledWaves(machine,...
% [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) SND_TRIG pre on refrac])
RP = SetScheduledWaves(RP,[0  6  7 cled 0 dly1 trn1     rfr0;...
                           1 -1  8 out1 0   0  on1      0;...
                           2 -1  9  -1  0   0  on1+rfr1 0;...
                           3 10 11 lled 0 dly2 trn2     rfr0;...
                           4 -1 12 out2 0   0  on2      0;...
                           5 -1 13  -1  0   0  on2+rfr2 0;...
                           6 14 15 rled 0 dly3 trn3     rfr0;...
                           7 -1 16 out3 0   0  on3      0;...
                           8 -1 17  -1  0   0  on3+rfr3 0;

                           9 -1 -1 lH2O 0   0  lDur     .01;...
                          10 -1 -1 rH2O 0   0  rDur     .01;]);  %sched_wave for fixed stimulus duration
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
% c1l=center1led;
% out_ch_list=[-1 0 1 2 3 4 5 6 7];

n1=GetParam(me,'input_channel1')*1;
n2=GetParam(me,'input_channel2')*4;
n3=GetParam(me,'input_channel3')*7;

ss1=16;
ss2=17;
ss3=18;
inf1=GetParam(me,'inf_pulse_per_trigger1');
inf2=GetParam(me,'inf_pulse_per_trigger2');
inf3=GetParam(me,'inf_pulse_per_trigger3');

s1=(0:14)*(GetParam(me,'input_channel1')==0|inf1==0)+...
    (GetParam(me,'input_channel1')&inf1)*ss1;
s2=(0:14)*(GetParam(me,'input_channel2')==0|inf2==0)+...
    (GetParam(me,'input_channel2')&inf2)*ss2;
s3=(0:14)*(GetParam(me,'input_channel3')==0|inf3==0)+...
    (GetParam(me,'input_channel3')&inf3)*ss3;
o1=2;o2=5;o3=8;
r1=3;r2=6;r3=9;
f1=(0:14)*(GetParam(me,'input_channel1')==0|inf1)+(GetParam(me,'input_channel1')&inf1==0)*ss1;
f2=(0:14)*(GetParam(me,'input_channel2')==0|inf2)+(GetParam(me,'input_channel2')&inf2==0)*ss2;
f3=(0:14)*(GetParam(me,'input_channel3')==0|inf3)+(GetParam(me,'input_channel3')&inf3==0)*ss3;


state_transition_matrix =[ ...
% Cin Cout   L1in L1out  R1in  R1out  WIn Wf1   Wo1 Wr1 WIn Wf2   Wo2 Wr2 WIn Wf3   Wo3 Wr3 TimeUp Timer DIO Snd SchWV
   n1  s1(1)  n2  s2(1)   n3   s3(1)  o1 f1(1)  r1  o1  o2 f2(1)  r2  o2  o3 f3(1)  r3  o3   15  999999  0   0    0;   % State 0 "Pre-State"

   10  s1(2)  n2  s2(2)   n3   s3(2)  o1 f1(2)  r1  o1  o2 f2(2)  r2  o2  o3 f3(2)  r3  o3   15   999999  0   0    1;   % State 1 "initial delay (n1)"
   n1  s1(3)  n2  s2(3)   n3   s3(3)  o1 f1(3)  r1  o1  o2 f2(3)  r2  o2  o3 f3(3)  r3  o3   15   999999  0   0  2+4;   % State 2 "turn on output 1 (o1)"
   n1  s1(4)  n2  s2(4)   n3   s3(4)  o1 f1(4)  r1  o1  o2 f2(4)  r2  o2  o3 f3(4)  r3  o3   15   999999  0   0    0;   % State 3 "refractory 1 (r1)"

   n1  s1(5)  11  s2(5)   n3   s3(5)  o1 f1(5)  r1  o1  o2 f2(5)  r2  o2  o3 f3(5)  r3  o3   15   999999  0   0    8;   % State 4 "initial delay (n2)"
   n1  s1(6)  n2  s2(6)   n3   s3(6)  o1 f1(6)  r1  o1  o2 f2(6)  r2  o2  o3 f3(6)  r3  o3   15   999999  0   0 16+32;  % State 5 "turn on output 2 (o2)"
   n1  s1(7)  n2  s2(7)   n3   s3(7)  o1 f1(7)  r1  o1  o2 f2(7)  r2  o2  o3 f3(7)  r3  o3   15   999999  0   0    0;   % State 6 "refractory 2 (r2)"

   n1  s1(8)  n2  s2(8)   12   s3(8)  o1 f1(8)  r1  o1  o2 f2(8)  r2  o2  o3 f3(8)  r3  o3   15  999999  0   0    64;   % State 7 "initial delay (n3)"
   n1  s1(9)  n2  s2(9)   n3   s3(9)  o1 f1(9)  r1  o1  o2 f2(9)  r2  o2  o3 f3(9)  r3  o3   15  999999  0   0 128+256; % State 8 "turn on output 3 (o3)"
   n1  s1(10) n2  s2(10)  n3   s3(10) o1 f1(10) r1  o1  o2 f2(10) r2  o2  o3 f3(10) r3  o3   15  999999  0   0    0;    % State 9 "refractory 3 (r3)"

   n1  s1(11) n2  s2(11)  n3   s3(11) o1 f1(11) r1  o1  o2 f2(11) r2  o2  o3 f3(11) r3  o3   n1   .001    0   0    0;   % State 10 Cin==>back to state 1
   n1  s1(12) n2  s2(12)  n3   s3(12) o1 f1(12) r1  o1  o2 f2(12) r2  o2  o3 f3(12) r3  o3   n2   .001    0   0    0;   % State 11 L1in==>back to state 4
   n1  s1(13) n2  s2(13)  n3   s3(13) o1 f1(13) r1  o1  o2 f2(13) r2  o2  o3 f3(13) r3  o3   n3   .001    0   0    0;   % State 12 R1in==>back to state 7
   
   n1  s1(14) n2  s2(14)  n3   s3(14) o1 f1(14) r1  o1  o2 f2(14) r2  o2  o3 f3(14) r3  o3   13  999999   0   0   2^9;  % State 13 LH2O==>back to state 4
   n1  s1(15) n2  s2(15)  n3   s3(15) o1 f1(15) r1  o1  o2 f2(15) r2  o2  o3 f3(15) r3  o3   14  999999   0   0   2^10; % State 14 RH2O==>back to state 7
                                                                               
   15   15    15   15     15     15   15   15   15  15  15   15   15  15  15   15   15  15  512   .001    0   0        -4095;   % State 15 ""
  ss1  ss1   ss1  ss2    ss1    ss3  ss1  ss1  ss1 ss1 ss1  ss1  ss1 ss1 ss1  ss1  ss1 ss1   r1   .001    0   0    -6-1*inf1;   % State 16 "stop output 1(ss1)"
  ss2  ss1   ss2  ss2    ss2    ss3  ss2  ss2  ss2 ss2 ss2  ss2  ss2 ss2 ss2  ss2  ss2 ss2   r2   .001    0   0   -48-8*inf2;   % State 17 "stop output 2(ss2)"
  ss3  ss1   ss3  ss2    ss3    ss3  ss3  ss3  ss3 ss3 ss3  ss3  ss3 ss3 ss3  ss3  ss3 ss3   r3   .001    0   0 -384-64*inf3;]; % State 18 "stop output 3(ss3)"
out=state_transition_matrix;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function plot_cum_pokes
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
global exper
% prepare axis to plot score
fig=findobj('tag',me);
figure(fig);
ax = findobj(fig,'tag','cum_poke');
if ~isempty(ax)
    axes(ax);
    set(ax,'pos',[.1 .45 .85 .5]);
else
    ax = axes('tag','cum_poke','pos',[.1 .45 .85 .5]);    
end
cla;hold on;
bgcolor={'b','g','m'};
stimcolor={'c','y','r'};
for ch=1:3
    timestamp_in=GetParam(me,['timestamp_in' num2str(ch)]);
    n_timestamp_in=sum(~isnan(timestamp_in));
    timestamp_in=timestamp_in(1:n_timestamp_in);
    hist_n=hist(timestamp_in,0:15:7200);
    plot(0:.25:120,cumsum(hist_n),[bgcolor{ch} '-']);
    
    if existparam(me,['timestamp_stim' num2str(ch)])
        timestamp_stim=GetParam(me,['timestamp_stim' num2str(ch)]);
        n_timestamp_stim=sum(~isnan(timestamp_stim));
        timestamp_stim=timestamp_stim(1:n_timestamp_stim);
        hist_n=hist(timestamp_stim,0:15:7200);
        h=plot(0:.25:120,cumsum(hist_n),[bgcolor{ch} ':']);
        set(h,'linewidth',3);
    end
end
axis('auto');
plot_ax=axis;
axis([0 125 0 plot_ax(4)]);
plot([min(120,getparam('rpbox','clock')/60) min(120,getparam('rpbox','clock')/60)],[0 plot_ax(4)],'k:');
xlabel('time (min)');
ylabel('Cumulative Pokes');
set(ax,'tag','cum_poke');
hold off;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function clear_cum_pokes
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fig=findobj('tag',me);
figure(fig);
ax = findobj(fig,'tag','cum_poke');
if ~isempty(ax)
    axes(ax);
end
cla;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function restore_event(varargin)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin
    trial_events=varargin{1};
else
    trial_events=GetParam('rpbox','trial_events');
end
SetParam(me,'timestamp_in1','value',zeros(1,100)*NaN);
SetParam(me,'timestamp_in2','value',zeros(1,100)*NaN);
SetParam(me,'timestamp_in3','value',zeros(1,100)*NaN);
InitParam(me,'timestamp_stim1','value',zeros(1,100)*NaN);
InitParam(me,'timestamp_stim2','value',zeros(1,100)*NaN);
InitParam(me,'timestamp_stim3','value',zeros(1,100)*NaN);

Event=trial_events(:,[3 4 2 5]); % [state,chan,event time, new state]
Setparam('rpbox','event','user',Event);
update_event;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];
