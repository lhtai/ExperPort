function out = pokesamp_5port(varargin)

global exper
global right1led left1led right1water left1water
if nargin > 0 
    action = lower(varargin{1});
else
    action = lower(get(gcbo,'tag'));
end

out=1;  
switch action
    
    case 'init'
        ModuleNeeds(me,{'rpbox'});
        
        SetParam(me,'priority','value',GetParam('rpbox','priority')+1);
        fig = ModuleFigure(me,'visible','off');	
        
        hs = 100;
        h = 5;
        vs = 20;
        n = 0;

        Blnk = 0;
        Ch_A= left1led; % this is just a plce holder for real odor channel
        Ch_B= right1led;% this is just a plce holder for real odor channel
        
        OdorCh=[Blnk Blnk Blnk Blnk Blnk Blnk  Blnk Blnk  Blnk Blnk Ch_A Ch_B Blnk];
        Freq  =[500 1000 2000 5000 7000 13000 15000 17000 23000 -1   500  500  NaN];  %Hz
        Dur   =[200  200  200  200  200   200   200   200   200 1000 500  500    1];  %msec
        SPL   =[-10   65   65   65   65    65    65    65    65  10  -10  -10   70];  %Max=PPdB SPL
        Str   ={'silence','1k 65dB 200ms','2k 65dB 200ms','5k 65dB 200ms','7k 65dB 200ms','13k 65dB 200ms',...
                '15k 65dB 200ms','17k 65dB 200ms','23k 65dB 200ms','wn 60dB atn 1Sec','odor A','odor B','Wav file'}; 
        InitParam(me,'ToneFreq','value',Freq);
        InitParam(me,'ToneDur','value',Dur/1000);
        InitParam(me,'ToneSPL','value',SPL);
        InitParam(me,'OdorChannel','value',OdorCh);
 
        VPS_Freq=[  -1    -1    -1     -1     -1];  %Hz
        VPS_Dur =[  10    10    10     25     25];  %msec
        VPS_SPL =[ -10    65    55     65     55];  %Max=PPdB SPL
        VPS_Str ={'silence' '10ms-65dBwn' '10ms-55dBwn' '25ms-65dBwn' '25ms-55dBwn' 'XPDing'}; 
        InitParam(me,'VPS_Freq','value',VPS_Freq);
        InitParam(me,'VPS_Dur','value',VPS_Dur);
        InitParam(me,'VPS_SPL','value',VPS_SPL);

        n=n+.2;
        InitParam(me,'TotalReward','value',80);
        TotalReward=GetParam(me,'TotalReward');
        InitParam(me,'Tone_Select','ui','popupmenu','list',Str,'value',1,'user',1,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'Tone_Select','label','Tone/OdorCh');
        InitParam(me,'Tone_Start','ui','edit','value',9,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'Tone_Start','label','Tone Start');
        InitParam(me,'DirectDeliv','ui','edit','value',20,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'DirectDeliv','label','DirectDeliv');
        InitParam(me,'TimeOut','ui','edit','value',2,'pos',[h+hs*4.45 n*vs hs*.6 vs]);
        SetParamUI(me,'TimeOut','label','Time Out');
        InitParam(me,'RewardStepTime','ui','edit','value',.3,'pos',[h+hs*5.75 n*vs hs*.6 vs]);
        SetParamUI(me,'RewardStepTime','label','RwrdStep(s)');
        n=n+1;
        InitParam(me,'Schedule','ui','popupmenu','list',{'0' '1' '2' '3' '4' '250ms' '350ms' '500ms' '600ms' '700ms' '850ms' '1sec'},'value',2,'user',2,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'Schedule','label','Schedule');
        InitParam(me,'L2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'L2_Rewards','label','L2 Rewards');
        InitParam(me,'L1_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_Rewards','label','L1 Rewards');
        InitParam(me,'R1_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_Rewards','label','R1 Rewards');
        InitParam(me,'R2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*5.75 n*vs hs*.6 vs]);
        SetParamUI(me,'R2_Rewards','label','R2 Rewards');
        n=n+1;
        InitParam(me,'VP_Snd_Signal','ui','popupmenu','list',VPS_Str,'value',1,'user',1,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'VP_Snd_Signal','label','VP_Snd_Signal');
        InitParam(me,'L2_x2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'L2_x2_Rewards','label','L2_x2_H2O');
        InitParam(me,'L1_x2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_x2_Rewards','label','L1_x2_H2O');
        InitParam(me,'R1_x2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_x2_Rewards','label','R1_x2_H2O');
        InitParam(me,'R2_x2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*5.75 n*vs hs*.6 vs]);
        SetParamUI(me,'R2_x2_Rewards','label','R2_x2_H2O');
        n=n+1;
        InitParam(me,'VP_LED_Signal','ui','popupmenu','list',{'LED on','LED off'},'value',2,'user',2,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'VP_LED_Signal','label','VP_LED_Signal');
        InitParam(me,'L2_x3_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'L2_x3_Rewards','label','L2_x3_H2O');
        InitParam(me,'L1_x3_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_x3_Rewards','label','L1_x3_H2O');
        InitParam(me,'R1_x3_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.45 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_x3_Rewards','label','R1_x3_H2O');
        InitParam(me,'R2_x3_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*5.75 n*vs hs*.6 vs]);
        SetParamUI(me,'R2_x3_Rewards','label','R2_x3_H2O');
        n=n+1;
        InitParam(me,'WaterPort','ui','popupmenu','list',{'Left1';'Right1';'Both L1&R1';'Left2';'Right2';'Both L2&R2';'Both L1&L2';'Both R1&R2';'all'},'value',1,'user',1,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'WaterPort','label','Water Port');
        InitParam(me,'L2_wVDur','ui','edit','value',.1,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'L2_wVDur','label','L2wV_Dur');
        InitParam(me,'L1_wVDur','ui','edit','value',.1,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_wVDur','label','L1wV_Dur');
        InitParam(me,'R1_wVDur','ui','edit','value',.1,'pos',[h+hs*4.45 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_wVDur','label','R1wV_Dur');
        InitParam(me,'R2_wVDur','ui','edit','value',.1,'pos',[h+hs*5.75 n*vs hs*.6 vs]);
        SetParamUI(me,'R2_wVDur','label','R2wV_Dur');
        n=n+1;
        InitParam(me,'TonePokeDur','ui','disp','value',0,'user1',0,'user2',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'TonePokeDur','label','TnPokeDur (ms)');
        InitParam(me,'nTonePoke','ui','disp','value',0,'pref',1,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'nTonePoke','label','#TonePoke');
        InitParam(me,'Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'Rewards','label','# Rewards');
        InitParam(me,'H2O_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.45 n*vs hs*.6 vs]);
        SetParamUI(me,'H2O_Rewards','label','# H2O unit');
        n=n+1;
        InitParam(me,'Bias','ui','popupmenu','list',{'Left';'Right';'L1';'R1';'L2';'R2';'none'},'value',7,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'Bias','label','BiasCorrection','enable','on');
        InitParam(me,'EnableBiasCorrection','ui','checkbox','pref',0,'value',1,'pos',[h+hs*1.8 n*vs hs*.14 vs]);
        hh=SetParamUI(me,'EnableBiasCorrection','label','Enable');
        hlabel = findobj('user',hh,'style','text');
        text_pos=get(hlabel,'pos');
        set(hlabel,'pos',text_pos+[-5 0 25 0]);
        
        n=n+1.1;
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h n*vs hs*2.7 vs]); n = n+1;

        InitParam(me,'Beep','value',[]);
        beep=InitTones;
        InitParam(me,'vp_sound','value',[]);        
        vp_sound=InitVP_Sound;
%         rpbox('initrpsound');
%         rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')},vp_sound{GetParam(me,'VP_Snd_Signal')}});

        ValidTonePokeDur = zeros(1,TotalReward);
        InitParam(me,'ValidTonePokeDur','value',ValidTonePokeDur);
        RewardAvailDur = zeros(1,TotalReward);
        InitParam(me,'RewardAvailDur','value',RewardAvailDur);
        change_schedule(GetParam(me,'Schedule'));
        InitParam(me,'Last5PokeSide','value',[]);
        InitParam(me,'Last5Poke','value',[]);        
        rpbox('send_matrix', [0 0 0 0 0 0 0 0 0 0 0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix(NextParam));
        
        set(fig,'pos',[140 461-n*vs hs*7.6 (n+17)*vs],'visible','on');
        plot_schedule;

    case 'trialready'
%         rpbox('send_matrix',state_transition_matrix(NextParam));
        
    case 'trialend'
        
    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        SetParam(me,'Rewards',0);
        SetParam(me,'H2O_Rewards',0);
        SetParam(me,'L1_Rewards',0);
        SetParam(me,'L1_x2_Rewards',0);
        SetParam(me,'L1_x3_Rewards',0);
        SetParam(me,'L2_Rewards',0);
        SetParam(me,'L2_x2_Rewards',0);
        SetParam(me,'L2_x3_Rewards',0);
        SetParam(me,'R1_Rewards',0);
        SetParam(me,'R1_x2_Rewards',0);
        SetParam(me,'R1_x3_Rewards',0);
        SetParam(me,'R2_Rewards',0);
        SetParam(me,'R2_x2_Rewards',0);
        SetParam(me,'R2_x3_Rewards',0);
        SetParam(me,'nTonePoke',0);
        SetParam(me,'Last5PokeSide',[]);
        SetParam(me,'Last5Poke',[]);
        SetParam(me,'Bias',7);
        update_plot;   
%         rpbox('initrpsound');
        rpbox('send_matrix', [0 0  0 0  0 0  0 0  0 0  0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix(NextParam));
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
%         rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')},vp_sound{GetParam(me,'VP_Snd_Signal')}});
        Message('control','');
        
    case 'update'
        Event=Getparam('rpbox','event','user'); % [state,chan,event time]
        for i=1:size(Event,1)
            if Event(i,2)==1        %tone poke in
                SetParam(me,'TonePokeDur','user1',Event(i,3));
                SetParam(me,'nTonePoke',GetParam(me,'nTonePoke')+1);
            elseif Event(i,2)==2    %tone poke out
                TonePokeDurUser1=GetParam(me,'TonePokeDur','user1');
                SetParam(me,'TonePokeDur','user2',Event(i,3));
                TonePokeDur=(Event(i,3)-TonePokeDurUser1)*1000;
                SetParam(me,'TonePokeDur',TonePokeDur);
            end
            if Event(i,2)==11 && ismember(Event(i,1),[26 36])        %Left Valid poke
                message(me,'Valid Poke','cyan');
                % if both side is avaiable, more than 10 times in a roll to the same
                % side disables that side. Left=1; Right=2
                Last5PokeSide=[GetParam(me,'Last5PokeSide') 1];
                if length(Last5PokeSide)>5
                    Last5PokeSide=Last5PokeSide(end-4:end);
                end
                SetParam(me,'Last5PokeSide',Last5PokeSide);
                if  Event(i,1)==26        %L1_reward
                    SetParam(me,'L1_Rewards',GetParam(me,'L1_Rewards')+1);
                    Last5Poke=[GetParam(me,'Last5Poke') 1];
                    if length(Last5Poke)>5
                        Last5Poke=Last5Poke(end-4:end);
                    end
                    SetParam(me,'Last5Poke',Last5Poke);
                elseif  Event(i,1)==36        %L2_reward
                    SetParam(me,'L2_Rewards',GetParam(me,'L2_Rewards')+1);
                    Last5Poke=[GetParam(me,'Last5Poke') 3];
                    if length(Last5Poke)>5
                        Last5Poke=Last5Poke(end-4:end);
                    end
                    SetParam(me,'Last5Poke',Last5Poke);
                end
                SetParam(me,'H2O_Rewards',...                                
                GetParam(me,'L1_x3_Rewards')*2+GetParam(me,'L1_x2_Rewards')+GetParam(me,'L1_Rewards')+...
                GetParam(me,'L2_x3_Rewards')*2+GetParam(me,'L2_x2_Rewards')+GetParam(me,'L2_Rewards')+...
                GetParam(me,'R1_x3_Rewards')*2+GetParam(me,'R1_x2_Rewards')+GetParam(me,'R1_Rewards')+...
                GetParam(me,'R2_x3_Rewards')*2+GetParam(me,'R2_x2_Rewards')+GetParam(me,'R2_Rewards'));
            elseif Event(i,2)==11 && ismember(Event(i,1),[31 41])        %Right Valid poke
                message(me,'Valid Poke','cyan');
                Last5PokeSide=[GetParam(me,'Last5PokeSide') 2];
                if length(Last5PokeSide)>5
                    Last5PokeSide=Last5PokeSide(end-4:end);
                end
                SetParam(me,'Last5PokeSide',Last5PokeSide);
                if  Event(i,1)==31        %R1_reward
                    SetParam(me,'R1_Rewards',GetParam(me,'R1_Rewards')+1);
                    Last5Poke=[GetParam(me,'Last5Poke') 2];
                    if length(Last5Poke)>5
                        Last5Poke=Last5Poke(end-4:end);
                    end
                    SetParam(me,'Last5Poke',Last5Poke);
                elseif  Event(i,1)==41        %R2_reward
                    SetParam(me,'R2_Rewards',GetParam(me,'R2_Rewards')+1);
                    Last5Poke=[GetParam(me,'Last5Poke') 4];
                    if length(Last5Poke)>5
                        Last5Poke=Last5Poke(end-4:end);
                    end
                    SetParam(me,'Last5Poke',Last5Poke);
                end
                SetParam(me,'H2O_Rewards',...                                
                GetParam(me,'L1_x3_Rewards')*2+GetParam(me,'L1_x2_Rewards')+GetParam(me,'L1_Rewards')+...
                GetParam(me,'L2_x3_Rewards')*2+GetParam(me,'L2_x2_Rewards')+GetParam(me,'L2_Rewards')+...
                GetParam(me,'R1_x3_Rewards')*2+GetParam(me,'R1_x2_Rewards')+GetParam(me,'R1_Rewards')+...
                GetParam(me,'R2_x3_Rewards')*2+GetParam(me,'R2_x2_Rewards')+GetParam(me,'R2_Rewards'));
            elseif  Event(i,2)==11 && (Event(i,1)==24)        %L1_x2_reward
                SetParam(me,'L1_x2_Rewards',GetParam(me,'L1_x2_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==29)        %R1_x2_reward
                SetParam(me,'R1_x2_Rewards',GetParam(me,'R1_x2_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==34)        %L2_x2_reward
                SetParam(me,'L2_x2_Rewards',GetParam(me,'L2_x2_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==39)        %R2_x2_reward
                SetParam(me,'R2_x2_Rewards',GetParam(me,'R2_x2_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==22)        %L1_x3_reward
                SetParam(me,'L1_x2_Rewards',GetParam(me,'L1_x2_Rewards')-1);
                SetParam(me,'L1_x3_Rewards',GetParam(me,'L1_x3_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==27)        %R1_x3_reward
                SetParam(me,'R1_x2_Rewards',GetParam(me,'R1_x2_Rewards')-1);
                SetParam(me,'R1_x3_Rewards',GetParam(me,'R1_x3_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==32)        %L2_x3_reward
                SetParam(me,'L2_x2_Rewards',GetParam(me,'L2_x2_Rewards')-1);
                SetParam(me,'L2_x3_Rewards',GetParam(me,'L2_x3_Rewards')+1);
            elseif  Event(i,2)==11 && (Event(i,1)==37)        %R2_x3_reward
                SetParam(me,'R2_x2_Rewards',GetParam(me,'R2_x2_Rewards')-1);
                SetParam(me,'R2_x3_Rewards',GetParam(me,'R2_x3_Rewards')+1);
            elseif Event(i,1)==43    %time out
                message(me,'Time Out');
            end
        end

    case 'init_schedule'
    change_schedule(1);

    case 'schedule'
        change_schedule(get(gcbo,'value'));
        rpbox('send_matrix',state_transition_matrix(NextParam));
        update_plot;
        
    case 'enablebiascorrection'
        if GetParam(me,'EnableBiasCorrection')
            SetParamUI(me,'Bias','enable','on');
        else
            SetParamUI(me,'Bias','enable','off');            
        end
        
    case {'directdeliv','tone_start'}
        rpbox('send_matrix',state_transition_matrix(NextParam));
        update_plot;

    case {'waterport','L1_wVDur','L2_wVDur','R1_wVDur','R2_wVDur',}
        eval([me '(''vp_snd_signal'');']);
        rpbox('send_matrix',state_transition_matrix(NextParam));
    
    case 'tone_select'
        beep=GetParam(me,'beep');
        Freq=GetParam(me,'ToneFreq');
        n_tones=length(Freq);
        if GetParam(me,'Tone_Select')==n_tones
            %             RPFs=5e7/2^10;
            RPFs = get_generic('sampling_rate');
            [filename, pathname] = uigetfile('*.wav','Pick an Wav file');
            [s, Fs]=wavread([ pathname filename]);
            if size(s,2)>1
                ButtonName=questdlg('2 sound channel found! Which chanel?', ...
                    'Choose sound channel', ...
                    '1st','2nd','Mix both','1st');
                switch ButtonName
                    case '1st', 
                        s=s(:,1);
                    case '2nd',
                        s=s(:,2);
                    case 'Mix both',
                        s=mean(s,2);
                end % switch                
            end
            %normalize s
            s=s-mean(s);
            s=s/max(abs(s))/2;
            [nrat,drat]=rat( RPFs / Fs );
            sRPS=resample( s, nrat, drat );
            beep{n_tones}=sRPS';
            SetParam(me,'beep',beep);
            Str=GetParam(me,'Tone_Select','list');
            Dur=round(length(sRPS)/RPFs*1000);
            Str{end}=[filename(1:end-4) ' ' num2str(Dur) 'ms'];            
            SetParam(me,'Tone_Select','list',Str);
        else
        end
%         rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')}});
        
    case 'vp_snd_signal'
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
        wpt=GetParam(me,'WaterPort');   %1,4,7:Left, 2,5,8:Right, 3,6,9:Both
        if ismember(wpt,[2 5 8])
            localized_vp_sound=[vp_sound{GetParam(me,'VP_Snd_Signal')}*0;vp_sound{GetParam(me,'VP_Snd_Signal')}];
        elseif ismember(wpt,[1 4 7])
            localized_vp_sound=[vp_sound{GetParam(me,'VP_Snd_Signal')};vp_sound{GetParam(me,'VP_Snd_Signal')}*0];
        elseif ismember(wpt,[3 6 9])
            localized_vp_sound=[vp_sound{GetParam(me,'VP_Snd_Signal')};vp_sound{GetParam(me,'VP_Snd_Signal')}];
        end
%         rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')},localized_vp_sound});
        
    case 'state512'
        SetParam(me,'Rewards',GetParam(me,'Rewards')+1);
        rpbox('send_matrix',state_transition_matrix(NextParam));
        update_plot;
        
    case 'close'
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=NextParam
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
global right1led left1led right1water left1water right2water left2water
Reward = GetParam(me,'Rewards');
TotalReward=GetParam(me,'TotalReward');
dd = 2-(GetParam(me,'DirectDeliv')>Reward);

% if Reward >= TotalReward
%     Reward=rem((Reward-dd),TotalReward)+dd;
% else
    Reward=Reward+1;
% end

effective_trial=min(Reward,TotalReward);
vpd=GetParam(me,'ValidTonePokeDur');
vpd=vpd(effective_trial);
if vpd < 0.001 % vpd has to be larger than the sampling reate of RPDevice
    vpd=0.001;  % sec
end

rad=GetParam(me,'RewardAvailDur');
rad=rad(effective_trial);
wpt=GetParam(me,'WaterPort');   %1:Left, 2:Right, 3:Both
if wpt==1
    wpt=left1water;
elseif wpt==2
    wpt=right1water;
elseif wpt==3
    wpt=right1water+left1water;
elseif wpt==4
    wpt=left2water;
elseif wpt==5
    wpt=right2water;
elseif wpt==6
    wpt=right2water+left2water;
elseif wpt==7
    wpt=left1water+left2water;
elseif wpt==8
    wpt=right1water+right2water;
elseif wpt==9
    wpt=right1water+left1water+right2water+left2water;
else
    wpt=0;
end
tns=GetParam(me,'Tone_Start');
tns=(tns<=Reward);

tnd=GetParam(me,'ToneDur');
tnd=tnd(GetParam(me,'Tone_Select'));
tmo=GetParam(me,'TimeOut');
if tmo<0.001
    tmo=.001;
end

out=[dd,vpd,rad,wpt,tns,tnd,tmo];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_transition_matrix(varargin)
% varargin={dd,vpd,rad,wpt,tns,tnd,tmo}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
global right1water left1water right2water left2water right1led left1led left2led right2led center1led
c1led=center1led;

if nargin<2
    dd =varargin{1}(1);
    vpd=varargin{1}(2);
    rad=varargin{1}(3);
    wpt=varargin{1}(4);
    tns=varargin{1}(5);
    tnd=varargin{1}(6);
    tmo=varargin{1}(7);    
elseif nargin>6
    dd =varargin{1};
    vpd=varargin{2};
    rad=varargin{3};
    wpt=varargin{4};
    tns=varargin{5};
    tnd=varargin{6};
    tmo=varargin{7};    
else
    error('wrong input format ');
    return
end
L1wvd=GetParam(me,'L1_wVDur');
L2wvd=GetParam(me,'L2_wVDur');
R1wvd=GetParam(me,'R1_wVDur');
R2wvd=GetParam(me,'R2_wVDur');
wvd=mean([L1wvd L2wvd R1wvd R2wvd]);

ltd=(tnd-vpd-0.6);  %leftover tone duration
ltd=ltd*(ltd>0);
if ltd < 0.001 % ltd has to be larger than the sampling reate of RPDevice
    ltd=0.001;  % sec
end
och=GetParam(me,'OdorChannel');
och=och(GetParam(me,'Tone_Select'));
odr=och + (2^2)*(och>0);

WaterPort=GetParam(me,'WaterPort');
if WaterPort==1
    LED=left1led;
elseif WaterPort==2
    LED=right1led;
elseif WaterPort==3
    LED=right1led+left1led;
elseif WaterPort==4
    LED=left2led;
elseif WaterPort==5
    LED=right2led;
elseif WaterPort==6
    LED=right2led+left2led;
elseif WaterPort==7
    LED=left1led+left2led;
elseif WaterPort==8
    LED=right1led+right2led;
elseif WaterPort==9
    LED=right1led+left1led+right2led+left2led;
else
    LED=0;
end
LED=LED*(GetParam(me,'VP_LED_Signal')==1);

state_transition_matrix{1}=[ ...
%  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out  TimeUp Timer DIO   AO  
    1    0    0    0     0    0     0    0     0    0     0     180   0      0;  % State 0 "Pre-State"
    1    5    5    5     5    5     5    5     5    5     2     vpd  odr   tns;  % State 1 "Center Poke in"
    2    2    2    2     2    2     2    2     2    2     3    .001   0      2;  % State 2 "Valid poke sound"
    3    3    3    3     3    3     3    3     3    3     4     wvd wpt+LED  0;  % State 3 "Valid Poke ==> Water!!! :)"
    1    4   512  512   512  512   512  512   512  512    0     rad   0      0;  % State 4 "End trial when the rat finds water within rad"
    5    5    5    5     5    5     5    5     5    5     0     tmo  c1led   0;];% State 5 "TimeOut ==> House Light "

% {'Left1';'Right1';'Both L1&R1';'Left2';'Right2';'Both L2&R2';'Both L1&L2';'Both R1&R2';'all'}
PokeInStates=[22 42 22 42 42 42 22 42 22;
              42 42 42 32 42 32 32 42 32;
              42 27 27 42 42 42 42 27 27;
              42 42 42 42 37 37 42 37 37];
Last5PokeSide=GetParam(me,'Last5PokeSide');
Last5Poke=GetParam(me,'Last5Poke');
if strcmp(GetParamUI('pokesamp_5port','Bias','enable'),'on')
    if ismember(WaterPort,[3 6 7 8]) && length(Last5Poke)>4
        if sum(abs(diff(Last5Poke)))==0
            SetParam(me,'Bias',Last5Poke(end)+2);
        elseif ~sum(ismember(Last5Poke(end-3:end),(GetParam(me,'Bias')-2)))
            SetParam(me,'Bias',7);
        end
    elseif ismember(WaterPort,9) && length(Last5Poke)>4
        if sum(abs(diff(Last5Poke)))==0
            SetParam(me,'Bias',Last5Poke(end)+2);
        elseif sum(abs(diff(Last5PokeSide)))==0
            SetParam(me,'Bias',Last5PokeSide(end));
        elseif ~sum(ismember(Last5Poke(end-3:end),(GetParam(me,'Bias')-2))) && ~sum(ismember(Last5PokeSide(end-3:end),(GetParam(me,'Bias'))))
            SetParam(me,'Bias',7);
        end
    end
else
    SetParam(me,'Bias',7);
end

if GetParam(me,'Bias')==1       % too many left poke
    PokeInStates(1:2,[3 6 9])=42;
elseif GetParam(me,'Bias')==2   % too many right poke
    PokeInStates(3:4,[3 6 9])=42;
elseif GetParam(me,'Bias')==3   % too many L1
    PokeInStates(1,[3 6 7 9])=42;
elseif GetParam(me,'Bias')==4   % too many R1
    PokeInStates(3,[3 6 8 9])=42;
elseif GetParam(me,'Bias')==5   % too many L2
    PokeInStates(2,[3 6 7 9])=42;
elseif GetParam(me,'Bias')==6   % too many R2
    PokeInStates(4,[3 6 8 9])=42;
end
L1inS=PokeInStates(1,WaterPort);
L2inS=PokeInStates(2,WaterPort);
R1inS=PokeInStates(3,WaterPort);
R2inS=PokeInStates(4,WaterPort);
rst=GetParam(me,'RewardStepTime');

state_transition_matrix{2}=[ ...
%  Cin Cout L1in  L1out R1in  R1out  L2in  L2out R2in  R2out TimeUp        Timer DIO         AO  
   11    0    0     0     0     0      0     0     0     0     0           180   0             0;  % State  0 "Pre-State"
    zeros(10,14);
   11   43   11    11    11    11     11    11    11    11    12           .01   0             0;  % State 11 "Center Poke in, before tone on"
   12   42   12    12    12    12     12    12    12    12    13           vpd  odr        tns+0;  % State 12 "Tone On"
   13   19 L1inS+4 13  R1inS+4 13  L2inS+4  13  R2inS+4 13    14           rst  odr            0;  % State 13 "pre- Center Poke out 0~300ms after VPD"
   14   20 L1inS+2 14  R1inS+2 14  L2inS+2  14  R2inS+2 14    15+(ltd==0)  rst  odr            0;  % State 14 "pre- Center Poke out 300~600ms after VPD"
   15   21  L1inS  15   R1inS  15   L2inS   15   R2inS  15    16           ltd   0             0;  % State 15 "pre- Center Poke out >600ms w/ left over sound"
   16   16  L1inS  16   R1inS  16   L2inS   16   R2inS  16     0           rad  LED            2;  % State 16 "Reward Avaiable Dur (poke dur >400ms after VPD)"
   17   17 L1inS+2 17  R1inS+2 17  L2inS+2  17  R2inS+2 17     0           rad  LED            2;  % State 17 "Reward Avaiable Dur (poke dur 200~400ms after VPD)"
   18   18 L1inS+4 18  R1inS+4 18  L2inS+4  18  R2inS+4 18     0           rad  LED            2;  % State 18 "Reward Avaiable Dur (poke dur 0~200ms after VPD)"
   19   19   19    19    19    19     19    19    19    19    18         0.001   0          -tns;  % state 19 turn off sound ==>go to "Reward Avaiable Dur"
   20   20   20    20    20    20     20    20    20    20    17         0.001   0          -tns;  % state 20 turn off sound ==>go to "Reward Avaiable Dur"
   21   21   21    21    21    21     21    21    21    21    16         0.001   0          -tns;  % state 21 turn off sound ==>go to "Reward Avaiable Dur"   
   22   22   22    22    22    22     22    22    22    22    23         L1wvd  left1water     0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23   23    23    23    23     23    23    23    23    24           0.1   0             0;  % State 23 "water valve interval"   
   24   24   24    24    24    24     24    24    24    24    25         L1wvd  left1water     0;  % State 24 "Valid Poke ==> Water!!! :)"
   25   25   25    25    25    25     25    25    25    25    26           0.1   0             0;  % State 25 "water valve interval"   
   26   26   26    26    26    26     26    26    26    26    512        L1wvd  left1water     0;  % State 26 "Valid Poke ==> Water!!! :)"
   
   27   27   27    27    27    27     27    27    27    27    28         R1wvd  right1water    0;  % State 27 "Valid Poke ==> Water!!! :)"
   28   28   28    28    28    28     28    28    28    28    29           0.1   0             0;  % State 28 "water valve interval"
   29   29   29    29    29    29     29    29    29    29    30         R1wvd  right1water    0;  % State 29 "Valid Poke ==> Water!!! :)"
   30   30   30    30    30    30     30    30    30    30    31           0.1   0             0;  % State 30 "water valve interval"
   31   31   31    31    31    31     31    31    31    31    512        R1wvd  right1water    0;  % State 31 "Valid Poke ==> Water!!! :)"

   32   32   32    32    32    32     32    32    32    32    33         L2wvd  left2water     0;  % State 32 "Valid Poke ==> Water!!! :)"
   33   33   33    33    33    33     33    33    33    33    34           0.1   0             0;  % State 33 "water valve interval"
   34   34   34    34    34    34     34    34    34    34    35         L2wvd  left2water     0;  % State 34 "Valid Poke ==> Water!!! :)"
   35   35   35    35    35    35     35    35    35    35    36           0.1   0             0;  % State 35 "water valve interval"
   36   36   36    36    36    36     36    36    36    36    512        L2wvd  left2water     0;  % State 36 "Valid Poke ==> Water!!! :)"
   
   37   37   37    37    37    37     37    37    37    37    38         R2wvd  right2water    0;  % State 37 "Valid Poke ==> Water!!! :)"
   38   38   38    38    38    38     38    38    38    38    39           0.1   0             0;  % State 38 "water valve interval"
   39   39   39    39    39    39     39    39    39    39    40         R2wvd  right2water    0;  % State 39 "Valid Poke ==> Water!!! :)"
   40   40   40    40    40    40     40    40    40    40    41           0.1   0             0;  % State 40 "water valve interval"
   41   41   41    41    41    41     41    41    41    41    512        R2wvd  right2water    0;  % State 41 "Valid Poke ==> Water!!! :)"   
   
   42   42   42    42    42    42     42    42    42    42    43         0.001   0          -tns;  % State 42 turn off sound ==>go to "TimeOut"
   43   43   43    43    43    43     43    43    43    43     0           tmo   0             0;];% state 43 "TimeOut ==> House Light "


out=state_transition_matrix{dd};


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function plot_schedule
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% prepare axis to plot schedule
fig=findobj('tag',me);
figure(fig);
h = findobj(fig,'tag','plot_schedule');
if ~isempty(h)
    axes(h);
    set(h,'pos',[0.15 0.72 0.8 0.25]);
else
    h = axes('tag','plot_schedule','pos',[0.15 0.72 0.8 0.25]);    
end
ValidTonePokeDur=GetParam(me,'ValidTonePokeDur');
plot(ValidTonePokeDur,'.'); hold on
plot(1,ValidTonePokeDur(1),'or');
ax = axis;
os = GetParam(me,'tone_start');
plot([os os],[0,1],':k');
ax(1) = 1; ax(2) = GetParam(me,'TotalReward');
axis([ax(1) ax(2) 0 ax(4)+.1]);
xlabel('rewards');
ylabel('Valid TonePokeDur (sec)');
set(h,'tag','plot_schedule');

h = findobj(fig,'tag','plot_RewardAvailDur');
if ~isempty(h)
    axes(h);
    set(h,'pos',[0.15 0.38 0.8 0.25]);
else
    h = axes('tag','plot_RewardAvailDur','pos',[0.15 0.38 0.8 0.25]);    
end
RewardAvailDur=GetParam(me,'RewardAvailDur');

plot(RewardAvailDur,'.'); hold on
dd = GetParam(me,'DirectDeliv');
plot(1:dd,RewardAvailDur(1:dd),'.c')
plot(1,RewardAvailDur(1),'or');

ax = axis;
plot([os os],[0,10],':k');
ax(1) = 1; ax(2) = GetParam(me,'TotalReward');
axis([ax(1) ax(2) 0 ax(4)]);
xlabel('rewards');
ylabel('RewardAvailDur  (sec)');
set(h,'tag','plot_RewardAvailDur');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_plot
global exper

reward = GetParam(me,'Rewards');

fig = findobj('tag',me);

a = findobj(fig,'tag','plot_schedule');
os = GetParam(me,'tone_start');
ValidTonePokeDur=GetParam(me,'ValidTonePokeDur');
RewardAvailDur=GetParam(me,'RewardAvailDur');
dd = GetParam(me,'DirectDeliv');
TotalReward=GetParam(me,'TotalReward');
eff_reward=min(reward+1,TotalReward);
ax_range=max(reward+1,TotalReward);
if ~isempty(a)
    axes(a);
    cla;
    plot(ValidTonePokeDur,'.'); hold on
    plot(reward+1,ValidTonePokeDur(eff_reward),'or');
    ax = axis;
    plot([os os],[0,1],':k');
    ax(1) = 1; ax(2) =ax_range;ax(3)=0;
    axis(ax);
    xlabel('rewards');
    ylabel('ValidTonePokeDur (sec)');
    set(a,'tag','plot_schedule');
end

b = findobj(fig,'tag','plot_RewardAvailDur');
if ~isempty(b)
    axes(b);
    cla;
    plot(RewardAvailDur,'.'); hold on
    plot(1:dd,RewardAvailDur(1:dd),'.c')   % direct delivery: cyan
    plot(reward+1,RewardAvailDur(eff_reward),'or');
    ax = axis;
    plot([os os],[0,10],':k');
    ax(1) = 1; ax(2) = ax_range;ax(3)=0;
    axis(ax);
    xlabel('rewards');
    ylabel('RewardAvailDur (sec)');
    set(b,'tag','plot_RewardAvailDur');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function change_schedule(id)
global exper

tr = GetParam(me,'TotalReward');
ValidTonePokeDur = [];
RewardAvailDur = [];

switch id
case 1
    % TonePokeValidDuration was progressively increased
    ValidTonePokeDur(1:ceil(tr/6))  = 0;
    ValidTonePokeDur(ceil(tr/6)+1:ceil(tr/3)*2) = 0.05;
    ValidTonePokeDur(ceil(tr/3)*2+1 : tr) = 0.1;
    
    % The rat has to go to the water port in 'RewardAvailDur' after he get out of the Tone port.
    % 'RewardAvailDur' is progressively decreased
    RewardAvailDur(1:ceil(tr/3))  = 10;
    RewardAvailDur(ceil(tr/3)+1:ceil(tr/3)*2) = 8;
    RewardAvailDur(ceil(tr/3)*2+1:tr) = 5;
    
case 2
    % TonePokeValidDuration was progressively increased
    ValidTonePokeDur(1:ceil(tr/6))  = 0;
    ValidTonePokeDur(ceil(tr/6)+1:ceil(tr/6)*2) = 0.05;
    ValidTonePokeDur(ceil(tr/6)*2+1:ceil(tr/6)*3) = 0.1;
    ValidTonePokeDur(ceil(tr/6)*3+1:tr) = 0.2;
    
    % The rat has to go to the water port in 'RewardAvailDur' after he get out of the Tone port.
    % 'RewardAvailDur' is progressively decreased
    RewardAvailDur(1:ceil(tr/3))  = 10;
    RewardAvailDur(ceil(tr/3)+1:ceil(tr/3)*2) = 8;
    RewardAvailDur(ceil(tr/3)*2+1:tr) = 5;
    
case 3
    ValidTonePokeDur(1:ceil(tr/6))  = 0.1;
    ValidTonePokeDur(ceil(tr/6)+1:ceil(tr/6)*2) = 0.1;
    ValidTonePokeDur(ceil(tr/6)*2+1:ceil(tr/6)*3) = 0.2;
    ValidTonePokeDur(ceil(tr/6)*3+1:tr) = 0.3;
    RewardAvailDur(1:tr)  = 3;
case 4
    ValidTonePokeDur(1:ceil(tr/6)*2)  = 0.3;
    ValidTonePokeDur(ceil(tr/6)*2+1:tr) = 0.4;
    RewardAvailDur(1:tr)  = 2;
case 5
    ValidTonePokeDur(1:tr)  = 0.4;
    RewardAvailDur(1:tr)  = 2;
case 6
    ValidTonePokeDur(1:tr)  = 0.25;
    RewardAvailDur(1:tr)  = 2;
case 7
    ValidTonePokeDur(1:tr)  = 0.35;
    RewardAvailDur(1:tr)  = 2;
case 8
    ValidTonePokeDur(1:tr)  = 0.5;
    RewardAvailDur(1:tr)  = 2;
case 9
    ValidTonePokeDur(1:tr)  = 0.60;
    RewardAvailDur(1:tr)  = 2;
case 10
    ValidTonePokeDur(1:tr)  = 0.70;
    RewardAvailDur(1:tr)  = 2;
case 11
    ValidTonePokeDur(1:tr)  = 0.85;
    RewardAvailDur(1:tr)  = 2;
case 12
    ValidTonePokeDur(1:tr)  = 1;
    RewardAvailDur(1:tr)  = 2;
end

SetParam(me,'ValidTonePokeDur',ValidTonePokeDur);
SetParam(me,'RewardAvailDur',RewardAvailDur);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=InitTones

FilterPath=[GetParam('rpbox','protocol_path') '\PPfilter.mat'];
if ( size(dir(FilterPath),1) == 1 )
    PP=load(FilterPath);
    PP=PP.PP;
    message(me,'Generating Calibrated Tones');
else
    PP=[];
    message(me,'Generating Non-calibrated Tones');
end

Freq=GetParam(me,'ToneFreq');
Dur=GetParam(me,'ToneDur')*1000;
SPL=GetParam(me,'ToneSPL');
n_tones=length(Freq);
ToneAttenuation = ones(1,n_tones)*70 -SPL;
% RPFs=5e7/2^10;
RPFs = get_generic('sampling_rate');

for tn=1:n_tones-1
    if isempty(PP) | Freq(tn)== -1
        ToneAttenuation_adj = ToneAttenuation(tn);
    else
        ToneAttenuation_adj = ToneAttenuation(tn) - ppval(PP, log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj = ToneAttenuation_adj .* (ToneAttenuation_adj > 0);
    end
    beep{tn}  = 1 * makebeep(RPFs, ToneAttenuation_adj ,Freq(tn), Dur(tn),3);
end
SetParam(me,'beep',beep);
out=beep;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=InitVP_Sound

FilterPath=[GetParam('rpbox','protocol_path') '\PPfilter.mat'];
if ( size(dir(FilterPath),1) == 1 )
    PP=load(FilterPath);
    PP=PP.PP;
    message(me,'Generating Calibrated Tones');
else
    PP=[];
    message(me,'Generating Non-calibrated Tones');
end

Freq=GetParam(me,'VPS_Freq');
Dur=GetParam(me,'VPS_Dur');
SPL=GetParam(me,'VPS_SPL');
% RPFs=5e7/2^10;
RPFs = get_generic('sampling_rate');
n_tones=length(Freq);
ToneAttenuation = ones(1,n_tones)*70 -SPL;

for tn=1:n_tones
    if isempty(PP) | Freq(tn)== -1
        ToneAttenuation_adj = ToneAttenuation(tn);
    else
        ToneAttenuation_adj = ToneAttenuation(tn) - ppval(PP, log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj = ToneAttenuation_adj .* (ToneAttenuation_adj > 0);
    end
    vp_sound{tn}  = 1 * makebeep(RPFs, ToneAttenuation_adj ,Freq(tn), Dur,3);
end
[s, Fs]=wavread('XPding88200.wav');
%normalize s
s=s-mean(s);
% s=s/max(abs(s))/2;
[nrat,drat]=rat( RPFs / Fs );
sRPS=resample( s, nrat, drat );
vp_sound{tn+1}=sRPS'/20;

SetParam(me,'vp_sound',vp_sound);
out=vp_sound;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];

