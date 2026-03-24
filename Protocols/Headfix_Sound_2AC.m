function out = Headfix_Sound_2AC(varargin)

global exper fake_rp_box inputevents output_routing OneChSound_ID OneChSound_side vp_sound tones loaded_sound
global right1led left1led right1water left1water

if nargin > 0
    action = lower(varargin{1});
else
    action = lower(get(gcbo,'tag'));
end
warning off 'MATLAB:divideByZero'

out=1;
switch action

    case 'restore_event'
        if nargin >1
            out=restore_event(varargin{2});
        else
            out=restore_event;
        end

    case 'init'
        ModuleNeeds(me,{'rpbox'});
        SetParamUI('rpbox','runrpx','enable','off');
        SetParam(me,'priority','value',GetParam('rpbox','priority')+1);
        fig = ModuleFigure(me,'visible','off');

        hs = 100;
        h = 5;
        vs = 20;
        n = 0;

Freq  ={ 50 [4000 32000] [2000 16000] [1000 8000] [8000 1000] [16000 2000] [32000 4000] [8000 8000 32000] [8000 8000 2000] -1  NaN};  %Hz
TnTime={  0 [0 500]      [0 500]      [0 500]     [0 500]     [0 500]      [0 500]      [0 400 900]       [0 400 900]      0   NaN};  %Hz
Dur   =[ 10  500          500         500         500         500          500           900               900             1000  1];  %msec
SPL   =[-20   50          50          50           50          50           50            50                50              45  70];  %Max=70dB SPL
        SndStr={'silence','8~64k upsweep 50dB 500ms','4~32k upsweep 50dB 500ms','2~16k upsweep 50dB 500ms',...
            '8~1k downsweep 50dB 500ms','16~2k downsweep 50dB 500ms','32~4k downsweep 50dB 500ms','8~8~64k upsweep 50dB 900ms',...
            '8~8~1k downsweep 50dB 900ms','wn 25dB atn 1Sec','Wav file'};
        InitParam(me,'ToneFreq','value',Freq);
        InitParam(me,'ToneStepTime','value',TnTime);
        InitParam(me,'ToneDur','value',Dur/1000);
        InitParam(me,'ToneSPL','value',SPL);

        param_string={'Stimulus Name','Dout Channel','left reward ratio','right reward ratio','Sound ID','stimulus duration','stimulus probability','stimulus name'};
 StimParam={'L', '0',  '1',  '0',  '1',  '0','0.5','L_Sound_1';...
            'R', '0',  '0',  '1',  '4',  '0','0.5','R_Sound_6';...
            'L', '0',  '1',  '0',  '2',  '0',  '0','L_Sound_2';...
            'R', '0',  '0',  '1',  '5',  '0',  '0','R_Sound_5';...
            'A', '6',  '1',  '0',  '0','0.1',  '0','IDS_A';...
            'B', '7',  '0',  '1',  '0','0.1',  '0','IDS_B';...
            'C', '8',  '1',  '0',  '0','0.1',  '0','IDS_C';...
            'D', '9',  '0',  '1',  '0','0.1',  '0','IDS_D';...
            'A', '6',  '0',  '1',  '0','0.1',  '0','IDR_A';...
            'B', '7',  '1',  '0',  '0','0.1',  '0','IDR_B';...
            'C', '8',  '0',  '1',  '0','0.1',  '0','IDR_C';...
            'D', '9',  '1',  '0',  '0','0.1',  '0','IDR_D';};
        InitParam(me,'StimParam','value',StimParam,'user',param_string);
        Str        = StimParam(:,strcmp(param_string,'stimulus name'))';

        JntGrp={[ 1  3 5;   % For ploting joint performance in the same column, ie, mean of tone 1 and 10 is ploted in a group.
            2  4 6],[ 9;10 ] };    % Additional group lists can be added in the cell array.

        JntGrpXTitle={'IDS_AB' 'IDS_CD' 'IDS_EF' 'IDR_CD'};
        ScriptList={'none','RwdSize0-3'};
        InitParam(me,'update_plot_flag','value',0);
        InitParam(me,'new_trial_flag','value',0);
        InitParam(me,'n_LR_switch','value',0);
        InitParam(me,'Hit_Streak','value',0);
        InitParam(me,'MaxTrial','value',2901);

        n=n+.3;
        InitParam(me,'BlockLength','ui','edit','value',50,'pos',[h n*vs hs*.21 vs]);
        SetParamUI(me,'BlockLength','label','Block+-','labelpos',[0 0 hs*.2 0]);
        InitParam(me,'BlockLength_jitter','ui','edit','value',0,'pos',[h+hs*0.71 n*vs hs*.21 vs]);
        SetParamUI(me,'BlockLength_jitter','label','length','labelpos',[0 0 hs*.12 0]);
        InitParam(me,'L_H2O_port','ui','popupmenu','list',[0 2 4],'value',2,'pref',1,'pos',[h+hs*1.37 n*vs hs*.32 vs]);
        SetParamUI(me,'L_H2O_port','label','L-H2O Port-R','labelpos',[0 0 hs*.4 0],'labelbackground',[0 1 1]);
        InitParam(me,'R_H2O_port','ui','popupmenu','list',[0 2 4],'value',3,'pref',1,'pos',[h+hs*2.54 n*vs hs*.32 vs]);
        SetParamUI(me,'R_H2O_port','label','','labelpos',[0 0 hs*-.3 0]);
        InitParam(me,'Use_Hit_Streak','ui','checkbox','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.9 vs]);
        SetParamUI(me,'Use_Hit_Streak','label','','string','Use_HitStreak','labelpos',[-10 0 -hs*.89 0]);
        InitParam(me,'Hit_Streak_3x_H2O','ui','checkbox','value',0,'pref',0,'pos',[h+hs*3.87 n*vs hs*.58 vs]);
        SetParamUI(me,'Hit_Streak_3x_H2O','label','','string','3x_H2O','labelpos',[-10 0 -hs*.57 0]);
        InitParam(me,'Sound8','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound8','label','Sound 8','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'DirectDeliveredH2O','ui','disp','value',0,'pref',0,'pos',[h+hs*6.73 n*vs hs*.42 vs]);
        SetParamUI(me,'DirectDeliveredH2O','label','Un-Earned dd H2O','BackgroundColor',[0 1 1],'labelbackground',[0 1 1],'labelpos',[-5 0 hs*.69 0]);

        n=n+1;
        InitParam(me,'TotalScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'TotalScore','label','Total Score','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'lWaterValveDur','ui','edit','value',.082,'pos',[h+hs*1.37 n*vs hs*.32 vs]);
        SetParamUI(me,'lWaterValveDur','label','LwaterV_Dur','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'rWaterValveDur','ui','edit','value',.076,'pos',[h+hs*2.54 n*vs hs*.32 vs]);
        SetParamUI(me,'rWaterValveDur','label','RwaterV_Dur','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'SameSideLimit','ui','edit','value',3,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'SameSideLimit','label','SameSideLimit','labelpos',[0 0 hs*.5 0]);
        InitParam(me,'Sound7','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound7','label','Sound 7','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'DirectDelivery','ui','edit','value',0,'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'DirectDelivery','label','Direct Delivery Trials','BackgroundColor',[.8 1 1],'labelbackground',[.8 1 1],'labelpos',[0 0 hs*.75 0]);
        InitParam(me,'GracePokeOutTime','ui','edit','value',150,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'GracePokeOutTime','label','Grace PO time (ms)','labelpos',[0 0 hs*.74 0]);

        n=n+1;
        InitParam(me,'RecentScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'RecentScore','label','Recent Score =>','labelpos',[-5 0 hs*.48 0],'BackgroundColor',[1 1 1],'labelbackground',[1 1 1]);
        InitParam(me,'rLeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'rLeftScore','label','rLeftScore','labelpos',[-5 0 hs*.26 0],'BackgroundColor',[1 1 1],'labelbackground',[1 1 1]);
        InitParam(me,'rRightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'rRightScore','label','rRightScore','labelpos',[-5 0 hs*.26 0],'BackgroundColor',[1 1 1],'labelbackground',[1 1 1]);
        InitParam(me,'RecentHistory','ui','edit','value',20,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'RecentHistory','label','Recent History','labelpos',[0 0 hs*.44 0],'BackgroundColor',[1 1 1],'labelbackground',[1 1 1]);
        InitParam(me,'Sound6','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound6','label','Sound 6','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'RewardDelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*6.73 n*vs hs*.42 vs]);
        SetParamUI(me,'RewardDelaySchedule','label','Reward Delay (ms)','BackgroundColor',[.8 1 1],'labelbackground',[.8 1 1],'labelpos',[-5 0 hs*.69 0]);
        InitParam(me,'ITI','ui','disp','value',5,'pref',0,'user',[],'pos',[h+hs*8.35 n*vs hs*.31 vs]);
        SetParamUI(me,'ITI','label','ITI (sec)','labelpos',[-6 0 hs*.4 0]);

        n=n+1;
        InitParam(me,'ValidScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'ValidScore','label','Valid Score','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftScore','label','Left Score','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightScore','label','Right Score','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'WaterAvailDur','ui','edit','value',3,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'WaterAvailDur','label','WaterAvailDur(s)','labelpos',[0 0 hs*.47 0]);
        InitParam(me,'Sound5','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound5','label','Sound 5','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'maxRewardDelay','ui','edit','value',1500,'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'maxRewardDelay','label','maxRewardDelay(ms)','BackgroundColor',[.8 1 1],'labelbackground',[.8 1 1],'labelpos',[0 0 hs*.75 0]);
        InitParam(me,'maxITI','ui','edit','value',10,'trial',[],'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'maxITI','label','max ITI (sec)','labelpos',[0 0 hs*.74 0]);

        n=n+1;
        InitParam(me,'CountedTrial','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'CountedTrial','label','Counted Trial','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftMiss','label','Left Miss','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightMiss','label','Right Miss','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'WaitLickDur','ui','edit','value',0.05,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'WaitLickDur','label','Wait Lick Dur(s)','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'Sound4','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound4','label','Sound 4','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'minRewardDelay','ui','edit','value',50,'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'minRewardDelay','label','minRewardDelay (ms)','BackgroundColor',[.8 1 1],'labelbackground',[.8 1 1],'labelpos',[0 0 hs*.75 0]);
        InitParam(me,'minITI','ui','edit','value',5,'trial',[],'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'minITI','label','min ITI (sec)','labelpos',[0 0 hs*.74 0]);

        n=n+1;
        InitParam(me,'Time_limit','ui','edit','value',60,'range',[.5 inf],'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'Time_limit','label','Stop @ Time(min)','background',[1 .7 .7],'labelbackground',[1 .7 .7],'labelpos',[-3 0 hs*.48 0]);
        InitParam(me,'LeftFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftFalse','label','Left False','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightFalse','label','Right False','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'NoLickDur','ui','edit','value',1,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'NoLickDur','label','No Lick Dur(s)','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'Sound3','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound3','label','Sound 3','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'UseMinRewardDelay','ui','checkbox','value',0,'pref',0,'pos',[h+hs*6.73 n*vs hs*1.57 vs]);
        SetParamUI(me,'UseMinRewardDelay','label','','string','RwdDelay=minRewardDelay','BackgroundColor',[.8 1 1]);
        InitParam(me,'UseMinITI','ui','checkbox','value',0,'pref',0,'pos',[h+hs*8.35 n*vs hs*.9 vs]);
        SetParamUI(me,'UseMinITI','label','','string','ITI = min ITI');

        n=n+1;
        InitParam(me,'Trial_limit','ui','edit','value',500,'range',[.5 inf],'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'Trial_limit','label','Stop @ trial #','background',[1 .7 .7],'labelbackground',[1 .7 .7],'labelpos',[-3 0 hs*.48 0]);
        InitParam(me,'LeftHit','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftHit','label','Left Hit','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightHit','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightHit','label','Right Hit','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'IRI','ui','edit','value',0.1,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'IRI','label','InterReward-I (s)','labelpos',[0 0 hs*.47 0]);
        InitParam(me,'Sound2','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound2','label','Sound 2','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'TimeOut','ui','edit','value',4,'pos',[h+hs*6.73 n*vs hs*.35 vs]);
        SetParamUI(me,'TimeOut','label','Timeout(s)','BackgroundColor',[1 1 .5],'labelbackground',[1 1 .5],'labelpos',[0 0 hs*.4 0]);
        InitParam(me,'UseTimeOutLED','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.79 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'UseTimeOutLED','label','','string','Timeout LED','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*1.19 0]);
        InitParam(me,'Miss_TimeOutLED','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*8.65 (n+0.05)*vs hs*.425 vs]);
        SetParamUI(me,'Miss_TimeOutLED','label','','string','miss','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.415 0]);
        InitParam(me,'False_TimeOutLED','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*9.06 (n+0.05)*vs hs*.45 vs]);
        SetParamUI(me,'False_TimeOutLED','label','','string','false','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.44 0]);

        n=n+1;
        InitParam(me,'H2O_limit','ui','edit','value',600,'range',[.5 inf],'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'H2O_limit','label','Stop @ H2O (uL)','background',[1 .7 .7],'labelbackground',[1 .7 .7],'labelpos',[-3 0 hs*.48 0]);
        InitParam(me,'leftH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'leftH2OReward','label','l_H2O','background',[0 1 1],'labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'DeliverLeftH2O','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.12 n*vs hs*.3 vs]);
        SetParamUI(me,'DeliverLeftH2O','String','0','label','','background',[0 .5 1],'labelpos',[-10 0 -hs*.29 0]);
        InitParam(me,'rightH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'rightH2OReward','label','r_H2O','background',[0 1 1],'labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'DeliverRightH2O','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*3.28 n*vs hs*.3 vs]);
        SetParamUI(me,'DeliverRightH2O','String','0','label','','background',[0 .5 1],'labelpos',[-10 0 -hs*.29 0]);
        InitParam(me,'DefaultRewardSize','ui','popupmenu','list',[1 2 3],'value',2,'pref',1,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'DefaultRewardSize','label','DefaultRwd Size','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'Sound1','ui','popupmenu','list',SndStr,'value',1,'user',1,'pos',[h+hs*5.13 n*vs hs*.9 vs]);
        SetParamUI(me,'Sound1','label','Sound 1','BackgroundColor',[.8 1 .8],'labelbackground',[.8 1 .8],'labelpos',[0 -vs*.15 -hs*.4 0]);
        InitParam(me,'AdaptiveTimeOut','ui','checkbox','value',0,'pref',0,'pos',[h+hs*6.73 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'AdaptiveTimeOut','label','','string','Adaptive Timeout','BackgroundColor',[1 1 .5]);
        InitParam(me,'UseShortTimeOut','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.79 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'UseShortTimeOut','label','','string','Short Timeout','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*1.19 0]);
        InitParam(me,'Miss_ShortTimeOut','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*8.65 (n+0.05)*vs hs*.425 vs]);
        SetParamUI(me,'Miss_ShortTimeOut','label','','string','miss','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.415 0]);
        InitParam(me,'False_ShortTimeOut','ui','radiobutton','value',0,'pref',0,'pos',[h+hs*9.06 (n+0.05)*vs hs*.45 vs]);
        SetParamUI(me,'False_ShortTimeOut','label','','string','false','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.44 0]);

        n=n+1.2;
        InitParam(me,'datapath','value',[fileparts(fileparts(which(me))) filesep 'data']);
        InitParam(me,'LoadMouseSetting','ui','popupmenu','list',Load_Seting_Strs,'value',1,'user',1,'pref',0,'pos',[h n*vs hs*.9 vs]);
        SetParamUI(me,'LoadMouseSetting','label',' load mouse setting','labelpos',[-10 0 hs*.21 0]);
        InitParam(me,'SaveMouseSetting','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*1.86 n*vs hs*.7 vs]);
        SetParamUI(me,'SaveMouseSetting','String','save setting','label','','background',[1 .5 1],'labelpos',[-10 0 -hs*.69 0]);
        InitParam(me,'Script','ui','popupmenu','list',ScriptList,'value',1,'pos',[h+hs*2.63 n*vs hs*1.22 vs]);
        SetParamUI(me,'Script','label',' Run custom Script','labelpos',[-10 0 -hs*.25 0]);
        InitParam(me,'Miss_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*4.87 n*vs hs*.425 vs]);
        SetParamUI(me,'Miss_Correction','label','','string','miss');
        InitParam(me,'False_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*5.3 n*vs hs*.45 vs]);
        SetParamUI(me,'False_Correction','label','','string','false');
        InitParam(me,'Abort_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*5.75 n*vs hs*1.4 vs]);
        SetParamUI(me,'Abort_Correction','label','','string','abort Correction in next','labelpos',[-10 0 -hs*1 0]);
        InitParam(me,'CorrectionTrial','ui','edit','value',5,'pref',0,'range',[1 10],'pos',[h+hs*7.03 n*vs hs*.25 vs]);
        SetParamUI(me,'CorrectionTrial','label','trials','labelpos',[-5 -2 0 0]);
        InitParam(me,'ClearScore','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.65 n*vs hs*1.4 vs]);
        SetParamUI(me,'ClearScore','label','','string','Clear Score when Reset','labelpos',[-10 0 -hs*1.39 0]);

        n=n+1.2;
        % message box
        uicontrol(fig,'tag','message','style','edit','enable','inact','horiz','left','pos',[h n*vs hs*2.5 vs]);
        InitParam(me,'ChangeSchedule','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*4.5 n*vs hs*.75 vs]);
        SetParamUI(me,'ChangeSchedule','label','','string','New Schedule','BackgroundColor',[1 1 0],'labelpos',[-10 0 -hs*.74 0]);
        InitParam(me,'StimEditGUI','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5.6 n*vs hs*.75 vs]);
        SetParamUI(me,'StimEditGUI','label','','string','Edit Stimuli','BackgroundColor',[0 1 0],'labelpos',[-10 0 -hs*.74 0]);
        InitParam(me,'plotRealITI','ui','checkbox','value',1,'pref',0,'pos',[h+hs*6.75 n*vs hs*0.81 vs]);
        SetParamUI(me,'plotRealITI','label','','string','Plot_real_ITI','background',[.5 1 .5],'labelpos',[-10 0 -hs*0.8 0]);
        InitParam(me,'PlotRecentPerformance','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.8 n*vs hs*1.7 vs]);
        SetParamUI(me,'PlotRecentPerformance','label','','string','Plot only recent Performance','background',[1 1 1],'labelpos',[-10 0 -hs*1.56 0]);

        n=n+1.2;
        InitParam(me,'Stim_Disp','ui','disp','user',Str,'value',Str{1},'pref',0,'pos',[h n*vs hs*1.25 vs]);
        SetParamUI(me,'Stim_Disp','label','','HorizontalAlignment','Left','labelpos',[-10 0 -hs*1.24 0]);
        InitParam(me,'PlotAxes_Back','value',0,'user',0);
        InitParam(me,'PlotAxes_Forward','value',0,'user',0);
        InitParam(me,'SetPlotAxes_Back2Start','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.3 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back2Start','label','','string','|<<','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Back','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back','label','','string','<','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_ShiftBack','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*2.4 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_ShiftBack','label','','string','>|','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Default','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*6 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Default','label','','string','< reset >','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_ShiftForward','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*7.9 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_ShiftForward','label','','string','|<','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Forward','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*8.5 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward','label','','string','>','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Forward2End','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*9 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward2End','label','','string','>>|','labelpos',[-10 0 -hs*.49 0]);

        InitParam(me,'Trial_Events','value',[],'trial',[]);

        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        InitParam(me,'OdorChannel','value',BlankSchedule);
        InitParam(me,'OdorName','value',BlankSchedule);
        InitParam(me,'Schedule','value',BlankSchedule);
        InitParam(me,'Port_Side','value',BlankSchedule);
        InitParam(me,'Cue_Port_Side','value',BlankSchedule);
        InitParam(me,'Result','value',BlankSchedule);
        InitParam(me,'JntGroup','value',JntGrp);
        InitParam(me,'JntGrpXTitle','value',JntGrpXTitle);
        InitParam(me,'WPort_in2LastOut','value',BlankSchedule,'user',0);
        InitParam(me,'WPort_in2_2ndLastOut','value',BlankSchedule);
        SetParam(me,'DirectDelivery','user',BlankSchedule);
        SetParam(me,'RewardDelaySchedule','user',BlankSchedule);
        SetParam(me,'ITI','user',BlankSchedule);

        %         vp_sound=InitVP_Sound;
        tones=InitTones;
        reload_sounds;

        RP = rpbox('getstatemachine');
        RPbox('pause');
        RP = SetInputEvents(RP, [inputevents{GetParam('RPBox','port_number')}(1:6) 0 ], 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        RP = SetOutputRouting(RP, [output_routing(1:2);struct('type', 'sched_wave', 'data', '')]);
        output_routing=GetOutputRouting(RP);
        %SetScheduledWaves(machine, [trig_id(2^id for use) wave_in_col wave_out_col(-1:none) dioline(-1:none) sound_trig(-1:none) pre on refrac])
        %         RP = SetScheduledWaves(RP,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        RP = SetStateMatrix(RP, [0 0 0 0 0 0 0 0 180 0 0 0]);
        RP = rpbox('setstatemachine', RP);
        eval([me '(''changeschedule'');']);
        eval([me '(''script'');']);
        RPbox('forcestate',42);
        figure_property=get(fig);
        if isfield(figure_property,'PaperPositionMode')
            set(fig,'PaperPositionMode','auto');
        end
        set(fig,'pos',[140 100 hs*9.8 (n+28)*vs],'visible','on');
        update_plot;
        SetParamUI('rpbox','runrpx','enable','on');

    case 'trialend'

    case 'stimeditgui'
        StimEditGUI;

    case 'setstimparams'
        StimParam=SetStimParams;
        eval([me '(''changeschedule'');']);
        param_string=GetParam(me,'StimParam','user');
        Str        = StimParam(:,strcmp(param_string,'stimulus name'))';
        SetParam(me,'Stim_Disp','user',Str);
        figure(findobj('Type','figure','Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me));

    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        if Getparam(me,'ClearScore')
            clear_score;
        end
        SetParam(me,'Trial_Events','value',[],'trial',[]);
        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        SetParam(me,'ITI','trial',[]);
        SetParam(me,'WPort_in2LastOut','user',0);
        SetParam(me,'WPort_in2LastOut','user2',0);
        SetParam(me,'WPort_in2LastOut','value',BlankSchedule);
        SetParam(me,'Schedule','value',BlankSchedule);
        SetParam(me,'RewardDelaySchedule','user',BlankSchedule);
        SetParam(me,'DirectDelivery','user',BlankSchedule);
        SetParam(me,'ITI','user',BlankSchedule);
        SetParam(me,'OdorChannel','value',BlankSchedule);
        SetParam(me,'OdorName','value',BlankSchedule);
        SetParam(me,'Port_Side','value',BlankSchedule);
        SetParam(me,'Cue_Port_Side','value',BlankSchedule);
        SetParam(me,'Result','value',BlankSchedule);
        %         SetParam(me,'OdorPokeDur','value',BlankSchedule);
        %         SetParam(me,'nTonePoke','value',BlankSchedule);
        SetParam(me,'Hit_Streak',0);
        SetParam(me,'n_LR_switch',0);
        SetParamUI(me,'DeliverLeftH2O','String','0');
        SetParamUI(me,'DeliverRightH2O','String','0');
        RP = rpbox('getstatemachine');
        RP = SetInputEvents(RP, [inputevents{GetParam('RPBox','port_number')}(1:6) 0 ], 'ai'); %'0' for virtual inputs (sched wave inputs)
        inputevents{GetParam('RPBox','port_number')}=GetInputEvents(RP);
        RP = SetOutputRouting(RP, [output_routing(1:2);struct('type', 'sched_wave', 'data', '')]);
        output_routing=[output_routing(1:2);struct('type', 'sched_wave', 'data', '')];
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) sound_trig(-1:none) pre on refrac])
        %         RP = SetScheduledWaves(RP,[0 6 -1 5 0 1 1 0.00]);  %sched_wave for fixed trial length
        RP = SetStateMatrix(RP, [0 0 0 0 0 0 0 0 180 0 0 0]);
        eval([me '(''changeschedule'');']);
        eval([me '(''script'');']);
        reload_sounds;
        Message('control','');

    case {'lwatervalvedur' 'rwatervalvedur'}
        RP = rpbox('getstatemachine');
        [state_matrix rdd o_dur s_dur]=state_transition_matrix;
        RP = SetScheduledWaves(RP,[0 6  -1 -1 0    rdd .01 .01;
            1 6  -1 -1 0  o_dur .01 .01;    %sched_wave for fixed odor stimulus duration
            2 6  -1 -1 0  s_dur .01 .01]);  %sched_wave for fixed sound stimulus duration
        RP = rpbox('setstatemachine', RP);
        RPbox('send_matrix',state_matrix);

    case {'init_schedule','changeschedule'}
        change_schedule;
        if ~getparam('rpbox','run')
            RP = rpbox('getstatemachine');
            [state_matrix rdd o_dur s_dur]=state_transition_matrix;
            RP = SetScheduledWaves(RP,[0 6  -1 -1 0    rdd .01 .01;
                1 6  -1 -1 0  o_dur .01 .01;    %sched_wave for fixed odor stimulus duration
                2 6  -1 -1 0  s_dur .01 .01]);  %sched_wave for fixed sound stimulus duration
            RP = rpbox('setstatemachine', RP);
            RPbox('send_matrix',state_matrix);
        end
        update_plot;

    case 'setplotaxes_back2start'
        SetParam(me,'PlotAxes_Back',GetParam(me,'CountedTrial'));
        update_plot;
    case 'setplotaxes_back'
        SetParam(me,'PlotAxes_Back',min(GetParam(me,'PlotAxes_Back')+50,GetParam(me,'CountedTrial')));
        update_plot;
    case 'setplotaxes_shiftback'
        SetParam(me,'PlotAxes_Back',max(GetParam(me,'PlotAxes_Back')-50,-GetParam(me,'PlotAxes_Forward')));
        update_plot;
    case 'setplotaxes_default'
        SetParam(me,'PlotAxes_Back',0);
        SetParam(me,'PlotAxes_Forward',0);
        update_plot;
    case 'setplotaxes_forward'
        SetParam(me,'PlotAxes_Forward',GetParam(me,'PlotAxes_Forward')+50);
        update_plot;
    case 'setplotaxes_shiftforward'
        SetParam(me,'PlotAxes_Forward',max(-GetParam(me,'PlotAxes_Back'),GetParam(me,'PlotAxes_Forward')-50));
        update_plot;
    case 'setplotaxes_forward2end'
        SetParam(me,'PlotAxes_Forward',GetParam(me,'MaxTrial')-GetParam(me,'CountedTrial'));
        update_plot;

    case 'update'
        update_event;
        if Getparam(me,'update_plot_flag')
            update_plot;
            Setparam(me,'update_plot_flag',0);
        end

    case 'state512'
        update_event;
        CountedTrial    =GetParam(me,'CountedTrial')+1;
        if ExistParam(me,'new_trial_flag');
            SetParam(me,'new_trial_flag','value',1);
        else
            InitParam(me,'new_trial_flag','value',1);
        end
        Result          =GetParam(me,'Result');
        New_Events      =GetParam(me,'Trial_Events','value');
        Trial_Events    =GetParam(me,'Trial_Events','trial');
        RightHit=GetParam(me,'RightHit');
        LeftHit=GetParam(me,'LeftHit');
        %         RightAbort=GetParam(me,'RightAbort');
        %         LeftAbort=GetParam(me,'LeftAbort');
        RightMiss=GetParam(me,'RightMiss');
        LeftMiss=GetParam(me,'LeftMiss');
        RightFalse=GetParam(me,'RightFalse');
        LeftFalse=GetParam(me,'LeftFalse');
        Port_Side       =GetParam(me,'Port_Side');
        Cue_Port_Side   =GetParam(me,'Cue_Port_Side');
        pts             =Port_Side(CountedTrial);         % water port_side 1:Right, 2:Left, 3:Both
        if CountedTrial>6
            Hit_Streak=(floor(Result(CountedTrial:-1:CountedTrial-5))==1)*1;
            if prod(Hit_Streak(1:6))
                SetParam(me,'Hit_Streak',6);
            elseif prod(Hit_Streak(1:5))
                SetParam(me,'Hit_Streak',5);
            elseif prod(Hit_Streak(1:4))
                SetParam(me,'Hit_Streak',4);
            elseif prod(Hit_Streak(1:3))
                SetParam(me,'Hit_Streak',3);
            elseif prod(Hit_Streak(1:2))
                SetParam(me,'Hit_Streak',2);
            elseif Hit_Streak(1)
                SetParam(me,'Hit_Streak',1);
            else
                SetParam(me,'Hit_Streak',0);
            end
        end

        SetParam(me,'TotalScore',str2double(sprintf('%0.4g',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse))));
        SetParam(me,'ValidScore',str2double(sprintf('%0.4g',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse))));
        SetParam(me,'RightScore',str2double(sprintf('%0.4g',RightHit/(RightHit+RightMiss+LeftFalse))));
        SetParam(me,'LeftScore',str2double(sprintf('%0.4g',LeftHit/(LeftHit+LeftMiss+RightFalse))));

        RcntHis=GetParam(me,'RecentHistory');
        rcnt_trial=max(1,CountedTrial-RcntHis):CountedTrial;
        rRightHit   =size(find(floor(Result(rcnt_trial))==1 & Port_Side(rcnt_trial)==1),2);
        rLeftHit    =size(find(floor(Result(rcnt_trial))==1 & Port_Side(rcnt_trial)==2),2);
        rRightScore =rRightHit/size(find(Port_Side(rcnt_trial)==1),2);
        rLeftScore  =rLeftHit/size(find(Port_Side(rcnt_trial)==2),2);
        SetParam(me,'rRightScore',sprintf('%0.4g',rRightScore));
        SetParam(me,'rLeftScore',sprintf('%0.4g',rLeftScore));
        SetParam(me,'RecentScore',sprintf('%0.4g',(rRightHit+ rLeftHit)/length(rcnt_trial)));

        eval([me '(''script'');']);
        SetParam(me,'CountedTrial',CountedTrial);
        SetParam(me,'Trial_Events','trial',[Trial_Events {New_Events} ]);
        SetParam(me,'Trial_Events','value',[]);

        Schedule=GetParam(me,'Schedule');
        OdorChannel = GetParam(me,'OdorChannel');
        OdorName = GetParam(me,'OdorName');
        %         VP_LED = GetParam(me,'VP_LED');
        StimParam=Getparam(me,'Stimparam');
        param_string=GetParam(me,'StimParam','user');
        Str= StimParam(Schedule(CountedTrial),strcmp(param_string,'stimulus name'));
        if isempty(strfind(Str{1},'no_correction'))&&((GetParam(me,'False_Correction')&& Result(CountedTrial)==2)||(GetParam(me,'Miss_Correction')&& Result(CountedTrial)==3))
            Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
            Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
            Port_Side(CountedTrial+Delay_correction)=pts;
            Cue_Port_Side(CountedTrial+Delay_correction)=Cue_Port_Side(CountedTrial);
            OdorChannel(CountedTrial+Delay_correction)=OdorChannel(CountedTrial);
            OdorName(CountedTrial+Delay_correction) =OdorName(CountedTrial);
            %             VP_LED(CountedTrial+Delay_correction)=VP_LED(CountedTrial);
            SetParam(me,'Schedule',Schedule);
            SetParam(me,'Port_Side',Port_Side);
            SetParam(me,'Cue_Port_Side',Cue_Port_Side);
            %             SetParam(me,'VP_LED',VP_LED);
            SetParam(me,'OdorChannel',OdorChannel);
            SetParam(me,'OdorName',OdorName);
            msg_str=get(findobj(findobj('tag','headfix_sound_2ac'),'tag','message'),'string');
            msg_str=[msg_str ',  repeat in ' num2str(Delay_correction) ' trial'];
            message(me,msg_str,'keep_color');
        end

        % adaptive timeout
        if Getparam(me,'AdaptiveTimeOut') && CountedTrial>20
            performance_index=[-1 .5  .6  .65 .7 .75  .8 .85 .9];
            suggested_timeout=[ 2 2.5  3  3.5  4  4.5  5  6   7];
            Setparam(me,'TimeOut',suggested_timeout(find(GetParam(me,'ValidScore')>performance_index, 1, 'last' )));
        end

        RP = rpbox('getstatemachine');
        [state_matrix rdd o_dur s_dur]=state_transition_matrix;
        %       ID IN_EVENT_COL OUT_EVENT_COL DIO_LINE SOUND_TRIG PREAMBLE SUSTAIN REFRACTION
        RP = SetScheduledWaves(RP,[0 6  -1 -1 0    rdd .01 .01;
            1 6  -1 -1 0  o_dur .01 .01;    %sched_wave for fixed odor stimulus duration
            2 6  -1 -1 0  s_dur .01 .01]);  %sched_wave for fixed sound stimulus duration
        RP = rpbox('setstatemachine', RP);
        RPbox('send_matrix',state_matrix);

        datapath=GetParam('control','datapath');
        str=GetParam(me,'LoadMouseSetting','list');
        str=str{GetParam(me,'LoadMouseSetting')};
        if ~strcmp(str,'none') && mod(CountedTrial,20)==1
            ds=str_sep(datestr(date,26),'/');
            ds=[ds{1} ds{2} ds{3}];
            save([datapath '\' str '_' ds  '_' me '_autosave.mat'],'exper');
        end

        % check trial_limit & H2O_limit
        if (RightHit+LeftHit+RightFalse+LeftFalse) > GetParam(me,'trial_limit') ||...
                (GetParam(me,'lefth2oreward')+GetParam(me,'righth2oreward')) > GetParam(me,'H2O_limit') ||...
                GetParam('rpbox','clock')/60 > GetParam(me,'Time_limit')
            SetParam('rpbox','Run',0);
            message(me,'Reached Trial/H2O Limt ==> Stop Exp','cyan');
            %             for i=1:10
            %                 beep;
            %                 pause(2);
            %             end
        end

        Setparam(me,'update_plot_flag',1);

    case 'script'
        CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run');
        change_schedule_flag=0;
        cScrpt=GetParam(me,'Script');   %current script
        if ismember(cScrpt,[2]) % Each odor has different Reward Size
            Setparam(me,'use_hit_streak',0);
            %                 Schedule=GetParam(me,'Schedule');
            %                 StimParam=Getparam(me,'Stimparam');
            %                 param_string=GetParam(me,'StimParam','user');
            %                 Str= StimParam(Schedule(CountedTrial)+CountedTrial==0,strcmp(param_string,'stimulus name'));
            %                 SetParam(me,'DefaultRewardSize',2);
            %                 if ~isempty(strfind(Str{1},'RwdSz'))
            %                     SetParam(me,'DefaultRewardSize',str2num(Str{1}(strfind(Str{1},'RwdSz')+5)));
            %                 end

        end

        if change_schedule_flag
            change_schedule;
            PortSide=GetParam(me,'Port_Side');
            CuePortSide=GetParam(me,'Cue_Port_Side');
            if PortSide(1)==0
                PortSide(1)=PortSide(find(PortSide,1));
                CuePortSide(1)=CuePortSide(find(PortSide,1));
            end
            if PortSide(CountedTrial+1)==0
                PortSide(CountedTrial+1)=PortSide(CountedTrial+find(PortSide(CountedTrial+1:end),1));
                CuePortSide(CountedTrial+1)=CuePortSide(CountedTrial+find(PortSide(CountedTrial+1:end),1));
            end
            SetParam(me,'Port_Side',PortSide);
            SetParam(me,'Cue_Port_Side',CuePortSide);
            if ~getparam('rpbox','run')
                RP = rpbox('getstatemachine');
                [state_matrix rdd o_dur s_dur]=state_transition_matrix;
                RP = SetScheduledWaves(RP,[0 6  -1 -1 0    rdd .01 .01;
                    1 6  -1 -1 0  o_dur .01 .01;    %sched_wave for fixed odor stimulus duration
                    2 6  -1 -1 0  s_dur .01 .01]);  %sched_wave for fixed sound stimulus duration
                RP = rpbox('setstatemachine', RP);
                RPbox('send_matrix',state_matrix);
            end
            update_plot;
        end

    case 'load'
        n_missing_results=sum(exper.headfix_sound_2ac.param.result.value(1:GetParam(me,'countedtrial'))==0);
        if n_missing_results
            str=[num2str(n_missing_results) ' missing results, Do you want to re-analyze the data?'];
            %             ButtonName = questdlg(str,'re-analyze trial_events data','Yes','No','No');
            %             if strcmp(ButtonName,'Yes')
            %                 eval([me '(''restore_event'');']);
            %             end
            out=3;
        end
        LoadParams(me);
        update_plot;

    case {'savemousesetting' 'saveexpersetting'}
        my_params=GetParam(me);
        my_gui_params=[];
        for i=1:length(my_params)
            if ismember(getparam(me,my_params{i},'ui'),{'edit','radiobutton','checkbox','popupmenu'})
                my_gui_params = [my_gui_params;my_params(i)];
            end
        end
        extra_param={'stimparam'};
        var = [my_gui_params;extra_param];
        mouse_settings=struct;
        for i=1:length(var)
            mouse_settings.(var{i})=Getparam(me,var{i},'value');
        end
        str=GetParam(me,'LoadMouseSetting','list');
        str=str{GetParam(me,'LoadMouseSetting')};
        if ~strcmp(str,'none')
            save([getparam(me,'datapath') filesep me '_load_' str '_settings.mat'],'mouse_settings');
        else
            %             prompt={'Enter a name for setting file (no''_'')'};
            prompt={'Enter a name for setting file (NO underscore ''_'')'};
            name='Select setting file name';
            numlines=1;
            defaultanswer={'mousename'};
            answer=inputdlg(prompt,name,numlines,defaultanswer);
            if ~isempty(answer) && isempty(strfind(str,'_'))
                save([getparam(me,'datapath') filesep me '_load_' answer{1} '_settings.mat'],'mouse_settings');
                SetParam(me,'LoadMouseSetting','list',Load_Seting_Strs);
            else
                prompt={'Enter a name for setting file (NO underscore ''_'')'};
                answer=inputdlg(prompt,name,numlines,defaultanswer);
                if ~isempty(answer) && isempty(strfind(str,'_'))
                    save([getparam(me,'datapath') filesep me '_load_' answer{1} '_settings.mat'],'mouse_settings');
                    SetParam(me,'LoadMouseSetting','list',Load_Seting_Strs);
                else
                    return;
                end
            end
        end
        out=mouse_settings;

    case 'restore'
        my_params=GetParam(me);
        my_gui_params=[];
        for i=1:length(my_params)
            if ~isempty(getparam(me,my_params{i},'ui'))
                my_gui_params = [my_gui_params;my_params(i)];
            end
        end
        extra_param={'stimparam'};
        my_gui_params = [my_gui_params;extra_param];
        for i=1:length(my_gui_params)
            fig=findobj('tag',me,'type','figure');
            h=findobj(fig,'tag',my_gui_params{i});
            h_pb=findobj(fig,'tag',my_gui_params{i},'style','pushbutton');
            h=h(h~=h_pb);
            Setparam(me,my_gui_params{i},'h',h);
            if isfield(getfield(exper,me,'param'),my_gui_params{i})
                Setparam(me,my_gui_params{i},'value',getparam(me,my_gui_params{i}));
            end
        end
        StimParam=getparam(me,'stimparam');
        eval([me '(''changeschedule'');']);
        param_string=GetParam(me,'StimParam','user');
        Str        = StimParam(:,strcmp(param_string,'stimulus name'))';
        SetParam(me,'Stim_Disp','user',Str);

    case 'loadmousesetting'
        datapath=GetParam(me,'datapath');
        str=GetParam(me,'LoadMouseSetting','list');
        str=str{GetParam(me,'LoadMouseSetting')};
        if ~strcmp(str,'none')
            load([datapath filesep me '_load_' str '_settings.mat']);
            fn=fieldnames(mouse_settings);
            for i=1:length(fn)
                if ~strcmpi(fn{i},'loadmousesetting')
                    Setparam(me,fn{i},'value',mouse_settings.(fn{i}));
                end
            end
            out=mouse_settings;
        end
        eval([me '(''changeschedule'');']);
        StimParam=GetParam(me,'stimparam');
        param_string=GetParam(me,'StimParam','user');
        Str        = StimParam(:,strcmp(param_string,'stimulus name'))';
        SetParam(me,'Stim_Disp','user',Str);
        reload_sounds;

    case 'deliverlefth2o'
        wvd=GetParam(me,'lWaterValveDur');
        L_H2O_port_list=GetParam(me,'L_H2O_port','list');
        l1w=L_H2O_port_list(GetParam(me,'L_H2O_port'));
        rpbox('bit',l1w,1);
        pause(wvd);
        rpbox('bit',l1w,0);
        message(me,['Left Valve Opened ' num2str(wvd) ' Sec'],'cyan');
        SetParamUI(me,'DeliverLeftH2O','String',num2str(str2double(GetParamUI(me,'DeliverLeftH2O','String'))+1));

    case 'deliverrighth2o'
        wvd=GetParam(me,'rWaterValveDur');
        R_H2O_port_list=GetParam(me,'R_H2O_port','list');
        r1w=R_H2O_port_list(GetParam(me,'R_H2O_port'));
        rpbox('bit',r1w,1);
        pause(wvd);
        rpbox('bit',r1w,0);
        message(me,['Right Valve Opened ' num2str(wvd) ' Sec'],'cyan');
        SetParamUI(me,'DeliverRightH2O','String',num2str(str2double(GetParamUI(me,'DeliverRightH2O','String'))+1));

    case 'close'
        toclose=findobj('Type','figure','Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);
        close(toclose);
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


    case {'sound1','sound2','sound3','sound4','sound5','sound6','sound7','sound8'}
        Freq=GetParam(me,'ToneFreq');
        n_tones=length(Freq);
        if GetParam(me,action)==n_tones % last option: pick a Wav file
            %             RPFs=5e7/2^10;
            RPFs = get_generic('sampling_rate');
            [filename, pathname] = uigetfile('*.wav','Pick a Wav file');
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
            loaded_sound{str2double(action(end))}=sRPS';
            Str=GetParam(me,action,'list');
            Dur=round(length(sRPS)/RPFs);
            Str{end}=[filename(1:end-4) ' ' num2str(Dur*1000) 'ms (wav)'];
            SetParam(me,action,'list',Str);
            SetParam(me,action,'user',Dur);
        else
            Dur=GetParam(me,'ToneDur');
            loaded_sound{str2double(action(end))}=tones{GetParam(me,action)};
            SetParam(me,action,'user',Dur(GetParam(me,action)));
            Str=GetParam(me,action,'list');
            Str{end}='Wav file';
            SetParam(me,action,'list',Str);
        end
        rpbox('loadrpsound',loaded_sound(str2double(action(end))),str2double(action(end)));
        SetParam(me,'loaded_sound',loaded_sound);

    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [state_matrix rdd o_dur s_dur]=state_transition_matrix
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8)
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
global center1led right1led left1led right2led left2led right1water left1water OneChSound_ID
R_H2O_port_list=GetParam(me,'R_H2O_port','list');
r1w=2^R_H2O_port_list(GetParam(me,'R_H2O_port'));
L_H2O_port_list=GetParam(me,'L_H2O_port','list');
l1w=2^L_H2O_port_list(GetParam(me,'L_H2O_port'));
c1l=center1led*0;
CountedTrial = GetParam(me,'CountedTrial')+1;
dd=(GetParam(me,'DirectDelivery')>CountedTrial)*10;
wld=GetParam(me,'WaitLickDur');
if wld < 0.001 % wld has to be larger than the sampling reate of RPDevice
    wld=0.001;  % sec
end
nld=GetParam(me,'NoLickDur');
if nld < 0.001 % nld has to be larger than the sampling reate of RPDevice
    nld=0.001;  % sec
end
wad=GetParam(me,'WaterAvailDur');
Port_Side=GetParam(me,'Port_Side');
pts=Port_Side(CountedTrial);         % water port_side 1:Right, 2:Left, 3:Both
% Cue_Port_Side=GetParam(me,'Cue_Port_Side');
% cps=Cue_Port_Side(CountedTrial);     % cue port_side 1:Right, 2:Left, 3:Both
Schedule=GetParam(me,'Schedule');
ITISchedule=GetParam(me,'ITI','user');
RewardDelaySchedule=GetParam(me,'RewardDelaySchedule','user');
DirectDeliverySchedule=GetParam(me,'DirectDelivery','user');
StimParam   =GetParam(me,'StimParam','value');
param_string=GetParam(me,'StimParam','user');
LeftRewardP  =str2double(StimParam(:,strcmp(param_string,'left reward ratio')));
RightRewardP =str2double(StimParam(:,strcmp(param_string,'right reward ratio')));
LeftRewardP=LeftRewardP(Schedule((CountedTrial)));
RightRewardP=RightRewardP(Schedule((CountedTrial)));
if LeftRewardP==-1 && RightRewardP==-1
    pts=-1;         % water port_side -1:No-Go 1:Right, 2:Left, 3:Both
end
% stim_name=StimParam(:,strcmp(param_string,'stimulus name'));
% stim_name=stim_name{Schedule((CountedTrial))};

% C1Poke_TTL=~isempty(strfind(stim_name,'TTL@C1Poke'));
% C1Poke_TTLL=~isempty(strfind(stim_name,'TTLL@C1Poke'));
% H2O_TTL=~isempty(strfind(stim_name,'TTL@H2O'));
% H2O_TTLL=~isempty(strfind(stim_name,'TTLL@H2O'));
% ctw=C1Poke_TTL*2^3 + C1Poke_TTLL*2^4;
% htw=H2O_TTL*2^3+H2O_TTLL*2^4;
OdorCh=str2double(StimParam(:,strcmp(param_string,'Dout Channel')));
och=OdorCh(Schedule((CountedTrial)));
odr=(2^och + 2^0)*(och>0);
% dor=GetParam(me,'DelayOdor');
dor=0;
% dlo=odr*(~dor);
dlo=odr;

Sound_List=StimParam(:,strcmp(param_string,'Sound ID'));
sid=str2double(Sound_List{Schedule((CountedTrial))});
if ismember(sid,1:8) && GetParam(me,['Sound' Sound_List{Schedule(CountedTrial)}])>1
    ssw=2^2;      %ScheduleWave for sound delivery
    s_dur=GetParam(me,['Sound' Sound_List{Schedule((CountedTrial))}],'user');
else
    sid=0;
    ssw=0;        %no ScheduleWave for sound delivery
    s_dur=0.001;
end

uto=GetParam(me,'UseTimeOutLED');
% toLED=(center1led+right1led+left1led)*uto;
toLED=(center1led)*uto;
mtL=GetParam(me,'Miss_TimeOutLED')*toLED;
ftL=GetParam(me,'False_TimeOutLED')*toLED;
% atL=GetParam(me,'Abort_TimeOutLED')*toLED;
atL=0;

iri=GetParam(me,'IRI');
tmo=GetParam(me,'TimeOut');

usto=GetParam(me,'UseShortTimeOut');
sto=tmo*0.1*usto;
mto=tmo*~(usto*GetParam(me,'Miss_ShortTimeOut')) +sto*GetParam(me,'Miss_ShortTimeOut');
fto=tmo*~(usto*GetParam(me,'False_ShortTimeOut'))+sto*GetParam(me,'False_ShortTimeOut');
% ato=tmo*~(usto*GetParam(me,'Abort_ShortTimeOut'))+sto*GetParam(me,'Abort_ShortTimeOut');
ato=tmo;

lvd=GetParam(me,'lWaterValveDur');
rvd=GetParam(me,'rWaterValveDur');

o_dur=str2double(StimParam(:,strcmp(param_string,'stimulus duration')));
o_dur=o_dur(Schedule((CountedTrial)));
sow=2^1;        % ScheduleWave_for_stimulus_delivery
if o_dur==0
    sow=0;
    o_dur=0.001;  % sec
elseif o_dur < 0.001  %  has to be larger than the sampling reate of RPDevice
    o_dur=0.001;  % sec
end

% if GetParam(me,'UseMinOdorDelay')
%     dly=GetParam(me,'minOdorDelay')/1000;
% else
%     dly=(GetParam(me,'minOdorDelay')+exp(-rand)*(GetParam(me,'maxOdorDelay')-GetParam(me,'minOdorDelay'))/(exp(1)-1))/1000;
% end
% if dly < 0.001
%     dly=0.001;
% end
% OdorDelaySchedule(CountedTrial)=dly;
% SetParam(me,'OdorDelaySchedule','value',round(dly*1000*10)/10,'user',OdorDelaySchedule);
dly=0.001;
if dd==10
    if GetParam(me,'UseMinRewardDelay')
        rdd=GetParam(me,'minRewardDelay')/1000;
    else
        DelayMin = GetParam(me,'minRewardDelay')/1000;
        DelayMax = GetParam(me,'maxRewardDelay')/1000;
        DelayTau = 2*(DelayMax-DelayMin);
        x=DelayMin+DelayMax;
        while x>(DelayMax-DelayMin)
            x=exprnd(DelayTau,1,1);
        end
        rdd = DelayMin + x;
    end
    DirectDeliverySchedule(CountedTrial)=1;
else
    rdd=0.001;
    DirectDeliverySchedule(CountedTrial)=0;
end
if rdd < 0.001
    rdd=0.001;
end
RewardDelaySchedule(CountedTrial)=rdd;
SetParam(me,'RewardDelaySchedule','value',round(rdd*1000*100)/100,'user',RewardDelaySchedule);
SetParam(me,'DirectDelivery','user',DirectDeliverySchedule);

if GetParam(me,'UseMinITI')
    iti=GetParam(me,'minITI');
else
    DelayMin = GetParam(me,'minITI');
    DelayMax = GetParam(me,'maxITI');
    DelayTau = 2*(DelayMax-DelayMin);
    x=DelayMin+DelayMax;
    while x>(DelayMax-DelayMin)
        x=exprnd(DelayTau,1,1);
    end
    iti =DelayMin + x;
end
ITISchedule(CountedTrial)=iti;
SetParam(me,'ITI','value',round(iti*100)/100,'user',ITISchedule);


gpo=GetParam(me,'GracePokeOutTime')/1000;
% dfs=GetParam(me,'Deliver_Full_Stim')*odr;
dfs=odr;

rwd_state=[45 44 43];
if ismember(GetParam(me,'Script'),[2]) % Each odor has different Reward Size
    Setparam(me,'use_hit_streak',0);
    stim_name=StimParam(:,strcmp(param_string,'stimulus name'));
    stim_name=stim_name{Schedule((CountedTrial))};
    SetParam(me,'DefaultRewardSize',str2double(stim_name(strfind(stim_name,'RwdSz')+5)));
end
stk1_rwd=rwd_state(GetParam(me,'DefaultRewardSize')*~GetParam(me,'Use_Hit_Streak')+GetParam(me,'Use_Hit_Streak'));
Hit_Streak=GetParam(me,'Hit_Streak')*GetParam(me,'Use_Hit_Streak');
stk_list=[stk1_rwd rwd_state(2) rwd_state(2) rwd_state(2) rwd_state(2) rwd_state(2) rwd_state(2+GetParam(me,'Hit_Streak_3x_H2O'))];
stk=stk_list(Hit_Streak+1);

vps=1;

if pts+dd==-1
    lps=29;
    rps=29;
    state_transition_matrix=[ ...                                % % No Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   21           iti   0    0    0;   % State 0 "ITI-State"
        zeros(20,12);
        21   21  31   31   31  31    21   22           nld   0    0    0;   % State 21 "No Lick State, no licking to next state"
        22   22  22   22   22  22    22   23+(odr==0)  dly   dlo  sid ssw;  % State 22 "tone on, before odor on"
        23   23  23   23   23  23    25   24           wld   odr  0   sow;  % State 23 "odor on, wait to lick"
        24   24  29   24   29  24    25   25          s_dur  odr  0    0;   % State 24 "before Tone/odor ends, mouse can lick now"
        25   25  29   25   29  25    25   35           wad   0   -sid  0;   % State 25 "Tone/odor ends, water avaiable period"
        26   26  29   26   29  26    26   35           wad   0    0    0;   % State 26 "Direct delivery ==> Water!!! :)"
        27   27  27   27   27  27    27   28          .001   0    0    0;   % State 27 "Correct Lick ==> Water!!! :)"
        28   28  29   28   29  28    28   35           wad   0    0    0;   % State 28 "Water delivered, see if mouse finds Water!"
        29   29  29   29   29  29    29   512          fto   0    9    0;   % State 29 "FalsePoke, wrong side => Noise"
        30   30  30   30   30  30    30   512          mto   0    0    0;   % State 30 "Missed reward, did not lick in Reward avaiable duration"
        31   31  31   31   31  31    31   21          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43   512          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44   512          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45   512          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==0
    lps=35;
    rps=35;
    if  RightRewardP==0&& LeftRewardP==0
    elseif LeftRewardP==0
        lps=29;
    elseif RightRewardP==0
        rps=29;
    end
    state_transition_matrix=[ ...                                % % No Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   21           iti   0    0    0;   % State 0 "ITI-State"
        zeros(20,12);
        21   21  31   31   31  31    21   22           nld   0    0    0;   % State 21 "No Lick State, no licking to next state"
        22   22  22   22   22  22    22   23+(odr==0)  dly   dlo  sid ssw;  % State 22 "tone on, before odor on"
        23   23  23   23   23  23    25   24           wld   odr  0   sow;  % State 23 "odor on, wait to lick"
        24   24  lps  24   rps 24    25   25          s_dur  odr  0    0;   % State 24 "before Tone/odor ends, mouse can lick now"
        25   25  lps  25   rps 25    25   30           wad   0   -sid  0;   % State 25 "Tone/odor ends, water avaiable period"
        26   26  lps  26   rps 26    26   30           wad   0    0    0;   % State 26 "Direct delivery ==> Water!!! :)"
        27   27  27   27   27  27    27   28          .001   0    0    0;   % State 27 "Correct Lick ==> Water!!! :)"
        28   28  lps  28   rps 28    28   30           wad   0    0    0;   % State 28 "Water delivered, see if mouse finds Water!"
        29   29  29   29   29  29    29   512          fto   0    9    0;   % State 29 "FalsePoke, wrong side => Noise"
        30   30  30   30   30  30    30   512          mto   0    0    0;   % State 30 "Missed reward, did not lick in Reward avaiable duration"
        31   31  31   31   31  31    31   21          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==1
    state_transition_matrix=[ ...                               % Right Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0    1           iti   0    0    0;   % State 0 "ITI-State"
        1    1  31   31   31  31     1    2           nld   0    0    0;   % State 1 "No Lick State, no licking to next state"
        2    2   2    2    2   2     2    3+(odr==0)  dly   dlo  sid ssw;  % State 2 "tone on, before odor on"
        3    3   3    3    3   3     5    4           wld   odr  0   sow;  % State 3 "odor on, wait to lick"
        4    4   9    9    7   4     5    5          s_dur  odr  0    0;   % State 4 "before Tone/odor ends, mouse can lick now"
        5    5   9    9    7   5     5   10           wad   0   -sid  0;   % State 5 "Tone/odor ends, water avaiable period"
        6    6   6    6    7   6     6   10           wad   0    0    0;   % State 6 "Direct delivery ==> Water!!! :)"
        7    7   7    7    7   7     7   stk         .001   0    0    0;   % State 7 "Correct Lick ==> Water!!! :)"
        8    8   9    9   35  35     8   10           wad   0    0    0;   % State 8 "Water delivered, see if mouse finds Water!"
        9    9   9    9    9   9     9   512          fto   0    9    0;   % State 9 "FalsePoke, wrong side => Noise"
        10   10  10   10   10  10    10   512          mto   0    0    0;   % State 10 "Missed reward, did not lick in Reward avaiable duration"
        zeros(20,12);
        31   31  31   31  31   31   31     1          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32     2           dly  dlo   0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35  35   35    512          .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37   9    9    7     7         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37   9    9   38    10           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38   7   38   9    9   38    10           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           rvd  r1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           rvd  r1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           rvd  r1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==2
    state_transition_matrix=[ ...                                % Left Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   11           iti   0    0    0;   % State 0 "ITI-State"
        zeros(10,12);
        11   11  31   31   31  31    11   12           nld   0    0    0;   % State 11 "No Lick State, no licking to next state"
        12   12  12   12   12  12    12   13+(odr==0)  dly   dlo  sid ssw;  % State 12 "tone on, before odor on"
        13   13  13   13   13  13    15   14           wld   odr  0   sow;  % State 13 "odor on, wait to lick"
        14   14  17   14   19  19    15   15          s_dur  odr  0    0;   % State 14 "before Tone/odor ends, mouse can lick now"
        15   15  17   15   19  19    15   20           wad   0   -sid  0;   % State 15 "Tone/odor ends, water avaiable period"
        16   16  17   16   16  16    16   20           wad   0    0    0;   % State 16 "Direct delivery ==> Water!!! :)"
        17   17  17   17   17  17    17   stk         .001   0    0    0;   % State 17 "Correct Lick ==> Water!!! :)"
        18   18  35   35   19  19    18   20           wad   0    0    0;   % State 18 "Water delivered, see if mouse finds Water!"
        19   19  19   19   19  19    19   512          fto   0    9    0;   % State 19 "FalsePoke, wrong side => Noise"
        20   20  20   20   20  20    20   512          mto   0    0    0;   % State 20 "Missed reward, did not lick in Reward avaiable duration"
        zeros(10,12);
        31   31  31   31  31   31   31    11          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==3
    state_transition_matrix=[ ...                                % Both Side Water Port
        %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   21           iti   0    0    0;   % State 0 "ITI-State"
        zeros(6,12);
        7    7   7    7    7   7     7   stk+8       .001   0    0    0;   % State 7 "Correct Lick ==> Water!!! :)"
        zeros(9,12);
        17   17  17   17   17  17    17   stk         .001   0    0    0;   % State 17 "Correct Lick ==> Water!!! :)"
        zeros(3,12);
        21   21  31   31   31  31    21   22           nld   0    0    0;   % State 21 "No Lick State, no licking to next state"
        22   22  22   22   22  22    22   23+(odr==0)  dly   dlo  sid ssw;  % State 22 "tone on, before odor on"
        23   23  23   23   23  23    25   24           wld   odr  0   sow;  % State 23 "odor on, wait to lick"
        24   24  17   24    7  24    25   25          s_dur  odr  0    0;   % State 24 "before Tone/odor ends, mouse can lick now"
        25   25  17   25    7  25    25   30           wad   0   -sid  0;   % State 25 "Tone/odor ends, water avaiable period"
        26   26  17   26    7  26    26   30           wad   0    0    0;   % State 26 "Direct delivery ==> Water!!! :)"
        27   27  27   27   27  27    27   28          .001   0    0    0;   % State 27 "Correct Lick ==> Water!!! :)"
        28   28  35   35   35  35    28   30           wad   0    0    0;   % State 28 "Water delivered, see if mouse finds Water!"
        29   29  29   29   29  29    29   512          fto   0    9    0;   % State 29 "FalsePoke, wrong side => Noise"
        30   30  30   30   30  30    30   512          mto   0    0    0;   % State 30 "Missed reward, did not lick in Reward avaiable duration"
        31   31  31   31   31  31    31   21          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Left Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Left Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Left Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Left Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Left Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Left Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Left Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0;   % State 50 Left Hit_Streak <2, 1 drops of water
        51   51  51   51  51   51   51    54          .001   0    0    0;   % State 51 Right Hit_Streak>=4, 3 drops of water
        52   52  52   52  52   52   52    56          .001   0    0    0;   % State 52 Right Hit_Streak>=1, 2 drops of water
        53   53  53   53  53   53   53    58          .001   0    0    0;   % State 53 Right Hit_Streak =0, 1 drops of water
        54   54  54   54  54   54   54    55           rvd  r1w   0    0;   % State 54 Right Hit_Streak>=4, 3 drops of water
        55   55  55   55  55   55   55    56           iri   0    0    0;   % State 55 Right Hit_Streak>=4, 3 drops of water
        56   56  56   56  56   56   56    57           rvd  r1w   0    0;   % State 56 Right Hit_Streak>=2, 2 drops of water
        57   57  57   57  57   57   57    58           iri   0    0    0;   % State 57 Right Hit_Streak>=2, 2 drops of water
        58   58  58   58  58   58   58   512           rvd  r1w   0    0];  % State 58 Right Hit_Streak <2, 1 drops of water
elseif pts+dd==10
    lps=17; lps2=35;
    rps=7; rps2=35;
    if  RightRewardP==0&& LeftRewardP==0
    elseif LeftRewardP==0
        lps=29;
    elseif RightRewardP==0
        rps=29;
    end
    state_transition_matrix=[ ...                                % % No Water Port direct delivery
        %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   21           iti   0    0    0;   % State 0 "ITI-State"
        zeros(6,12);
        7    7   7    7    7   7     7   35          .001   0    0    0;   % State 7 "Correct Lick ==> Water!!! :)"
        zeros(9,12);
        17   17  17   17   17  17    17   35          .001   0    0    0;   % State 17 "Correct Lick ==> Water!!! :)"
        zeros(3,12);
        21   21  31   31   31  31    21   22           nld   0    0    0;   % State 21 "No Lick State, no licking to next state"
        22   22  22   22   22  22    22   23+(odr==0)  dly   dlo  sid ssw;  % State 22 "tone on, before odor on"
        23   23  23   23   23  23    25   24           wld   odr  0   sow;  % State 23 "odor on, wait to lick"
        24   24  lps  24   rps 24    25   25          s_dur  odr  0    0;   % State 24 "before direct delivery, mouse can lick now"
        25   25  lps  25   rps 25    25   26           rdd   0   -sid  0;   % State 25 "Tone/odor ends, Reward Delay period"
        26   26  lps  26   rps 26    26   28    (rvd+lvd)/2  0    0    0;   % State 26 "Direct delivery ==> Water!!! :)"
        27   27  27   27   27  27    27   28          .001   0    0    0;   % State 27 "Correct Lick ==> Water!!! :)"
        28   28  lps2 28  rps2 28    28   30           wad   0    0    0;   % State 28 "Water delivered, see if mouse finds Water!"
        29   29  29   29   29  29    29   512          fto   0    9    0;   % State 29 "FalsePoke, wrong side => Noise"
        30   30  30   30   30  30    30   512          mto   0    0    0;   % State 30 "Missed reward, did not lick in Reward avaiable duration"
        31   31  31   31  31   31   31    21          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==11
    state_transition_matrix=[ ...                               % Right Side Water Port direct delivery
        %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0    1           iti   0    0    0;   % State 0 "ITI-State"
        1    1  31   31   31  31     1    2           nld   0    0    0;   % State 1 "No Lick State, no licking to next state"
        2    2   2    2    2   2     2    3+(odr==0)  dly   dlo  sid ssw;  % State 2 "tone on, before odor on"
        3    3   3    3    3   3     5    4           wld   odr  0   sow;  % State 3 "odor on, wait to lick"
        4    4   9    9    7   4     5    5          s_dur  odr  0    0;   % State 4 "before direct delivery, mouse can lick now"
        5    5   9    9    7   5     5    6           rdd   0   -sid  0;   % State 5 "Tone/odor ends, Reward Delay period"
        6    6   6    6    7   6     6    8           rvd   r1w  0    0;   % State 6 "Direct delivery ==> Water!!! :)"
        7    7   7    7    7   7     7   stk         .001   0    0    0;   % State 7 "Correct Lick ==> Water!!! :)"
        8    8   9    9   35  35     8   10           wad   0    0    0;   % State 8 "Water delivered, see if mouse finds Water!"
        9    9   9    9    9   9     9   512          fto   0    9    0;   % State 9 "FalsePoke, wrong side => Noise"
        10   10  10   10   10  10    10   512          mto   0    0    0;   % State 10 "Missed reward, did not lick in Reward avaiable duration"
        zeros(20,12);
        31   31  31   31  31   31   31     1          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32     2           dly  dlo   0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35  35   35    512          .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37   9    9    7     7         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37   9    9   38    10           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38   7   38   9    9   38    10           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           rvd  r1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           rvd  r1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           rvd  r1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==12
    state_transition_matrix=[ ...                                % Left Side Water Port direct delivery
        %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   11           iti   0    0    0;   % State 0 "ITI-State"
        zeros(10,12);
        11   11  31   31   31  31    11   12           nld   0    0    0;   % State 11 "No Lick State, no licking to next state"
        12   12  12   12   12  12    12   13+(odr==0)  dly   dlo  sid ssw;  % State 12 "tone on, before odor on"
        13   13  13   13   13  13    15   14           wld   odr  0   sow;  % State 13 "odor on, wait to lick"
        14   14  17   14   19  19    15   15          s_dur  odr  0    0;   % State 14 "before direct delivery, mouse can lick now"
        15   15  17   15   19  19    15   16           rdd   0   -sid  0;   % State 15 "Tone/odor ends, Reward Delay period"
        16   16  17   16   16  16    16   18           lvd   l1w  0    0;   % State 16 "Direct delivery ==> Water!!! :)"
        17   17  17   17   17  17    17   stk         .001   0    0    0;   % State 17 "Correct Lick ==> Water!!! :)"
        18   18  35   35   19  19    18   20           wad   0    0    0;   % State 18 "Water delivered, see if mouse finds Water!"
        19   19  19   19   19  19    19   512          fto   0    9    0;   % State 19 "FalsePoke, wrong side => Noise"
        20   20  20   20   20  20    20   512          mto   0    0    0;   % State 20 "Missed reward, did not lick in Reward avaiable duration"
        zeros(10,12);
        31   31  31   31  31   31   31    11          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0];  % State 50 Hit_Streak <2, 1 drops of water
elseif pts+dd==13
    state_transition_matrix=[ ...                                % Both Side Water Port direct delivery
        %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO  SChW
        0    0   0    0    0   0     0   21           iti   0    0    0;   % State 0 "ITI-State"
        zeros(6,12);
        7    7   7    7    7   7     7   stk+8       .001   0    0    0;   % State 7 "Correct Lick ==> Water!!! :)"
        zeros(9,12);
        17   17  17   17   17  17    17   stk         .001   0    0    0;   % State 17 "Correct Lick ==> Water!!! :)"
        zeros(3,12);
        21   21  31   31   31  31    21   22           nld   0    0    0;   % State 21 "No Lick State, no licking to next state"
        22   22  22   22   22  22    22   23+(odr==0)  dly   dlo  sid ssw;  % State 22 "tone on, before odor on"
        23   23  23   23   23  23    25   24           wld   odr  0   sow;  % State 23 "odor on, wait to lick"
        24   24  17   24    7  24    25   25          s_dur  odr  0    0;   % State 24 "before direct delivery, mouse can lick now"
        25   25  17   25    7  25    25   26           rdd   0   -sid  0;   % State 25 "Tone/odor ends, Reward Delay period"
        26   26  17   26    7  26    26   28   (rvd+lvd)/2 l1w+r1w 0   0;   % State 26 "Direct delivery ==> Water!!! :)"
        27   27  27   27   27  27    27   28          .001   0    0    0;   % State 27 "Correct Lick ==> Water!!! :)"
        28   28  35   35   35  35    28   30           wad   0    0    0;   % State 28 "Water delivered, see if mouse finds Water!"
        29   29  29   29   29  29    29   512          fto   0    9    0;   % State 29 "FalsePoke, wrong side => Noise"
        30   30  30   30   30  30    30   512          mto   0    0    0;   % State 30 "Missed reward, did not lick in Reward avaiable duration"
        31   31  31   31   31  31    31   21          .001   0    0    0;   % State 31 "Lick during No Lick State, reset No Lick Dur timer"
        32   32  32   32  32   32   32    12           dly   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0    0    1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001   0    0    1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        35   35  35   35  35   35   35    512         .001   0    0    0;   % State 35 "mouse finds Water!!! :)"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        37   37  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        38   38  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        40   40   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        41   41   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0           0.1   0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    46          .001   0    0    0;   % State 43 Left Hit_Streak>=4, 3 drops of water
        44   44  44   44  44   44   44    48          .001   0    0    0;   % State 44 Left Hit_Streak>=1, 2 drops of water
        45   45  45   45  45   45   45    50          .001   0    0    0;   % State 45 Left Hit_Streak =0, 1 drops of water
        46   46  46   46  46   46   46    47           lvd  l1w   0    0;   % State 46 Left Hit_Streak>=4, 3 drops of water
        47   47  47   47  47   47   47    48           iri   0    0    0;   % State 47 Left Hit_Streak>=4, 3 drops of water
        48   48  48   48  48   48   48    49           lvd  l1w   0    0;   % State 48 Left Hit_Streak>=2, 2 drops of water
        49   49  49   49  49   49   49    50           iri   0    0    0;   % State 49 Left Hit_Streak>=2, 2 drops of water
        50   50  50   50  50   50   50   512           lvd  l1w   0    0;   % State 50 Left Hit_Streak <2, 1 drops of water
        51   51  51   51  51   51   51    54          .001   0    0    0;   % State 51 Right Hit_Streak>=4, 3 drops of water
        52   52  52   52  52   52   52    56          .001   0    0    0;   % State 52 Right Hit_Streak>=1, 2 drops of water
        53   53  53   53  53   53   53    58          .001   0    0    0;   % State 53 Right Hit_Streak =0, 1 drops of water
        54   54  54   54  54   54   54    55           rvd  r1w   0    0;   % State 54 Right Hit_Streak>=4, 3 drops of water
        55   55  55   55  55   55   55    56           iri   0    0    0;   % State 55 Right Hit_Streak>=4, 3 drops of water
        56   56  56   56  56   56   56    57           rvd  r1w   0    0;   % State 56 Right Hit_Streak>=2, 2 drops of water
        57   57  57   57  57   57   57    58           iri   0    0    0;   % State 57 Right Hit_Streak>=2, 2 drops of water
        58   58  58   58  58   58   58   512           rvd  r1w   0    0];  % State 58 Right Hit_Streak <2, 1 drops of water
end
state_matrix=state_transition_matrix;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function clear_score
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SetParam(me,'CountedTrial',0);
% SetParam(me,'LastOdorPokeDur',0);

SetParam(me,'TotalScore',0);
SetParam(me,'RecentScore',0);
SetParam(me,'rLeftScore',0);
SetParam(me,'rRightScore',0);

SetParam(me,'LeftScore',0);
SetParam(me,'LeftHit',0);
SetParam(me,'LeftMiss',0);
SetParam(me,'LeftFalse',0);
% SetParam(me,'LeftAbort',0);
% SetParam(me,'LeftEarlyWithdraw',0);

SetParam(me,'RightScore',0);
SetParam(me,'RightHit',0);
SetParam(me,'RightMiss',0);
SetParam(me,'RightFalse',0);
% SetParam(me,'RightAbort',0);
% SetParam(me,'RightEarlyWithdraw',0);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_event
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
global exper
CountedTrial    =GetParam(me,'CountedTrial')+1;
DirectDeliverySchedule=GetParam(me,'DirectDelivery','user');
dd=DirectDeliverySchedule(CountedTrial);
Trial_Events    =GetParam(me,'Trial_Events','value');
Result          =GetParam(me,'Result');
% OdorPokeDur     =GetParam(me,'OdorPokeDur');
% nTonePoke       =GetParam(me,'nTonePoke');
WPort_in2LastOut    =GetParam(me,'WPort_in2LastOut');
WPort_in2_2ndLastOut=GetParam(me,'WPort_in2_2ndLastOut');
Schedule     =GetParam(me,'Schedule');
StimParam    =GetParam(me,'StimParam','value');
param_string =GetParam(me,'StimParam','user');
LeftRewardP  =str2double(StimParam(:,strcmp(param_string,'left reward ratio')));
RightRewardP =str2double(StimParam(:,strcmp(param_string,'right reward ratio')));
LeftRewardP  =LeftRewardP(Schedule((CountedTrial)));
RightRewardP =RightRewardP(Schedule((CountedTrial)));
Port_Side    =GetParam(me,'Port_Side');
Cue_Port_Side=GetParam(me,'Cue_Port_Side');
self_ITI=GetParam(me,'ITI','trial');
if LeftRewardP==-1 && RightRewardP==-1
    rHit =[25 8];
    lHit =[0 0];
    lFalse =[24 3;25 3];
    rFalse =[24 5;25 5];
    rMiss =[0 0];
    lMiss =[0 0];
    bMiss =[0 0];
    H2Ox1=[0 0];
    H2Ox3=[0 0];
    H2Ox2=[0 0];
elseif Port_Side(CountedTrial)==0
    if  RightRewardP==0&& LeftRewardP==0
        rHit =[24 5;25 5;26 5;28 5];
        lHit =[24 3;25 3;26 3;28 3];
        lFalse =[0 0];
        rFalse =[0 0];
        rMiss =[0 0];
        lMiss =[0 0];
        bMiss =[28 8];
        H2Ox3=[0 0];
        H2Ox2=[0 0];
        H2Ox1=[0 0];
    elseif LeftRewardP==0
        rHit =[24 5;25 5;26 5;28 5];
        lHit =[0 0];
        lFalse =[24 3;25 3;26 3;28 3];
        rFalse =[0 0];
        rMiss  =[28 8];
        lMiss  =[0 0];
        bMiss  =[0 0];
        H2Ox3=[0 0];
        H2Ox2=[0 0];
        H2Ox1=[0 0];
    elseif RightRewardP==0
        rHit =[0 0];
        lHit =[24 3;25 3;26 3;28 3];
        lFalse =[0 0];
        rFalse =[24 5;25 5;26 5;28 5];
        rMiss  =[0 0];
        lMiss  =[28 8];
        bMiss  =[0 0];
        H2Ox3=[0 0];
        H2Ox2=[0 0];
        H2Ox1=[0 0];
    end
elseif dd
    rHit =[ 7 8; 8 5; 8 6;28 5;28 6];
    lHit =[17 8;18 3;18 4;28 3;28 4];
    lFalse =[ 4 3; 4 4; 5 3; 5 4; 8 3; 8 4];
    rFalse =[14 5;14 6;15 5;15 6;18 5;18 6];
    rMiss =[ 8 8];
    lMiss =[18 8];
    bMiss =[28 8];
    H2Ox3=[43 8; 51 8];
    H2Ox2=[44 8; 52 8];
    H2Ox1=[45 8; 53 8;35 8];
else
    rHit =[ 7 8; 8 5; 8 6; 24 5;25 5;26 5;28 5;28 6];
    lHit =[17 8;18 3;18 4; 24 3;25 3;26 3;28 3;28 4];
    lFalse =[ 4 3; 4 4; 5 3; 5 4; 8 3; 8 4];
    rFalse =[14 5;14 6;15 5;15 6;18 5;18 6];
    rMiss =[ 8 8; 10 8];
    lMiss =[18 8; 20 8];
    bMiss =[28 8; 30 8];
    H2Ox3=[43 8; 51 8];
    H2Ox2=[44 8; 52 8];
    H2Ox1=[45 8; 53 8];
end
if ExistParam(me,'new_trial_flag');
    new_trial_flag=GetParam(me,'new_trial_flag');
else
    new_trial_flag=0;
    InitParam(me,'new_trial_flag','value',0);
end

Event=Getparam('rpbox','event','user'); % [state,chan,event time]
for i=1:size(Event,1)
    if Event(i,2)==1        %tone poke in
        %         if new_trial_flag && (CountedTrial-1) && all(Event(i,1:2)==[512 1])
        %             nTonePoke(CountedTrial-1)=nTonePoke(CountedTrial-1)+nTonePoke(CountedTrial);
        %         elseif all(Event(i,1:2)==[0 1]) && (CountedTrial-1)
        %             nTonePoke(CountedTrial-1)=nTonePoke(CountedTrial-1)+nTonePoke(CountedTrial);
        % %             nTonePoke(CountedTrial)=0;
        %         else
        %             nTonePoke(CountedTrial)=nTonePoke(CountedTrial)+1;
        %         end
        %         if nTonePoke(CountedTrial)==1 && CountedTrial>1
        %             Last_center_port_in=GetParam(me,'LastOdorPokeDur','user1');
        %             Last_center_port_out=GetParam(me,'LastOdorPokeDur','user2');
        %             Last_water_port_in=GetParam(me,'WPort_in2LastOut','user');
        %             Last_water_port_out=GetParam(me,'WPort_in2LastOut','user2');
        %             if ~isempty(exper.headfix_sound_2ac.param.trial_events.trial{CountedTrial-1})
        %                 self_ITI(CountedTrial)=Event(i,3)-max([Last_water_port_in Last_water_port_out exper.headfix_sound_2ac.param.trial_events.trial{CountedTrial-1}(end,3)]);
        %             else
        %                 self_ITI(CountedTrial)=Event(i,3)-max([Last_water_port_in Last_water_port_out ]);
        %             end
        %             SetParam(me,'ITI','trial',self_ITI);
        %         end
        %         SetParam(me,'LastOdorPokeDur','user1',Event(i,3));

        %         if sum(prod(double(repmat(Event(i,1:2),size(rEW,1),1)==rEW),2))
        %             Result(CountedTrial) =1.0;  % Valid response but withdraw before reward
        %             message(me,'withdraw before reward');
        %             SetParam(me,'RightEarlyWithdraw',GetParam(me,'RightEarlyWithdraw')+1);
        %             Trial_Events=[Trial_Events;Event(i,1:3)];
        %         elseif sum(prod(double(repmat(Event(i,1:2),size(lEW,1),1)==lEW),2))
        %             Result(CountedTrial) =1.0;  % Valid response but withdraw before reward
        %             message(me,'withdraw before reward');
        %             SetParam(me,'LeftEarlyWithdraw',GetParam(me,'LeftEarlyWithdraw')+1);
        %             Trial_Events=[Trial_Events;Event(i,1:3)];
        %         end


    elseif Event(i,2)==2    %tone poke out
        %         lastpkdur=(Event(i,3)-GetParam(me,'LastOdorPokeDur','user1'))*1000;
        %         SetParam(me,'LastOdorPokeDur','user2',Event(i,3));
        %         SetParam(me,'LastOdorPokeDur',round(lastpkdur*10)/10);
        %         if nTonePoke(CountedTrial)==1
        %             SetParam(me,'FirstOdorPokeDur',round(lastpkdur*10)/10);
        %             OdorPokeDur(CountedTrial)=lastpkdur;
        %             SetParam(me,'OdorPokeDur',OdorPokeDur);
        %         end
    elseif Event(i,2)==3    %Left poke in
        if sum(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2))
            Result(CountedTrial) =2.02;  % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'LeftFalse')+1)],'red');
            SetParam(me,'LeftFalse',GetParam(me,'LeftFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1.02;  % Hit
            message(me,['Left Hit #' num2str(GetParam(me,'LeftHit')+1)],'cyan');
            SetParam(me,'LeftHit',GetParam(me,'LeftHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
        if ~WPort_in2LastOut(CountedTrial) % && nTonePoke(CountedTrial)
            SetParam(me,'WPort_in2LastOut','user',Event(i,3));
        end
    elseif Event(i,2)==4    %Left poke out
        if sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1.02;  % Hit
            message(me,['Left Hit #' num2str(GetParam(me,'LeftHit')+1)],'cyan');
            SetParam(me,'LeftHit',GetParam(me,'LeftHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
        if ~WPort_in2LastOut(CountedTrial)  && CountedTrial>1 %&& ~nTonePoke(CountedTrial)
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif ~WPort_in2LastOut(CountedTrial) %&& nTonePoke(CountedTrial)
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif WPort_in2LastOut(CountedTrial) && CountedTrial>1 %&& ~nTonePoke(CountedTrial)
            WPort_in2_2ndLastOut(CountedTrial-1)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        else
            WPort_in2_2ndLastOut(CountedTrial)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        end
        SetParam(me,'WPort_in2LastOut','user2',Event(i,3));

    elseif Event(i,2)==5    %Right poke in
        if sum(prod(double(repmat(Event(i,1:2),size(rFalse,1),1)==rFalse),2))
            Result(CountedTrial) =2.01;  % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'RightFalse')+1)],'red');
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))
            Result(CountedTrial) =1.01;  % Hit
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
        if ~WPort_in2LastOut(CountedTrial)%&& nTonePoke(CountedTrial)
            SetParam(me,'WPort_in2LastOut','user',Event(i,3));
        end
    elseif Event(i,2)==6    %Right poke out
        if sum(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))
            Result(CountedTrial) =1.01;  % Hit
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
        if ~WPort_in2LastOut(CountedTrial) && CountedTrial>1 %&& ~nTonePoke(CountedTrial)
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif ~WPort_in2LastOut(CountedTrial) %&& nTonePoke(CountedTrial)
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif WPort_in2LastOut(CountedTrial) && CountedTrial>1 %&& ~nTonePoke(CountedTrial)
            WPort_in2_2ndLastOut(CountedTrial-1)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        else
            WPort_in2_2ndLastOut(CountedTrial)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        end
        SetParam(me,'WPort_in2LastOut','user2',Event(i,3));
    elseif Event(i,2)==8    % time up
        if all(Event(i,1:2)==[512 8])
            SetParam(me,'new_trial_flag',0);
        elseif sum(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))
            Result(CountedTrial) =1.01;  % Hit
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1.02;  % Hit
            message(me,['Left Hit #' num2str(GetParam(me,'LeftHit')+1)],'cyan');
            SetParam(me,'LeftHit',GetParam(me,'LeftHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(rMiss,1),1)==rMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lMiss,1),1)==lMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bMiss,1),1)==bMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+.5);
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            %         elseif sum(prod(double(repmat(Event(i,1:2),size(rEW,1),1)==rEW),2))
            %             Result(CountedTrial) =1.0;  % Valid response but withdraw before reward
            %             message(me,'withdraw before reward');
            %             SetParam(me,'RightEarlyWithdraw',GetParam(me,'RightEarlyWithdraw')+1);
            %             Trial_Events=[Trial_Events;Event(i,1:3)];
            %         elseif sum(prod(double(repmat(Event(i,1:2),size(lEW,1),1)==lEW),2))
            %             Result(CountedTrial) =1.0;  % Valid response but withdraw before reward
            %             message(me,'withdraw before reward');
            %             SetParam(me,'LeftEarlyWithdraw',GetParam(me,'LeftEarlyWithdraw')+1);
            %             Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(H2Ox3,1),1)==H2Ox3),2))
            Result(CountedTrial) =1.3+mod(Result(CountedTrial)*10,1)/10;  % Hit streak>=4, 3 drops of H2O
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(H2Ox2,1),1)==H2Ox2),2))
            Result(CountedTrial) =1.2+mod(Result(CountedTrial)*10,1)/10;  % Hit streak>=2, 2 drops of H2O
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(H2Ox1,1),1)==H2Ox1),2))
            Result(CountedTrial) =1.1+mod(Result(CountedTrial)*10,1)/10;  % Hit streak =1, 1 drops of H2O
            Trial_Events=[Trial_Events;Event(i,1:3)];
            %         elseif sum(prod(double(repmat(Event(i,1:2),size(rAbort,1),1)==rAbort),2))
            %             Result(CountedTrial) =4;  % ShortPoke => Abort
            %             message(me,['ShortPoke => RightAbort #' num2str(GetParam(me,'RightAbort')+1)],'green');
            %             SetParam(me,'RightAbort',GetParam(me,'RightAbort')+1);
            %             Trial_Events=[Trial_Events;Event(i,1:3)];
            %         elseif sum(prod(double(repmat(Event(i,1:2),size(lAbort,1),1)==lAbort),2))
            %             Result(CountedTrial) =4;  % ShortPoke => Abort
            %             message(me,['ShortPoke => LeftAbort #' num2str(GetParam(me,'LeftAbort')+1)],'green');
            %             SetParam(me,'LeftAbort',GetParam(me,'LeftAbort')+1);
            %             Trial_Events=[Trial_Events;Event(i,1:3)];
            %         elseif sum(prod(double(repmat(Event(i,1:2),size(bAbort,1),1)==bAbort),2))
            %             Result(CountedTrial) =4;  % ShortPoke => Abort
            %             message(me,['ShortPoke => Abort #' num2str(GetParam(me,'LeftAbort')+GetParam(me,'RightAbort'))],'green');
            %             SetParam(me,'RightAbort',GetParam(me,'RightAbort')+.5);
            %             SetParam(me,'LeftAbort',GetParam(me,'LeftAbort')+.5);
            %             Trial_Events=[Trial_Events;Event(i,1:3)];
        end
    elseif Event(i,2)==7    % SchWV


    end
end
SetParam(me,'Result',Result);
% SetParam(me,'nTonePoke',nTonePoke);
SetParam(me,'Trial_Events','value',Trial_Events);
Setparam('rpbox','event','user',[]);    %clearing events so it won't get counted twice
SetParam(me,'WPort_in2LastOut',WPort_in2LastOut);
SetParam(me,'WPort_in2_2ndLastOut',WPort_in2_2ndLastOut);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_plot
global exper

fig = findobj('tag',me,'type','figure');
% figure(fig);
axh = findobj(fig,'tag','plot_schedule');
if ~isempty(axh)
    if length(axh)==1
        axes(axh);
        set(axh,'pos',[0.1 0.36 0.85 0.26]);
    elseif length(axh)>=2
        delete(axh(2:length(axh)));
        axes(axh(1));
        set(axh(1),'pos',[0.1 0.36 0.85 0.26]);
    end
else
    axh = axes('parent',fig,'tag','plot_schedule','pos',[0.1 0.36 0.85 0.26]);
end
axh=axh(1);
Schedule=GetParam(me,'Schedule');
Port_Side=GetParam(me,'Port_Side');
Cue_Port_Side=GetParam(me,'Cue_Port_Side');
Result=GetParam(me,'Result');
Rewarded_Result=Result.*(Port_Side>0);
NonRewarded_Result=Result.*(Port_Side==0);
CountedTrial = GetParam(me,'CountedTrial');
MaxTrial = GetParam(me,'MaxTrial');
WPort_in2LastOut    =GetParam(me,'WPort_in2LastOut');
real_ITI_trials=GetParam(me,'ITI','trial');
RewardDelaySchedule=GetParam(me,'RewardDelaySchedule','user');
DirectDeliverySchedule=GetParam(me,'DirectDelivery','user');

y_ploting_shift=0.1;
future_trial_idx=[CountedTrial+1:MaxTrial];
right_future_trial_idx=future_trial_idx(Port_Side(future_trial_idx)==1);
if ~isempty(right_future_trial_idx)
    marker_h=plot(axh,right_future_trial_idx,Schedule(right_future_trial_idx)-y_ploting_shift,'c>');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 .7 1],'Color',[0 .7 1]);
end
left_future_trial_idx =future_trial_idx(Port_Side(future_trial_idx)==2);
if ~isempty(left_future_trial_idx)
    marker_h=plot(axh,left_future_trial_idx,Schedule(left_future_trial_idx)+y_ploting_shift,'c<');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 1 1]);
end
null_right_cue_future_trial_idx=future_trial_idx(Cue_Port_Side(future_trial_idx)==1 & Port_Side(future_trial_idx)==0);
null_left_cue_future_trial_idx =future_trial_idx(Cue_Port_Side(future_trial_idx)==2 & Port_Side(future_trial_idx)==0);
null_future_trial_idx=future_trial_idx(Cue_Port_Side(future_trial_idx)==0 & Port_Side(future_trial_idx)==0);
if ~isempty(null_future_trial_idx)
    marker_h=plot(axh,null_future_trial_idx,Schedule(null_future_trial_idx),'ks');hold(axh,'on');
    set(marker_h,'MarkerSize',3,'MarkerFaceColor',[0 0 0]);
end
if ~isempty(null_right_cue_future_trial_idx)
    marker_h=plot(axh,null_right_cue_future_trial_idx,Schedule(null_right_cue_future_trial_idx)-y_ploting_shift,'k>');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 0 0]);
end
if ~isempty(null_left_cue_future_trial_idx)
    marker_h=plot(axh,null_left_cue_future_trial_idx,Schedule(null_left_cue_future_trial_idx)+y_ploting_shift,'k<');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 0 0]);
end

right_Hit3=find(Rewarded_Result==1.31);
if right_Hit3
    marker_h=plot(axh,right_Hit3,Schedule(right_Hit3)-y_ploting_shift,'bh');
    set(marker_h,'MarkerFaceColor',[0 0 1]);
end
left_Hit3=find(Rewarded_Result==1.32);
if left_Hit3
    marker_h=plot(axh,left_Hit3,Schedule(left_Hit3)+y_ploting_shift,'bh');
    set(marker_h,'MarkerFaceColor',[0 0 1]);
end

right_Hit2=find(Rewarded_Result==1.21);
if right_Hit2
    plot(axh,right_Hit2,Schedule(right_Hit2)-y_ploting_shift,'b+');
end
left_Hit2=find(Rewarded_Result==1.22&Port_Side==2);
if left_Hit2
    plot(axh,left_Hit2,Schedule(left_Hit2)+y_ploting_shift,'b+');
end

right_Hit=find(Rewarded_Result==1.11 & DirectDeliverySchedule==0);
if right_Hit
    plot(axh,right_Hit,Schedule(right_Hit)-y_ploting_shift,'b.');
end
left_Hit=find(Rewarded_Result==1.12 & DirectDeliverySchedule==0);
if left_Hit
    plot(axh,left_Hit,Schedule(left_Hit)+y_ploting_shift,'b.');
end

DirectDelivery_rHit=find(Rewarded_Result==1.11 & DirectDeliverySchedule==1);
if DirectDelivery_rHit
    marker_h=plot(axh,DirectDelivery_rHit,Schedule(DirectDelivery_rHit),'bd');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 0 1]);
end

DirectDelivery_lHit=find(Rewarded_Result==1.12 & DirectDeliverySchedule==1);
if DirectDelivery_lHit
    marker_h=plot(axh,DirectDelivery_lHit,Schedule(DirectDelivery_lHit),'bd');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 0 1]);
end

NonRewarded_rHit=find(NonRewarded_Result==1.01);
if NonRewarded_rHit
    marker_h=plot(axh,NonRewarded_rHit,Schedule(NonRewarded_rHit),'b>');
    set(marker_h,'MarkerFaceColor','none');
end
NonRewarded_lHit=find(NonRewarded_Result==1.02);
if NonRewarded_lHit
    marker_h=plot(axh,NonRewarded_lHit,Schedule(NonRewarded_lHit),'b<');
    set(marker_h,'MarkerFaceColor','none');
end

% EW=find(Rewarded_Result==1.0);
% if EW
%     plot(axh,EW,Schedule(EW),'bh');
% end

right_false=find(Rewarded_Result==2.01 & DirectDeliverySchedule==0);
if right_false
    plot(axh,right_false,Schedule(right_false)-y_ploting_shift,'r.');
end
left_false=find(Rewarded_Result==2.02 & DirectDeliverySchedule==0);
if left_false
    plot(axh,left_false,Schedule(left_false)+y_ploting_shift,'r.');
end
ddright_false=find(Rewarded_Result==2.01 & DirectDeliverySchedule==1);
if ddright_false
    plot(axh,ddright_false,Schedule(ddright_false)-y_ploting_shift,'rd');
end
ddleft_false=find(Rewarded_Result==2.02 & DirectDeliverySchedule==1);
if ddleft_false
    plot(axh,ddleft_false,Schedule(ddleft_false)+y_ploting_shift,'rd');
end
NonRewarded_false=find(round(NonRewarded_Result)==2);
if NonRewarded_false
    marker_h=plot(axh,NonRewarded_false,Schedule(NonRewarded_false),'rs');
    set(marker_h,'MarkerSize',3,'MarkerFaceColor',[1 0 0]);
end
miss=find(Result==3& DirectDeliverySchedule==0);
if miss
    plot(axh,miss,Schedule(miss),'bo');
end
ddmiss=find(Result==3& DirectDeliverySchedule==1);
if ddmiss
    marker_h=plot(axh,ddmiss,Schedule(ddmiss),'bd');
    set(marker_h,'MarkerSize',7);
end

abort=find(Result==4);
if abort
    plot(axh,abort,Schedule(abort),'g.');
end
if ~ExistParam(me,'plotRealITI')
    InitParam(me,'plotRealITI','value',1);
end
if ExistParam(me,'plotRealITI')&&GetParam(me,'plotRealITI')
    ax=axis;
    Long_ITI_trials=find(real_ITI_trials>=5);
    if Long_ITI_trials
        plot(axh,[Long_ITI_trials;Long_ITI_trials],[ones(size(Long_ITI_trials))*ax(3)+0.2;ones(size(Long_ITI_trials))*ax(4)-0.2],'k-');
    end
    Short_ITI_trials=find(real_ITI_trials>0&real_ITI_trials<5);
    if Short_ITI_trials
        plot(axh,[Short_ITI_trials;Short_ITI_trials],[ones(size(Short_ITI_trials))*ax(3)+0.2;ones(size(Short_ITI_trials))*ax(3)+real_ITI_trials(Short_ITI_trials)/5*(ax(4)-ax(3)-0.4)+0.2],'g-');
    end
end
right_Hit_trials  =( ismember(Rewarded_Result(1:CountedTrial),[1.11 1.21 1.31]));
SetParam(me,'rightH2OReward',sum(floor((Rewarded_Result(right_Hit_trials)-1)*10)));
left_Hit_trials  =( ismember(Rewarded_Result(1:CountedTrial),[1.12 1.22 1.32]));
SetParam(me,'leftH2OReward',sum(floor((Rewarded_Result(left_Hit_trials)-1)*10)));
SetParam(me,'DirectDeliveredH2O',length(ddmiss)+length(ddright_false)+length(ddleft_false));

plot(axh,CountedTrial+1,Schedule(CountedTrial+1),'ro');
Str=GetParam(me,'Stim_Disp','user');
SetParam(me,'Stim_Disp',Str{Schedule(CountedTrial+1)});
ax = axis;
hold(axh,'off');

PlotAxes_Back   =GetParam(me,'PlotAxes_Back');
PlotAxes_Forward=GetParam(me,'PlotAxes_Forward');
axis(axh,[min(max(ceil((CountedTrial-90-PlotAxes_Back)/50)*50,0),max((MaxTrial-100-PlotAxes_Back),0)) ...
    min(max(ceil((CountedTrial+10+PlotAxes_Forward)/50)*50,100),MaxTrial) ax(3)-.3 ax(4)+.5]);
xlabel(axh,'Counted Trial');
ylabel(axh,'Stim. #');

StimParam=GetParam(me,'StimParam');
param_string=GetParam(me,'StimParam','user');
Ratio_cell = StimParam(:,strcmp(param_string,'stimulus probability'));
Ratio=zeros(1,length(Ratio_cell));
for i=1:length(Ratio_cell)
    Ratio(i)=str2double(Ratio_cell{i});
end
Ratio=Ratio/sum(Ratio);

YTickLabel=[];
for i=1:length(Ratio)
    YTickLabel{i}=sprintf('%d(%2.0f%%)',i,Ratio(i)*100 );
end
set(axh,'YTick', [1:i],'YTickLabel',YTickLabel);
set(axh,'tag','plot_schedule');


%%%%%%%%%%%%%%%%% plot imagin frames %%%%%%%%%%%%%%%%
ax2h = findobj(fig,'tag','plot_frames');
if ~isempty(ax2h)
    if length(ax2h)==1
        axes(ax2h);
        set(ax2h,'pos',[0.10 0.72 0.4 0.25]);
    elseif length(ax2h)>=2
        delete(ax2h(2:length(ax2h)));
        axes(ax2h(1));
        set(ax2h(1),'pos',[0.10 0.72 0.4 0.25]);
    end
else
    ax2h = axes('parent',fig,'tag','plot_frames','pos',[0.10 0.72 0.4 0.25]);
end
ax2h=ax2h(1);cla(ax2h);
if length(exper.rpbox.param.trial_events.value)>1
    galvo_signal=exper.rpbox.param.trial_events.value(ismember(exper.rpbox.param.trial_events.value(:,4),[1 2]),[2 4]);
    if length(galvo_signal)>10
        galvo_signal(:,2)=2-galvo_signal(:,2);
        t=galvo_signal(:,1);
        v=galvo_signal(:,2);
        diff_t=diff(t);
        diff_v=diff(v);
        % check all frame duration less than 200 ms
        diff_t_idx=diff_v==1 & diff_t<0.2;
        [n,x]=hist(ax2h,diff_t(diff_t_idx));
        bar(ax2h,x,n,'hist');
        hold on;
        ax=axis;
        maxn_idx=find(n==max(n));
        diff_t_maxbin_idx=diff_t<(x(maxn_idx)+mean(diff(x))*1) & diff_t>(x(maxn_idx)-mean(diff(x))*.5);
        maxbin_t=t(diff_t_maxbin_idx);
        maxbin_v=v(diff_t_maxbin_idx);
        length(maxbin_t)
        gt=galvo_signal(:,1)';
        gv=galvo_signal(:,2)';
        gt(2,1:length(gt)-1)=gt(2:end);
        gt(2,end)=nan;
        gv(2,1:length(gv)-1)=gv(1:end-1);
        gv(2,end)=nan;
        plot(ax2h,(gt(:)-gt(1))*diff(ax(1:2))/(gt(end-1)-gt(1))+ax(1),gv(:)*diff(ax(3:4))/8+diff(ax(3:4))*6/8);
        plot(ax2h,(maxbin_t-gt(1))*diff(ax(1:2))/(gt(end-1)-gt(1))+ax(1),maxbin_v*diff(ax(3:4))/8+diff(ax(3:4))*6/8,'r.');
        axis(ax);
        txh=text(ax(1)+diff(ax(1:2))*0.2,ax(3)+diff(ax(3:4))*0.92,['found ' num2str(max(n)) ' frames']);
        set(txh,'color',[1 0 0]);
    end
end
xlabel(ax2h,'Frame duration (Secs)');
ylabel(ax2h,'Frames');
set(ax2h,'tag','plot_frames');

% %%%%%%%%%%%%%%%%% plot (recent) performance %%%%%%%%%%%%%%%%
ax3h = findobj(fig,'tag','plot_performance');
if ~isempty(ax3h)
    if length(ax3h)==1
        axes(ax3h);
        set(ax3h,'pos',[0.6 0.72 0.35 0.25]);
    elseif length(ax3h)>=2
        delete(ax3h(2:length(ax3h)));
        axes(ax3h(1));
        set(ax3h(1),'pos',[0.6 0.72 0.35 0.25]);
    end
else
    ax3h = axes('parent',fig,'tag','plot_performance','pos',[0.6 0.72 0.35 0.25]);
end
ax3h=ax3h(1);cla(ax3h);
Performance=zeros(size(Ratio));
Valid_Performance=Performance;
Miss_Performance=Performance;
False_Performance=Performance;
Abort_Performance=Performance;
EarlyWithdraw    =Performance;
n_Hit=Performance;
n_EW =Performance;
n_Fls=Performance;
n_Mis=Performance;
n_Abt=Performance;
n_trial=Performance;
xlabel_str='';
if CountedTrial
    for i=1:length(Ratio)
        if CountedTrial<=getparam(me,'recenthistory') || GetParam(me,'PLotRecentPerformance')==0
            trial_idx=find(Schedule(1:CountedTrial)==i);
        elseif CountedTrial>getparam(me,'recenthistory') && GetParam(me,'PLotRecentPerformance')==1
            trial_idx=find(Schedule(1:CountedTrial)==i & (1:CountedTrial)>=(CountedTrial-getparam(me,'recenthistory')));
            xlabel_str=[' (recent ' num2str(getparam(me,'recenthistory')) ' trials)'];
        end
        n_trial(i)=length(trial_idx);
        n_Hit(i)=size(find(floor(Result(trial_idx))==1),2);
        n_EW(i) =size(find(Result(trial_idx)==1.0),2);
        n_Fls(i)=size(find(floor(Result(trial_idx))==2),2);
        n_Mis(i)=size(find(Result(trial_idx)==3),2);
        n_Abt(i)=size(find(Result(trial_idx)==4),2);
        if n_trial(i)==0
            Performance(i)=NaN;
            False_Performance(i)=NaN;
            Miss_Performance(i)=NaN;
            Abort_Performance(i)=NaN;
        else
            Performance(i)=n_Hit(i)/n_trial(i);
            False_Performance(i)=n_Fls(i)/ n_trial(i);
            Miss_Performance(i)=n_Mis(i)/ n_trial(i);
            Abort_Performance(i)=n_Abt(i)/ n_trial(i);
            EarlyWithdraw(i)=n_EW(i)/ n_trial(i);
        end
        if (n_trial(i)-n_Abt(i))==0
            Valid_Performance(i)=NaN;
        else
            Valid_Performance(i)=n_Hit(i)/ (n_Hit(i)+n_Fls(i)+n_Mis(i));
        end
    end
    x=1:length(Ratio);
    plot(ax3h,x,Performance,'b*',x,EarlyWithdraw,'bh',x,Valid_Performance,'c-',x,Miss_Performance,'bo',x,Abort_Performance,'g.',x,False_Performance,'r.');
end
axis(ax3h,[0.5 length(Ratio)+.5 0 1]);
set(ax3h,'XTick',[1:1:length(Ratio)],'XTickLabel',[1:1:length(Ratio)]);
% xlabel(ax3h,[ sprintf('%6.2g',Valid_Performance)  sprintf('\n') 'Stim #']);
xlabel(ax3h,[ sprintf('%6.2g',Valid_Performance)  sprintf('\n') 'Stim #' xlabel_str]);
ylabel(ax3h,['Performance' sprintf('\n') 'Fraction correct']);
set(ax3h,'tag','plot_performance');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function change_schedule(varargin)
a=clock;
rand('state', ceil(a(end)));

CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run');
Schedule     = GetParam(me,'Schedule');
Port_Side    = GetParam(me,'Port_Side');
Cue_Port_Side= GetParam(me,'Cue_Port_Side');
% VP_LED       = GetParam(me,'VP_LED');
OdorChannel  = GetParam(me,'OdorChannel');
OdorName     = GetParam(me,'OdorName');

StimParam   = GetParam(me,'StimParam');
param_string=GetParam(me,'StimParam','user');
OdrCh_List=str2double(StimParam(:,strcmp(param_string,'Dout Channel')));
OdrNm_List=StimParam(:,strcmp(param_string,'Stimulus Name'));
Sound_List=StimParam(:,strcmp(param_string,'Sound ID'));

Ratio_cell = StimParam(:,strcmp(param_string,'stimulus probability'));
Ratio=zeros(1,length(Ratio_cell));
for i=1:length(Ratio_cell)
    Ratio(i)=str2double(Ratio_cell{i});
end
Ratio=Ratio/sum(Ratio);

MaxTrial = GetParam(me,'MaxTrial');

Cum_Ratio =[0 cumsum(Ratio)/sum(Ratio)];

last_port_side=0;
same_side_cont=0;
same_side_limit=GetParam(me,'SameSideLimit');
LeftRewardP  =str2double(StimParam(:,strcmp(param_string,'left reward ratio')));
RightRewardP =str2double(StimParam(:,strcmp(param_string,'right reward ratio')));
Message(me,'');
if (2^(-same_side_limit))> min(Ratio*[RightRewardP LeftRewardP])
    Message(me,'same side limit will NOT be applied');
end
for i = CountedTrial+1 : MaxTrial
    random_num = rand;
    for j = 1:length(Ratio)
        if Cum_Ratio(j) <= random_num && random_num < Cum_Ratio(j+1)
            chan=j;
            break
        end
    end

    if sum([RightRewardP(chan) LeftRewardP(chan)])>1
        LeftRewardP(chan)  =LeftRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
        RightRewardP(chan) =RightRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
    end
    Cum_RewardP  =[0 cumsum([RightRewardP(chan) LeftRewardP(chan)])];
    random_num = rand;
    Port_Side(i)=0;
    Cue_Port_Side(i)=0;
    if random_num < Cum_RewardP(3)
        for j = 1:2
            if Cum_RewardP(j) <= random_num && random_num < Cum_RewardP(j+1)
                Port_Side(i)=j;
                Cue_Port_Side(i)=j;
                break
            end
        end
    elseif Cum_RewardP(3)>0
        Cum_CueP = [Cum_RewardP(3) Cum_RewardP(3)+cumsum([RightRewardP(chan) LeftRewardP(chan)])/(RightRewardP(chan)+LeftRewardP(chan))*(1-Cum_RewardP(3))];
        for j = 1:2
            if Cum_CueP(j) <= random_num && random_num < Cum_CueP(j+1)
                Cue_Port_Side(i)=j;
                break
            end
        end
    end

    if last_port_side==Port_Side(i)
        same_side_cont=same_side_cont+1;
    else
        same_side_cont=0;
    end
    while (same_side_cont+1 > same_side_limit)&& (2^(-same_side_limit))<min(Ratio*[RightRewardP LeftRewardP])
        random_num = rand;
        for j = 1:length(Ratio)
            if Cum_Ratio(j) <= random_num && random_num < Cum_Ratio(j+1)
                chan=j;
                break
            end
        end
        if sum([RightRewardP(chan) LeftRewardP(chan)])>1
            LeftRewardP(chan)  =LeftRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
            RightRewardP(chan) =RightRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
        end
        Cum_RewardP  =[0 cumsum([RightRewardP(chan) LeftRewardP(chan)])];
        random_num = rand;
        Port_Side(i)=0;
        Cue_Port_Side(i)=0;
        if random_num < Cum_RewardP(3)
            for j = 1:2
                if Cum_RewardP(j) <= random_num && random_num < Cum_RewardP(j+1)
                    Port_Side(i)=j;
                    Cue_Port_Side(i)=j;
                    break
                end
            end
        else
            Cum_CueP = [Cum_RewardP(3) Cum_RewardP(3)+cumsum([RightRewardP(chan) LeftRewardP(chan)])/(RightRewardP(chan)+LeftRewardP(chan))*(1-Cum_RewardP(3))];
            for j = 1:2
                if Cum_CueP(j) <= random_num && random_num < Cum_CueP(j+1)
                    Cue_Port_Side(i)=j;
                    break
                end
            end
        end
        if last_port_side==Port_Side(i)
            same_side_cont=same_side_cont+1;
        else
            same_side_cont=0;
        end
        if same_side_cont > MaxTrial
            message(me,'SameSideLimit ignored','error');
            SetParam(me,'SameSideLimit',inf);
            same_side_limit=inf;
        end
    end
    Schedule(i)=chan;
    OdorChannel(i)=OdrCh_List(chan);
    OdorName(i) =double(OdrNm_List{chan});
    %     VP_LED(i)=str2double(vpled_List{chan});
    last_port_side=Port_Side(i);
end

SetParam(me,'Schedule','value',Schedule);
SetParam(me,'Port_Side','value',Port_Side);
SetParam(me,'Cue_Port_Side','value',Cue_Port_Side);
% SetParam(me,'VP_LED','value',VP_LED);
SetParam(me,'OdorChannel','value',OdorChannel);
SetParam(me,'OdorName','value',OdorName);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% StimEditGUI
%		Select characteristics of the filter to create.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function StimEditGUI
toclose=findobj('Type','figure','Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);
close(toclose);
stimparamfig=figure('Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);
mainfig=findobj('Type','figure','tag',me);
main_fig_pos=get(mainfig,'pos');
thispos=get(stimparamfig,'Position');
gui_h=thispos(4)*3/4;
gui_w=thispos(3);
set(stimparamfig,'Position',[main_fig_pos(1)-30 sum(main_fig_pos([2 4]))-20-gui_h gui_w gui_h]);
StimParam=GetParam(me,'StimParam');
param_string=GetParam(me,'StimParam','user');
winstep=1/(size(StimParam,1)+4);
winheight=1/(size(StimParam,1)+5);

uicontrol(stimparamfig,'Style','text','Units','normal','FontWeight','bold','tag','stimulus param description','Position',[0 (size(StimParam,1)+3)*winstep 1 winstep], ...
    'String','Stimulus Parameters');

% Stimulus Number
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus number', ...
    'Position',[0 (size(StimParam,1)+1)*winstep .03 winheight],'String','#');
% Stimulus Name
uicontrol(stimparamfig,'Style','text','Units','normal','tag','Stimulus Name',...
    'Position',[.03 (size(StimParam,1)+1)*winstep .08 winheight*2], ...
    'String','Stimulus Name');
% Digital Out channel
uicontrol(stimparamfig,'Style','text','Units','normal','tag','Dout Channel',...
    'Position',[.115 (size(StimParam,1)+1)*winstep .08 winheight*2], ...
    'String','Dout Channel');
% Reward ratio
uicontrol(stimparamfig,'Style','text','Units','normal','tag','reward ratio',...
    'Position',[.2 (size(StimParam,1)+1)*winstep .17 winheight*2.4], ...
    'String','L-reward ratio-R (Between 0~1, No-Go: both= -1)');
% Sound ID
uicontrol(stimparamfig,'Style','text','Units','normal','tag','Sound ID',...
    'Position',[.37 (size(StimParam,1)+1)*winstep .125 winheight*2.4], ...
    'String',' Sound ID (1~5, 0:no sound)');
% Stimulus Duration
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus duration',...
    'Position',[.495 (size(StimParam,1)+1)*winstep .1 winheight*2], ...
    'String','    Duration    (sec)');
% Stimulus Probability
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus probability',...
    'Position',[.6 (size(StimParam,1)+1)*winstep .13 winheight*2], ...
    'String','    Probability    (% of trials)');
% Stimulus Name
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus name',...
    'Position',[.73 (size(StimParam,1)+1)*winstep .26 winheight], ...
    'String','stimulus name');

for i=1:size(StimParam,1)
    i_str=num2str(i);
    uicontrol(stimparamfig,'Style','text','Units','normal','tag',['stimulus number' i_str ' '], ...
        'Position',[0 (size(StimParam,1)+1-i)*winstep .03 winheight],'String',i_str);
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{1} i_str ' '], ...
        'Position',[.03 (size(StimParam,1)+1-i)*winstep .085 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,1},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{2} i_str ' '],...
        'Position',[.115 (size(StimParam,1)+1-i)*winstep .08 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,2},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{3} i_str ' '],...
        'Position',[.2 (size(StimParam,1)+1-i)*winstep .082 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,3},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{4} i_str ' '],...
        'Position',[.283 (size(StimParam,1)+1-i)*winstep .082 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,4},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{5} i_str ' '],...
        'Position',[.37 (size(StimParam,1)+1-i)*winstep .13 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,5},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{6} i_str ' '],...
        'Position',[.5 (size(StimParam,1)+1-i)*winstep .1 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,6},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{7} i_str ' '],...
        'Position',[.6 (size(StimParam,1)+1-i)*winstep .13 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,7},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{8} i_str ' '],...
        'Position',[.73 (size(StimParam,1)+1-i)*winstep .30 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,8},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
