function out = CenterReward_training(varargin)

global exper OneChSound_ID OneChSound_side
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
        InitParam(me,'Schedule','ui','popupmenu','list',{'0' '1' '2' '3' '4' '250ms' '350ms' '500ms' '600ms' '700ms' '850ms' '1sec'},'value',2,'user',2,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'Schedule','label','Schedule');
        InitParam(me,'DirectDeliv','ui','edit','value',20,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'DirectDeliv','label','DirectDeliv');
        InitParam(me,'TimeOut','ui','edit','value',2,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'TimeOut','label','Time Out');

        n=n+1;
        InitParam(me,'VP_Snd_Signal','ui','popupmenu','list',VPS_Str,'value',1,'user',1,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'VP_Snd_Signal','label','VP_Snd_Signal');
        InitParam(me,'nTonePoke','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'nTonePoke','label','#TonePoke');
        InitParam(me,'RewardStepTime','ui','edit','value',.2,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'RewardStepTime','label','RwrdStep(s)');
        InitParam(me,'Tone_Start','ui','edit','value',9,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'Tone_Start','label','Tone Start');
        
        n=n+1;
        InitParam(me,'VP_LED_Signal','ui','popupmenu','list',{'LED on','LED off'},'value',2,'user',2,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'VP_LED_Signal','label','VP_LED');
        InitParam(me,'Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'Rewards','label','# Rewards');
        InitParam(me,'L1_x1_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_x1_Rewards','label','L1_x1_H2O');
        InitParam(me,'R1_x1_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_x1_Rewards','label','R1_x1_H2O');

        n=n+1;
        InitParam(me,'TR_LED_Signal','ui','popupmenu','list',{'LR LED on','LR LED off'},'value',2,'user',2,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'TR_LED_Signal','label','Trial_ready_LED');
        InitParam(me,'H2O_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'H2O_Rewards','label','# H2O unit');
        InitParam(me,'L1_x2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_x2_Rewards','label','L1_x2_H2O');
        InitParam(me,'R1_x2_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_x2_Rewards','label','R1_x2_H2O');

        n=n+1;
        InitParam(me,'InitPort','ui','popupmenu','list',{'Left1';'Right1';'Both L1&R1';'LR_Switch@200Rwd';'RL_Switch@100Rwd';'LR_Switch@50Rwd'},'value',3,'user',3,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'InitPort','label','Init. Port');
        InitParam(me,'Current_Bias','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'Current_Bias','label','current_bias');
        InitParam(me,'L1_x3_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_x3_Rewards','label','L1_x3_H2O');
        InitParam(me,'R1_x3_Rewards','ui','disp','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_x3_Rewards','label','R1_x3_H2O');

        n=n+1;
        InitParam(me,'TonePokeDur','ui','disp','value',0,'user1',0,'user2',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'TonePokeDur','label','TnPokeDur (ms)');
        InitParam(me,'Max_Bias','ui','edit','value',10,'pos',[h+hs*1.8 n*vs hs*.6 vs]);
        SetParamUI(me,'Max_Bias','label','Max_Bias');
        InitParam(me,'L1_H2Os','ui','disp','value',0,'pref',0,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'L1_H2Os','label','total L1 H2O','background',[0 1 1]);
        InitParam(me,'R1_H2Os','ui','disp','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'R1_H2Os','label','total R1 H2O','background',[0 1 1]);

        n=n+1;
        InitParam(me,'Bias','ui','popupmenu','list',{'Left';'Right';'none'},'value',3,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'Bias','label','BiasCorrection','enable','on');
        InitParam(me,'EnableBiasCorrection','ui','checkbox','pref',0,'value',1,'pos',[h+hs*1.8 n*vs hs*.14 vs]);

        InitParam(me,'H2O_VDur','ui','edit','value',.1,'pos',[h+hs*3.15 n*vs hs*.6 vs]);
        SetParamUI(me,'H2O_VDur','label','H2O_VDur');
        InitParam(me,'H2O_port','ui','popupmenu','list',[0 2 4],'value',2,'pref',1,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
        SetParamUI(me,'H2O_port','label','H2O Port','labelbackground',[0 1 1]);
%         InitParam(me,'R1_wVDur','ui','edit','value',.1,'pos',[h+hs*4.5 n*vs hs*.6 vs]);
%         SetParamUI(me,'R1_wVDur','label','R1wV_Dur');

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
        rpbox('initrpsound');
        rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')},vp_sound{GetParam(me,'VP_Snd_Signal')}},[1 2]+OneChSound_ID,OneChSound_side);

        ValidTonePokeDur = zeros(1,TotalReward);
        InitParam(me,'ValidTonePokeDur','value',ValidTonePokeDur);
        RewardAvailDur = zeros(1,TotalReward);
        InitParam(me,'RewardAvailDur','value',RewardAvailDur);
        change_schedule(GetParam(me,'Schedule'));
        InitParam(me,'LastFewPokeSide','value',[]);
        InitParam(me,'LastFewPoke','value',[]);        
        rpbox('send_matrix', [0 0  0 0  0 0  0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix(NextParam));
        
        set(fig,'pos',[140 461-n*vs hs*6 (n+17)*vs],'visible','on');
        plot_schedule;

    case 'trialready'
%         rpbox('send_matrix',state_transition_matrix(NextParam));
        
    case 'trialend'
        
    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        SetParam(me,'Rewards',0);
        SetParam(me,'H2O_Rewards',0);
        SetParam(me,'L1_H2Os',0);
        SetParam(me,'L1_x1_Rewards',0);
        SetParam(me,'L1_x2_Rewards',0);
        SetParam(me,'L1_x3_Rewards',0);
        SetParam(me,'R1_H2Os',0);
        SetParam(me,'R1_x1_Rewards',0);
        SetParam(me,'R1_x2_Rewards',0);
        SetParam(me,'R1_x3_Rewards',0);
        SetParam(me,'nTonePoke',0);
        SetParam(me,'LastFewPokeSide',[]);
        SetParam(me,'LastFewPoke',[]);
        SetParam(me,'Bias',3);
        update_plot;   
        rpbox('initrpsound');
        rpbox('send_matrix', [0 0  0 0  0 0  0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix(NextParam));
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
        rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')},vp_sound{GetParam(me,'VP_Snd_Signal')}},[1 2]+OneChSound_ID,OneChSound_side);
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
            if  Event(i,2)==7 && (Event(i,1)==3)  %H20 Direct Delivery
                ipt=GetParam(me,'InitPort');   %1:Left, 2:Right, 3:Both
                if ipt>3
                    ipt=GetParam(me,'InitPort','user');
                end
                if ipt==1
                    SetParam(me,'L1_x1_Rewards',GetParam(me,'L1_x1_Rewards')+1);
                elseif ipt==2
                    SetParam(me,'R1_x1_Rewards',GetParam(me,'R1_x1_Rewards')+1);
                elseif ipt==3
                    SetParam(me,'L1_x1_Rewards',GetParam(me,'L1_x1_Rewards')+1);
                    SetParam(me,'R1_x1_Rewards',GetParam(me,'R1_x1_Rewards')+1);
                end
                SetParam(me,'L1_H2Os',GetParam(me,'L1_x3_Rewards')*3+GetParam(me,'L1_x2_Rewards')*2+GetParam(me,'L1_x1_Rewards'));
                SetParam(me,'R1_H2Os',GetParam(me,'R1_x3_Rewards')*3+GetParam(me,'R1_x2_Rewards')*2+GetParam(me,'R1_x1_Rewards'));
                SetParam(me,'H2O_Rewards',GetParam(me,'L1_H2Os')+GetParam(me,'R1_H2Os'));
                
            elseif Event(i,2)==7 && ismember(Event(i,1),[26])     %Left Valid poke==>L1_reward
                message(me,'Valid Poke','cyan');
                % if both side is avaiable, more than 5 times in a roll to the same
                % side disables that side. Left=1; Right=2
%                 LastFewPokeSide=[GetParam(me,'LastFewPokeSide') 1];
%                 if length(LastFewPokeSide)>GetParam(me,'Max_Bias')
%                     LastFewPokeSide=LastFewPokeSide(end-GetParam(me,'Max_Bias')+1:end);
%                 end
%                 SetParam(me,'LastFewPokeSide',LastFewPokeSide);

                SetParam(me,'L1_x1_Rewards',GetParam(me,'L1_x1_Rewards')+1);
                LastFewPoke=[GetParam(me,'LastFewPoke') 1];
                if length(LastFewPoke)>GetParam(me,'Max_Bias')
                    LastFewPoke=LastFewPoke(end-GetParam(me,'Max_Bias')+1:end);
                end
                SetParam(me,'LastFewPoke',LastFewPoke);
                SetParam(me,'Current_Bias',sum(cumprod(double(LastFewPoke(end:-1:1)==LastFewPoke(end)))));
                SetParam(me,'L1_H2Os',GetParam(me,'L1_x3_Rewards')*3+GetParam(me,'L1_x2_Rewards')*2+GetParam(me,'L1_x1_Rewards'));
                SetParam(me,'R1_H2Os',GetParam(me,'R1_x3_Rewards')*3+GetParam(me,'R1_x2_Rewards')*2+GetParam(me,'R1_x1_Rewards'));
                SetParam(me,'H2O_Rewards',GetParam(me,'L1_H2Os')+GetParam(me,'R1_H2Os'));
                
            elseif Event(i,2)==7 && ismember(Event(i,1),[31])    %Right Valid poke==> R1 reward
                message(me,'Valid Poke','cyan');
%                 LastFewPokeSide=[GetParam(me,'LastFewPokeSide') 2];
%                 if length(LastFewPokeSide)>GetParam(me,'Max_Bias')
%                     LastFewPokeSide=LastFewPokeSide(end-GetParam(me,'Max_Bias')+1:end);
%                 end
%                 SetParam(me,'LastFewPokeSide',LastFewPokeSide);

                SetParam(me,'R1_x1_Rewards',GetParam(me,'R1_x1_Rewards')+1);
                LastFewPoke=[GetParam(me,'LastFewPoke') 2];
                if length(LastFewPoke)>GetParam(me,'Max_Bias')
                    LastFewPoke=LastFewPoke(end-GetParam(me,'Max_Bias')+1:end);
                end
                SetParam(me,'LastFewPoke',LastFewPoke);
                SetParam(me,'Current_Bias',sum(cumprod(double(LastFewPoke(end:-1:1)==LastFewPoke(end)))));
                SetParam(me,'L1_H2Os',GetParam(me,'L1_x3_Rewards')*3+GetParam(me,'L1_x2_Rewards')*2+GetParam(me,'L1_x1_Rewards'));
                SetParam(me,'R1_H2Os',GetParam(me,'R1_x3_Rewards')*3+GetParam(me,'R1_x2_Rewards')*2+GetParam(me,'R1_x1_Rewards'));
                SetParam(me,'H2O_Rewards',GetParam(me,'L1_H2Os')+GetParam(me,'R1_H2Os'));
                
            elseif  Event(i,2)==7 && (Event(i,1)==24)        %L1_x2_reward
                SetParam(me,'L1_x2_Rewards',GetParam(me,'L1_x2_Rewards')+1);
                SetParam(me,'L1_x1_Rewards',GetParam(me,'L1_x1_Rewards')-1);
            elseif  Event(i,2)==7 && (Event(i,1)==29)        %R1_x2_reward
                SetParam(me,'R1_x2_Rewards',GetParam(me,'R1_x2_Rewards')+1);
                SetParam(me,'R1_x1_Rewards',GetParam(me,'R1_x1_Rewards')-1);
            elseif  Event(i,2)==7 && (Event(i,1)==22)        %L1_x3_reward
                SetParam(me,'L1_x2_Rewards',GetParam(me,'L1_x2_Rewards')-1);
                SetParam(me,'L1_x3_Rewards',GetParam(me,'L1_x3_Rewards')+1);
            elseif  Event(i,2)==7 && (Event(i,1)==27)        %R1_x3_reward
                SetParam(me,'R1_x2_Rewards',GetParam(me,'R1_x2_Rewards')-1);
                SetParam(me,'R1_x3_Rewards',GetParam(me,'R1_x3_Rewards')+1);
            elseif Event(i,1)==33    %time out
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
            SetParamUI(me,'Max_Bias','enable','on');
        else
            SetParamUI(me,'Bias','enable','off');            
            SetParamUI(me,'Max_Bias','enable','off');
        end
        
    case {'directdeliv','tone_start'}
        rpbox('send_matrix',state_transition_matrix(NextParam));
        update_plot;

    case {'InitPort','H2O_VDur'}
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
        rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')}},1+OneChSound_ID,OneChSound_side);
        
    case 'vp_snd_signal'
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
%         ipt=GetParam(me,'InitPort');   %1:Left, 2:Right, 3:Both
%         if ismember(ipt,[2 ])
%             localized_vp_sound=[vp_sound{GetParam(me,'VP_Snd_Signal')}*0;vp_sound{GetParam(me,'VP_Snd_Signal')}];
%         elseif ismember(ipt,[1 ])
%             localized_vp_sound=[vp_sound{GetParam(me,'VP_Snd_Signal')};vp_sound{GetParam(me,'VP_Snd_Signal')}*0];
%         elseif ismember(ipt,[3 ])
%             localized_vp_sound=[vp_sound{GetParam(me,'VP_Snd_Signal')};vp_sound{GetParam(me,'VP_Snd_Signal')}];
%         end
%         rpbox('loadrpsound',{beep{GetParam(me,'Tone_Select')},localized_vp_sound});
        rpbox('loadrpsound',{vp_sound{GetParam(me,'VP_Snd_Signal')}},2+OneChSound_ID,OneChSound_side);
        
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
RealL1Reward = GetParam(me,'l1_x1_rewards')+GetParam(me,'l1_x2_rewards')+GetParam(me,'l1_x3_rewards');
RealR1Reward = GetParam(me,'r1_x1_rewards')+GetParam(me,'r1_x2_rewards')+GetParam(me,'r1_x3_rewards');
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
ipt=GetParam(me,'InitPort');   %1:Left, 2:Right, 3:Both
if ipt==1
    ipt=left1water;
elseif ipt==2
    ipt=right1water;
elseif ipt==3
    ipt=right1water+left1water;
elseif ipt==4 && (floor(RealL1Reward/200)-floor(RealR1Reward/200))>0
    ipt=right1water;
elseif ipt==4 && (floor(RealL1Reward/200)-floor(RealR1Reward/200))<=0
    ipt=left1water;
elseif ipt==5 && (floor(RealL1Reward/100)-floor(RealR1Reward/100))>=0
    ipt=right1water;
elseif ipt==5 && (floor(RealL1Reward/100)-floor(RealR1Reward/100))<0
    ipt=left1water;
elseif ipt==6 && (floor(RealL1Reward/50)-floor(RealR1Reward/50))>0
    ipt=right1water;
elseif ipt==6 && (floor(RealL1Reward/50)-floor(RealR1Reward/50))<=0
    ipt=left1water;
else
    ipt=0;
end
tns=GetParam(me,'Tone_Start');
tns=(tns<=Reward)*~(GetParam(me,'Tone_Select')==1);

tnd=GetParam(me,'ToneDur');
tnd=tnd(GetParam(me,'Tone_Select'));
tmo=GetParam(me,'TimeOut');
if tmo<0.001
    tmo=.001;
end

out=[dd,vpd,rad,ipt,tns,tnd,tmo];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_transition_matrix(varargin)
% varargin={dd,vpd,rad,ipt,tns,tnd,tmo}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
global right1water left1water right1led left1led center1led OneChSound_ID
allled=center1led+left1led+right1led;
c1l=center1led;
Reward = GetParam(me,'Rewards');
RealL1Reward = GetParam(me,'l1_x1_rewards')+GetParam(me,'l1_x2_rewards')+GetParam(me,'l1_x3_rewards');
RealR1Reward = GetParam(me,'r1_x1_rewards')+GetParam(me,'r1_x2_rewards')+GetParam(me,'r1_x3_rewards');
if nargin<2
    dd =varargin{1}(1);
    vpd=varargin{1}(2);
    rad=varargin{1}(3);
    ipt=varargin{1}(4);
    tns=varargin{1}(5)+OneChSound_ID*(varargin{1}(5)>0);
    tnd=varargin{1}(6);
    tmo=varargin{1}(7);    
elseif nargin>6
    dd =varargin{1};
    vpd=varargin{2};
    rad=varargin{3};
    ipt=varargin{4};
    tns=varargin{5}+OneChSound_ID*(varargin{5}>0);
    tnd=varargin{6};
    tmo=varargin{7};    
else
    error('wrong input format ');
    return
end
H2O_port_list=GetParam(me,'H2O_port','list');
wpt=2^H2O_port_list(GetParam(me,'H2O_port'));

wvd=GetParam(me,'H2O_VDur');
vps=2*~(GetParam(me,'VP_Snd_Signal')==1)+OneChSound_ID*~(GetParam(me,'VP_Snd_Signal')==1);

ltd=(tnd-vpd-0.6);  %leftover tone duration
ltd=ltd*(ltd>0);
if ltd < 0.001 % ltd has to be larger than the sampling reate of RPDevice
    ltd=0.001;  % sec
end
och=GetParam(me,'OdorChannel');
och=och(GetParam(me,'Tone_Select'));
odr=och + (2^2)*(och>0);

InitPort=GetParam(me,'InitPort');
if InitPort==1
    t1l=left1led;
elseif InitPort==2
    t1l=right1led;
elseif InitPort==3
    LastFewPoke=GetParam(me,'LastFewPoke');
    if strcmp(GetParamUI(me,'Bias','enable'),'on')
        if length(LastFewPoke)>=GetParam(me,'Max_Bias')
            if sum(abs(diff(LastFewPoke)))==0
                SetParam(me,'Bias',LastFewPoke(end));
            elseif ~sum(ismember(LastFewPoke(end-GetParam(me,'Max_Bias')+2:end),(GetParam(me,'Bias'))))
                SetParam(me,'Bias',3);
            end
        end
    else
        SetParam(me,'Bias',3);
    end
    if GetParam(me,'Bias')==1       % too many left poke
        t1l=right1led;
    elseif GetParam(me,'Bias')==2   % too many right poke
        t1l=left1led;
    else
        t1l=right1led+left1led;
    end
elseif InitPort==4
    InitPort=((floor(RealL1Reward/200)-floor(RealR1Reward/200))>0)+1;
    if (floor(RealL1Reward/200)~=floor(RealR1Reward/200))&& ~rem(RealL1Reward,200)&&~rem(RealR1Reward,200)
        SetParam(me,'Rewards',0);
        SetParam(me,'DirectDeliv',20);
    end
    if InitPort==1
        t1l=left1led*(GetParam(me,'VP_Snd_Signal')==1);
        SetParam(me,'InitPort','user',1);
    elseif InitPort==2
        t1l=right1led*(GetParam(me,'VP_Snd_Signal')==1);
        SetParam(me,'InitPort','user',2);
    end
elseif InitPort==5
    InitPort=((floor(RealL1Reward/100)-floor(RealR1Reward/100))>=0)+1;
    if (floor(RealL1Reward/100)~=floor(RealR1Reward/100))&& ~rem(RealL1Reward,100)&&~rem(RealR1Reward,100)
        SetParam(me,'Rewards',0);
        SetParam(me,'DirectDeliv',10);
    end
    if InitPort==1
        t1l=left1led*(GetParam(me,'VP_Snd_Signal')==1);
        SetParam(me,'InitPort','user',1);
    elseif InitPort==2
        t1l=right1led*(GetParam(me,'VP_Snd_Signal')==1);
        SetParam(me,'InitPort','user',2);
    end
elseif InitPort==6
    InitPort=((floor(RealL1Reward/50)-floor(RealR1Reward/50))>0)+1;
    if (floor(RealL1Reward/50)~=floor(RealR1Reward/50))&& ~rem(RealL1Reward,50)&&~rem(RealR1Reward,50)
        SetParam(me,'Rewards',0);
        SetParam(me,'DirectDeliv',5);
    end
    if InitPort==1
        t1l=left1led*(GetParam(me,'VP_Snd_Signal')==1);
        SetParam(me,'InitPort','user',1);
    elseif InitPort==2
        t1l=right1led*(GetParam(me,'VP_Snd_Signal')==1);
        SetParam(me,'InitPort','user',2);
    end
else
    LED=0;
end

c1l=c1l*(GetParam(me,'VP_LED_Signal')==1);
t1l=t1l*(GetParam(me,'TR_LED_Signal')==1);
L1inS=(InitPort==1|InitPort==3)*1;
R1inS=(InitPort==2|InitPort==3)*1;
state_transition_matrix{1}=[ ...
%  Cin Cout L1in L1out R1in R1out  TimeUp Timer DIO   AO  
    0    0  L1inS  0   R1inS  0     0     180  t1l     0;   % State 0 "Pre-State"
    5    5    1    5     1    5     2     vpd odr+t1l tns;  % State 1 "Init Poke in"
    2    2    2    2     2    2     3    .001   0     vps;  % State 2 "Valid poke sound"
    3    3    3    3     3    3     4     wvd wpt+c1l  0;   % State 3 "Valid Poke ==> Water!!! :)"
   512  512   1    4     1    4     0     rad   0      0;   % State 4 "End trial when the rat finds water within rad"
    5    5    5    5     5    5     0     tmo  allled   0;];% State 5 "TimeOut ==> House Light "

% {'Left1';'Right1';'Both L1&R1'}
PokeInStates=[22 32 22 ;
              32 27 27 ];
if GetParam(me,'Bias')==1       % too many left poke
    PokeInStates(1 ,[3 ])=32;
elseif GetParam(me,'Bias')==2   % too many right poke
    PokeInStates(2 ,[3 ])=32;
end
L1inS=PokeInStates(1,InitPort);
R1inS=PokeInStates(2,InitPort);
rst=GetParam(me,'RewardStepTime');

state_transition_matrix{2}=[ ...
%  Cin Cout L1in  L1out R1in  R1out TimeUp        Timer DIO         AO  
   34    0    1     1    12    12     0           180  t1l            0;  % State  0 "Pre-State"
   
    1    1    1    32     1    32     2           vpd  odr+t1l        0;  % State 1 "Tone On"
L1inS+4  2    2     8     2     2     3           rst  odr          tns;  % State 2 "pre- Init Poke out 0~300ms after VPD"
L1inS+2  3    3     9     3     3     4+(ltd==0)  rst  odr            0;  % State 3 "pre- Init Poke out 300~600ms after VPD"
 L1inS   4    4    10     4     4     5           ltd   0             0;  % State 4 "pre- Init Poke out >600ms w/ left over sound"
 L1inS   5    5     5     5     5     0           rad  c1l          vps;  % State 5 "Reward Avaiable Dur (poke dur >400ms after VPD)"
L1inS+2  6    6     6     6     6     0           rad  c1l          vps;  % State 6 "Reward Avaiable Dur (poke dur 200~400ms after VPD)"
L1inS+4  7    7     7     7     7     0           rad  c1l          vps;  % State 7 "Reward Avaiable Dur (poke dur 0~200ms after VPD)"
    8    8    8     8     8     8     7         0.001   0          -tns;  % state 8 turn off sound ==>go to "Reward Avaiable Dur"
    9    9    9     9     9     9     6         0.001   0          -tns;  % state 9 turn off sound ==>go to "Reward Avaiable Dur"
   10   10   10    10    10    10     5         0.001   0          -tns;  % state 10 turn off sound ==>go to "Reward Avaiable Dur"   
   
   11   33   11    33    11    33    12         0.001  t1l            0;  % State 11 "Init Poke in, before tone on"
   12   12   12    32    12    32    13           vpd  odr+t1l        0;  % State 12 "Tone On"
R1inS+4 13   13    13    13    19    14           rst  odr          tns;  % State 13 "pre- Init Poke out 0~300ms after VPD"
R1inS+2 14   14    14    14    20    15+(ltd==0)  rst  odr            0;  % State 14 "pre- Init Poke out 300~600ms after VPD"
 R1inS  15   15    15    15    21    16           ltd   0             0;  % State 15 "pre- Init Poke out >600ms w/ left over sound"
 R1inS  16   16    16    16    16     0           rad  c1l          vps;  % State 16 "Reward Avaiable Dur (poke dur >400ms after VPD)"
R1inS+2 17   17    17    17    17     0           rad  c1l          vps;  % State 17 "Reward Avaiable Dur (poke dur 200~400ms after VPD)"
R1inS+4 18   18    18    18    18     0           rad  c1l          vps;  % State 18 "Reward Avaiable Dur (poke dur 0~200ms after VPD)"
   19   19   19    19    19    19    18         0.001   0          -tns;  % state 19 turn off sound ==>go to "Reward Avaiable Dur"
   20   20   20    20    20    20    17         0.001   0          -tns;  % state 20 turn off sound ==>go to "Reward Avaiable Dur"
   21   21   21    21    21    21    16         0.001   0          -tns;  % state 21 turn off sound ==>go to "Reward Avaiable Dur"   
   22   22   22    22    22    22    23           wvd  wpt            0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23   23    23    23    23    24           0.1   0             0;  % State 23 "water valve interval"   
   24   24   24    24    24    24    25           wvd  wpt            0;  % State 24 "Valid Poke ==> Water!!! :)"
   25   25   25    25    25    25    26           0.1   0             0;  % State 25 "water valve interval"   
   26   26   26    26    26    26   512           wvd  wpt            0;  % State 26 "Valid Poke ==> Water!!! :)"
   
   27   27   27    27    27    27    28           wvd   wpt           0;  % State 27 "Valid Poke ==> Water!!! :)"
   28   28   28    28    28    28    29           0.1   0             0;  % State 28 "water valve interval"
   29   29   29    29    29    29    30           wvd   wpt           0;  % State 29 "Valid Poke ==> Water!!! :)"
   30   30   30    30    30    30    31           0.1   0             0;  % State 30 "water valve interval"
   31   31   31    31    31    31   512           wvd   wpt           0;  % State 31 "Valid Poke ==> Water!!! :)"

   32   32   32    32    32    32    33         0.001   0          -tns;  % State 32 turn off sound ==>go to "TimeOut"
   33   33   33    33    33    33     0           tmo   allled        0;  % state 33 "TimeOut ==> House Light "
   34   34   34    34    34    34     0         0.001   0             0;];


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
if dd>length(RewardAvailDur)
    plot(1:dd,RewardAvailDur([1:end end*ones(1,dd-length(RewardAvailDur))]),'.c')   % direct delivery: cyan
else
    plot(1:dd,RewardAvailDur(1:dd),'.c')   % direct delivery: cyan
end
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
    if dd>length(RewardAvailDur)
        plot(1:dd,RewardAvailDur([1:end end*ones(1,dd-length(RewardAvailDur))]),'.c')   % direct delivery: cyan
    else
        plot(1:dd,RewardAvailDur(1:dd),'.c')   % direct delivery: cyan
    end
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
    ValidTonePokeDur(ceil(tr/6)+1:ceil(tr/3)*2) = 0.01;
    ValidTonePokeDur(ceil(tr/3)*2+1 : tr) = 0.05;
    ValidTonePokeDur(tr)=0.1;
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
    ValidTonePokeDur(ceil(tr/6)*3+1:tr) = 0.15;
    ValidTonePokeDur(tr)=0.2;
    % The rat has to go to the water port in 'RewardAvailDur' after he get out of the Tone port.
    % 'RewardAvailDur' is progressively decreased
    RewardAvailDur(1:ceil(tr/3))  = 10;
    RewardAvailDur(ceil(tr/3)+1:ceil(tr/3)*2) = 8;
    RewardAvailDur(ceil(tr/3)*2+1:tr) = 5;
    
case 3
    ValidTonePokeDur(1:ceil(tr/6))  = 0.05;
    ValidTonePokeDur(ceil(tr/6)+1:ceil(tr/6)*2) = 0.1;
    ValidTonePokeDur(ceil(tr/6)*2+1:ceil(tr/6)*3) = 0.15;
    ValidTonePokeDur(ceil(tr/6)*3+1:tr) = 0.2;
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