end

uicontrol(stimparamfig,'Style','push','Units','normal','tag','Apply_stimparam_change',...
    'Position',[.04 (size(StimParam,1)-i)*winstep .15 winheight], ...
    'String','Apply change','Callback',[me ' SetStimParams;']);


% Close button
uicontrol(stimparamfig,'Style','push','Units','normal','tag','close button', ...
    'Position',[.24 (size(StimParam,1)-i)*winstep .15 winheight], ...
    'String','Close','Callback','close(gcf);');
%
% % Make the background agree.
% h=findobj(stimparamfig, 'Tag','close button');
% bgcol=get(h, 'BackgroundColor');
% set(stimparamfig,'Color',bgcol);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SetStimParams
%		Set filter parameters from the GUI values entered.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function StimParam=SetStimParams
% [ud mainfig]=getUserData;
paramfig=findobj('Type','figure','Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);

StimParam=GetParam(me,'StimParam');
param_string=GetParam(me,'StimParam','user');
Ratio=[];
stim_prob_h=[];
for i=1:size(StimParam,1)
    i_str=num2str(i);
    lNoGo_flag=0;
    rNoGo_flag=0;
    for j=1:length(param_string)
        h=findobj(paramfig,'tag',[param_string{j} i_str ' ']);
        set(h,'BackgroundColor',[1 1 1]);
        if strcmp(param_string{j},'left reward ratio')
            lh=h;
            lij=[i j];
            if str2double(get(h,'String'))==-1
                lNoGo_flag=1;
                left_reward_ratio=str2double(StimParam{i,j});
                left_reward_ratio=left_reward_ratio*(left_reward_ratio>0);
            elseif str2double(get(h,'String'))>=0
                left_reward_ratio=str2double(get(h,'String'));
            else
                left_reward_ratio=str2double(StimParam{i,j});
            end
        end
        if strcmp(param_string{j},'right reward ratio')
            rh=h;
            rij=[i j];
            if str2double(get(h,'String'))==-1
                rNoGo_flag=1;
                right_reward_ratio=str2double(StimParam{i,j});
                right_reward_ratio=right_reward_ratio*(right_reward_ratio>0);
            elseif str2double(get(h,'String'))>=0
                right_reward_ratio=str2double(get(h,'String'));
            else
                right_reward_ratio=str2double(StimParam{i,j});
            end
        end
        if strcmp(param_string{j},'stimulus probability')
            jj=j;
            stim_prob_h(i)=h;
            Ratio(i)=str2num(get(h,'String'));
        end
        StimParam{i,j}=get(h,'String');
    end
    if lNoGo_flag==1 && rNoGo_flag==1
        reward_ratio= [-1 -1];
    elseif (left_reward_ratio + right_reward_ratio)>1
        reward_ratio= round([left_reward_ratio right_reward_ratio]/sum([left_reward_ratio right_reward_ratio])*100)/100;
    else
        reward_ratio= round([left_reward_ratio right_reward_ratio]*100)/100;
    end
    StimParam{lij(1),lij(2)}=num2str(reward_ratio(1));
    StimParam{rij(1),rij(2)}=num2str(reward_ratio(2));
    set(lh,'string',num2str(reward_ratio(1)));
    set(rh,'string',num2str(reward_ratio(2)));
end
Ratio=round(Ratio/sum(Ratio)*100)/100;
for i=1:size(StimParam,1)
    StimParam(i,jj)={num2str(Ratio(i))};
    set(stim_prob_h(i),'string',num2str(Ratio(i)));
end
SetParam(me,'StimParam',StimParam);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=str_sep(varargin)
% out=str_sep(input,separation_sign)
% str_sep is a function that separate the input string into several
% strings based on the separation sign(s) (in a single string), the
% default separation sign is space.
% 08/25/2002 Lung-Hao Tai
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
out = '';
if nargin > 1
    sep_sign=varargin{2};
    str=varargin{1};
elseif nargin > 0
    sep_sign=char(32);
    str=varargin{1};
else
    disp('Please specify input string');
    eval('help str_sep');
end

if (iscell(str) && ~isa(str{1},'char')) || (~isa(str,'char')&& ~iscell(str))
    disp('Input should be string or cell array of string');
    eval('help str_sep');
    return;
elseif ~isa(sep_sign,'char')
    disp('Separartion sign should be string');
    eval('help str_sep');
    return
end

if iscell(str)
    out=cell(length(str),1);
elseif isa(str,'char')
    str={str};
    out={''};
end

for cnt=1:length(out)
    str_sz=length(str{cnt});
    starts=zeros(1,str_sz);
    ends=zeros(1,str_sz);
    strs=ones(1,str_sz);
    for i=1:length(sep_sign)
        strs(find(str{cnt}==sep_sign(i)))=0;
    end

    %   find string starting point
    for i=1:str_sz
        if i==1 && strs(i)==1
            starts(i)=1;
        elseif i>1 && strs(i-1)==0 && strs(i)==1
            starts(i)=1;
        end
    end

    %   find string end point
    for i=str_sz:-1:1
        if i==str_sz && strs(i)==1
            ends(i)=1;
        elseif i<str_sz && strs(i+1)==0 && strs(i)==1
            ends(i)=1;
        end
    end

    start_ind=find(starts);
    end_ind=find(ends);
    str_ind=[start_ind; end_ind];

    % update index list
    n_ind=length(start_ind);
    for i=1:n_ind
        out{cnt,i}=str{cnt}(start_ind(i):end_ind(i));
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Seting_Str=Load_Seting_Strs
datapath=GetParam(me,'datapath');
setting_files=dir([datapath filesep me '_load_*_settings.mat']);
Seting_Str{1}='none';
if ~isempty(setting_files)
    for i=1:length(setting_files)
        str=str_sep(setting_files(i).name(strfind(setting_files(i).name,'load'):end),'_');
        Seting_Str{i+1}=str{2};
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [ud mainfig ]=getUserData
mainfig=findobj('Type','figure','tag',me);
ud=get(mainfig,'UserData');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=restore_event(varargin)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
global exper
out=0;
if nargin
    trial_events=varargin{1};
else
    trial_events=GetParam('rpbox','trial_events');
end

CountedTrial    =GetParam(me,'CountedTrial');
% dd              =GetParam(me,'DirectDelivery');
% Trial_Events    =GetParam(me,'Trial_Events','value');
% nTonePoke       =GetParam(me,'nTonePoke');
% Port_Side       =GetParam(me,'Port_Side');
% original_nTonePoke       =GetParam(me,'nTonePoke');
% SetParam(me,'nTonePoke',original_nTonePoke*0);
original_WPort_in2LastOut=SetParam(me,'WPort_in2LastOut','range',[]);
SetParam(me,'WPort_in2LastOut',original_WPort_in2LastOut.value*0);
SetParam(me,'WPort_in2LastOut','user',0);
SetParam(me,'WPort_in2LastOut','user2',0);
Result          =GetParam(me,'Result');
Trial_Events    =GetParam(me,'Trial_Events','trial');
SetParam(me,'Trial_Events','value',[],'trial',[]);
Schedule    =GetParam(me,'Schedule');
StimParam   =GetParam(me,'StimParam','value');
param_string=GetParam(me,'StimParam','user');
LeftRewardP =str2double(StimParam(:,strcmp(param_string,'left reward ratio')));
RightRewardP=str2double(StimParam(:,strcmp(param_string,'right reward ratio')));
LeftRewardP =LeftRewardP(Schedule((CountedTrial)));
RightRewardP=RightRewardP(Schedule((CountedTrial)));
Port_Side   =GetParam(me,'Port_Side');

rHit =[7 8];
lHit =[17 8];
% rAbort =[59 8;60 8];
% lAbort =[69 8;70 8];
% bAbort =[79 8;80 8];
lFalse =[4 3; 5 3 ;6 3 ;39 3;40 3;41 3];
rFalse =[14 5;15 5;16 5;36 5;37 5;38 5];
rMiss =[ 4 8; 5 8; 6 8;55 8];
lMiss =[14 8;15 8;16 8;54 8];
bMiss =[24 8;25 8;26 8];
rEW =[40 8;41 8;40 1;41 1];
lEW =[37 8;38 8;37 1;38 1];
H2Ox3=[43 8];
H2Ox2=[44 8];
rTrial=[rHit; lFalse; rMiss; rEW];
lTrial=[lHit; rFalse; lMiss; lEW];
missing_result_idx=find(Result(1:GetParam(me,'countedtrial'))==0);
end_of_trial_ind=trial_events(:,3)==512;
end_of_trial_ind=find([diff(end_of_trial_ind);end_of_trial_ind(end)]& end_of_trial_ind);
portside2=zeros(1,length(end_of_trial_ind)+1);
clear_score;

for i=1:max(length(end_of_trial_ind),CountedTrial)
    %     if i==313
    %         disp('here');
    %     end
    if i==1
        begin_of_trial_ind=1;
    elseif i<length(end_of_trial_ind)+1
        begin_of_trial_ind=end_of_trial_ind(i-1)+1;
    elseif i==length(end_of_trial_ind)+1
        begin_of_trial_ind=end_of_trial_ind(i-1)+1;
        end_of_trial_ind(i)=size(trial_events,1);
    else
        error('check counterd trial');
    end
    Event=trial_events(begin_of_trial_ind:end_of_trial_ind(i),[3 4 2 5]); % [state,chan,event time, new state]
    SetParam(me,'CountedTrial',i-1);
    Setparam('rpbox','event','user',Event);
    if Port_Side(i)~=0
        for j=1:length(Event(:,1))
            if sum(prod(double(repmat(Event(j,1:2),size(rTrial,1),1)==rTrial),2))
                if portside2(i)==0
                    portside2(i)=1; %right side port
                elseif portside2(i)==1
                elseif portside2(i)==2
                    error('can''t happen');
                end
            elseif sum(prod(double(repmat(Event(j,1:2),size(lTrial,1),1)==lTrial),2))
                if portside2(i)==0
                    portside2(i)=2; %left side port
                elseif portside2(i)==2
                elseif portside2(i)==1
                    error('can''t happen');
                end
            end
        end
    end
    update_event;
    New_Events      =GetParam(me,'Trial_Events','value');
    Trial_Events_trial    =GetParam(me,'Trial_Events','trial');
    SetParam(me,'Trial_Events','trial',[Trial_Events_trial {New_Events} ]);
    SetParam(me,'Trial_Events','value',[]);
end
% SetParam(me,'nTonePoke',original_nTonePoke);

% to fix later
exper.headfix_sound_2ac.param.wport_in2lastout=original_WPort_in2LastOut;

SetParam(me,'CountedTrial',CountedTrial);
% double check if anything goes wrong
Result2=GetParam(me,'Result');
% check if all non-processed trial is now processed
if sum(Result2((Result(1:CountedTrial)==0))==0)
    if sum(Result2((Result(1:CountedTrial)==0))==0)==1 && Result(CountedTrial)==0
        SetParam(me,'CountedTrial',CountedTrial-1);
    else
        disp('not all non-processed trial is processed');
        SetParam(me,'Result',Result);
        SetParam(me,'Trial_Events','trial',Trial_Events);
        % check if all processed trial is processed the same way
        out=3;
    end
end
if sum((Result2((Result(1:CountedTrial)~=0))==Result((Result(1:CountedTrial)~=0)))~=1)
    disp('not all processed trial is processed the same way');
    SetParam(me,'Result',Result);
    SetParam(me,'Trial_Events','trial',Trial_Events);
    out=3;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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
TnTime=GetParam(me,'ToneStepTime');
n_tones=length(Freq);
ToneAttenuation = ones(1,n_tones)*70 -SPL;
% RPFs=5e7/2^10;
RPFs = get_generic('sampling_rate');

for tn=1:n_tones-1
    if length(Freq{tn})==1
        if isempty(PP) || all(Freq{tn}== -1)
            ToneAttenuation_adj = ToneAttenuation(tn);
        else
            ToneAttenuation_adj = ToneAttenuation(tn) - ppval(PP, log10(Freq{tn}));
            % Remove any negative attenuations and replace with zero attenuation.
            ToneAttenuation_adj = ToneAttenuation_adj .* (ToneAttenuation_adj > 0);
        end
        tones{tn}  = 1 * makebeep(RPFs, ToneAttenuation_adj ,Freq{tn}, Dur(tn),3);
    else
        params={};
        for pr=1:length(Freq{tn})
            params{pr}.frequency=Freq{tn}(pr);
            params{pr}.amplitude=SPL(tn);
            params{pr}.time     =TnTime{tn}(pr);
        end
        %         tones{tn} = MakeFMToneStep(params, RPFs,FilterPath);
        tones{tn} = MakeFMToneStep(params, RPFs,'');
    end
end
% SetParam(me,'tones',tones);
out=tones;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=InitVP_Sound
RPFs = get_generic('sampling_rate');
[s, Fs]=wavread('XPding88200.wav');
%normalize s
s=s-mean(s);
% s=s/max(abs(s))/2;
[nrat,drat]=rat( RPFs / Fs );
sRPS=resample( s, nrat, drat );
vp_sound{1}=sRPS'/20;
out=vp_sound;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=reload_sounds
global tones loaded_sound
out=1;
Dur=GetParam(me,'ToneDur');
loaded_sound={tones{GetParam(me,'sound1')},tones{GetParam(me,'sound2')},tones{GetParam(me,'sound3')},tones{GetParam(me,'sound4')},tones{GetParam(me,'sound5')},...
    tones{GetParam(me,'sound6')},tones{GetParam(me,'sound7')},tones{GetParam(me,'sound8')},tones{end}};
SetParam(me,'Sound1','user',Dur(GetParam(me,'Sound1')));
SetParam(me,'Sound2','user',Dur(GetParam(me,'Sound2')));
SetParam(me,'Sound3','user',Dur(GetParam(me,'Sound3')));
SetParam(me,'Sound4','user',Dur(GetParam(me,'Sound4')));
SetParam(me,'Sound5','user',Dur(GetParam(me,'Sound5')));
SetParam(me,'Sound6','user',Dur(GetParam(me,'Sound6')));
SetParam(me,'Sound7','user',Dur(GetParam(me,'Sound7')));
SetParam(me,'Sound8','user',Dur(GetParam(me,'Sound8')));
rpbox('initrpsound');
rpbox('loadrpsound',loaded_sound);