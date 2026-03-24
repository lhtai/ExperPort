function out = Delay_Discounting(varargin)

global exper fake_rp_box inputevents output_routing OneChSound_ID OneChSound_side vp_sound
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
            restore_event(varargin{2});
        else
            restore_event;
        end

    case 'init'
        ModuleNeeds(me,{'rpbox'});

        SetParam(me,'priority','value',GetParam('rpbox','priority')+1);
        fig = ModuleFigure(me,'visible','off');

        hs = 100;
        h = 5;
        vs = 20;
        n = 0;

        param_string={'Odor Name','Dout Channel','stimulus duration','left reward ratio','right reward ratio','left reward delay','right reward delay',...
            'left reward size','right reward size','VP LED cue','stimulus probability','stimulus name'};
        StimParam={ 'A', '0', '0', '1', '0',   '0','0', '3', '2', '1','0.2','B_VPLED_N';...
                    'A', '0', '0', '0', '1',   '0','0', '3', '2', '1','0.2','G_VPLED_N';...
                    'A', '0', '0', '1', '1',   '0','0', '3', '2', '1','0.6','B_VPLED_G';...
                    'B', '0', '0', '1', '0', '0.5','0', '3', '2', '1',  '0','IDS_D';...
                    'B', '0', '0', '0', '1', '0.5','0', '3', '2', '1',  '0','IDR_A';...
                    'B', '0', '0', '1', '1', '0.5','0', '3', '2', '1',  '0','IDR_B';...
                    'C', '0', '0', '1', '0',   '1','0', '3', '2', '1',  '0','IDR_C';...
                    'C', '0', '0', '0', '1',   '1','0', '3', '2', '1',  '0','IDR_D';...
                    'C', '0', '0', '1', '1',   '1','0', '3', '2', '1',  '0','L_no_odor';...
                    'D', '0', '0', '1', '0',   '2','0', '3', '2', '1',  '0','L_no_odor';...
                    'D', '0', '0', '0', '1',   '2','0', '3', '2', '1',  '0','R_no_odor';...
                    'D', '0', '0', '1', '1',   '2','0', '3', '2', '1',  '0','R_no_odor';...
                    'E', '0', '0', '1', '0',   '4','0', '3', '2', '1',  '0','L_no_odor';...
                    'E', '0', '0', '0', '1',   '4','0', '3', '2', '1',  '0','L_no_odor';...
                    'E', '0', '0', '1', '1',   '4','0', '3', '2', '1',  '0','R_no_odor';};
        InitParam(me,'StimParam','value',StimParam,'user',param_string);
        Str        = StimParam(:,strcmp(param_string,'stimulus name'))';

        ScriptList={'none','pseudorandom delay','progressive delay'};
        InitParam(me,'update_plot_flag','value',0);
        InitParam(me,'n_LR_switch','value',0);
        InitParam(me,'Hit_Streak','value',0);
        InitParam(me,'MaxTrial','value',2501);

        n=n+.2;
        InitParam(me,'TotalScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'TotalScore','label','Total Score','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftScore','label','Left Score','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightScore','label','Right Score','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'rWaterValveDur','ui','edit','value',.076,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'rWaterValveDur','label','R_WaterV_Dur','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'BlockLength','ui','edit','value',200,'pos',[h+hs*5.13 n*vs hs*.2 vs]);
        SetParamUI(me,'BlockLength','label','Block+-','labelpos',[0 0 hs*.2 0]);
        InitParam(me,'BlockLength_jitter','ui','edit','value',0,'pos',[h+hs*5.85 n*vs hs*.2 vs]);
        SetParamUI(me,'BlockLength_jitter','label','length','labelpos',[0 0 hs*.12 0]);
        InitParam(me,'UseRewardDelayLED','ui','checkbox','value',1,'pref',0,'pos',[h+hs*6.73 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'UseRewardDelayLED','label','','string','RewardDelayLED','BackgroundColor',[1 1 .5]);
        InitParam(me,'n_Short_Block','ui','edit','value',200,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'n_Short_Block','label','n_Short Block','labelpos',[0 0 hs*.45 0]);

        n=n+1;
        InitParam(me,'RecentScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'RecentScore','label','Recent Score =>','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'rLeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'rLeftScore','label','rLeftScore','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'rRightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'rRightScore','label','rRightScore','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'lWaterValveDur','ui','edit','value',.082,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'lWaterValveDur','label','L_WaterV_Dur','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'DelayOdor','ui','checkbox','value',1,'pref',0,'pos',[h+hs*5.13 n*vs hs*.75 vs]);
        SetParamUI(me,'DelayOdor','label','','string','Delay Odor','labelpos',[-10 0 -hs*.74 0]);
        InitParam(me,'Deliver_Full_Stim','ui','checkbox','value',0,'pref',0,'pos',[h+hs*5.86 n*vs hs*.79 vs]);
        SetParamUI(me,'Deliver_Full_Stim','label','','string','Full odor dur','labelpos',[-10 0 -hs*.78 0]);
        InitParam(me,'GracePokeOutTime','ui','edit','value',150,'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'GracePokeOutTime','label','Grace PO time (ms)','labelpos',[0 0 hs*.74 0]);
        InitParam(me,'n_Long_Block','ui','edit','value',10,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'n_Long_Block','label','n_Long Block','labelpos',[0 0 hs*.45 0]);

        n=n+1;
        InitParam(me,'ValidScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'ValidScore','label','Valid Score','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftHit','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftHit','label','Left Hit','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightHit','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightHit','label','Right Hit','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'ValidOdorPokeDur','ui','edit','value',0.05,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'ValidOdorPokeDur','label','ValidPokeDur(s)','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'OdorDelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*5.13 n*vs hs*.36 vs]);
        SetParamUI(me,'OdorDelaySchedule','label','Odor Delay (ms)','labelpos',[0 0 hs*.64 0]);
        InitParam(me,'RewardDelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'RewardDelaySchedule','label','Reward Delay (ms)','labelpos',[0 0 hs*.74 0]);
        InitParam(me,'n_Cued_Short_Block','ui','edit','value',10,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'n_Cued_Short_Block','label','n_Cued short block','labelpos',[0 0 hs*.67 0]);

        n=n+1;
        InitParam(me,'LastOdorPokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'LastOdorPokeDur','label','Last TnPokeDur','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftMiss','label','Left Miss','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightMiss','label','Right Miss','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'WaterAvailDur','ui','edit','value',3,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'WaterAvailDur','label','WaterAvailDur(s','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'maxOdorDelay','ui','edit','value',100,'pos',[h+hs*5.13 n*vs hs*.36 vs]);
        SetParamUI(me,'maxOdorDelay','label','maxOdorDelay (ms)','labelpos',[0 0 hs*.64 0]);
        InitParam(me,'maxRewardDelay','ui','edit','value',150,'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'maxRewardDelay','label','maxRewardDelay(ms)','labelpos',[0 0 hs*.74 0]);
        InitParam(me,'n_Cued_LongBlock_Trial','ui','edit','value',10,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'n_Cued_LongBlock_Trial','label','n_Cued LB trial','labelpos',[0 0 hs*.65 0]);

        n=n+1;
        InitParam(me,'FirstOdorPokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'FirstOdorPokeDur','label','C1PokeDur (ms)','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftFalse','label','Left False','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightFalse','label','Right False','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RecentHistory','ui','edit','value',20,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'RecentHistory','label','Recent History','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'minOdorDelay','ui','edit','value',50,'pos',[h+hs*5.13 n*vs hs*.36 vs]);
        SetParamUI(me,'minOdorDelay','label','minOdorDelay (ms)','labelpos',[0 0 hs*.64 0]);
        InitParam(me,'minRewardDelay','ui','edit','value',50,'pos',[h+hs*6.73 n*vs hs*.36 vs]);
        SetParamUI(me,'minRewardDelay','label','minRewardDelay (ms)','labelpos',[0 0 hs*.74 0]);
        InitParam(me,'p_Cued_Switch','ui','edit','value',100,'user',0,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'p_Cued_Switch','label','% Cued Switch','labelpos',[0 0 hs*.65 0]);

        n=n+1;
        InitParam(me,'CountedTrial','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'CountedTrial','label','Counted Trial','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'LeftAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftAbort','label','Left Abort','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightAbort','label','Right Abort','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'ITI','ui','edit','value',5,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'ITI','label','ITI (sec)','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'UseMinOdorDelay','ui','checkbox','value',1,'pref',0,'pos',[h+hs*5.13 n*vs hs*1.43 vs]);
        SetParamUI(me,'UseMinOdorDelay','label','','string','OdorDelay=minOdorDelay','labelpos',[-10 0 -hs*1.42 0]);
        InitParam(me,'UseMinRewardDelay','ui','checkbox','value',1,'pref',0,'pos',[h+hs*6.73 n*vs hs*1.57 vs]);
        SetParamUI(me,'UseMinRewardDelay','label','','string','RwdDelay=minRewardDelay','labelpos',[-10 0 -hs*1.56 0]);
        InitParam(me,'SameSideLimit','ui','edit','value',3,'pos',[h+hs*8.35 n*vs hs*.25 vs]);
        SetParamUI(me,'SameSideLimit','label','SameSideLimit','labelpos',[0 0 hs*.5 0]);

        n=n+1;
        InitParam(me,'Trial_limit','ui','edit','value',2450,'range',[.5 inf],'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'Trial_limit','label','Stop Exp@trial #','background',[1 .7 .7],'labelbackground',[1 .7 .7],'labelpos',[-3 0 hs*.48 0]);
        InitParam(me,'LeftEarlyWithdraw','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'LeftEarlyWithdraw','label','lErlyWthdrw','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'RightEarlyWithdraw','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'RightEarlyWithdraw','label','rErlyWthdrw','labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'IRI','ui','edit','value',.1,'pos',[h+hs*3.7 n*vs hs*.38 vs]);
        SetParamUI(me,'IRI','label','I-Rwd-I (sec)','labelpos',[0 0 hs*.44 0]);
        InitParam(me,'L_H2O_port','ui','popupmenu','list',[0 2 4],'value',2,'pref',1,'pos',[h+hs*5.13 n*vs hs*.33 vs]);
        SetParamUI(me,'L_H2O_port','label','L-H2OPort-R','labelpos',[0 0 hs*.31 -3],'labelbackground',[0 1 1]);
        InitParam(me,'R_H2O_port','ui','popupmenu','list',[0 2 4],'value',3,'pref',1,'pos',[h+hs*6.23 n*vs hs*.33 vs]);
        SetParamUI(me,'R_H2O_port','label','','labelpos',[0 0 hs*-.32 0]);
        InitParam(me,'TimeOut','ui','edit','value',4,'pos',[h+hs*6.73 n*vs hs*.35 vs]);
        SetParamUI(me,'TimeOut','label','Timeout(s)','BackgroundColor',[1 1 .5],'labelbackground',[1 1 .5],'labelpos',[0 0 hs*.4 0]);
        InitParam(me,'UseTimeOutLED','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.79 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'UseTimeOutLED','label','','string','Timeout LED','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*1.19 0]);
        InitParam(me,'Miss_TimeOutLED','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*8.65 (n+0.05)*vs hs*.425 vs]);
        SetParamUI(me,'Miss_TimeOutLED','label','','string','miss','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.415 0]);
        InitParam(me,'False_TimeOutLED','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*9.06 (n+0.05)*vs hs*.45 vs]);
        SetParamUI(me,'False_TimeOutLED','label','','string','false','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.44 0]);
        InitParam(me,'Abort_TimeOutLED','ui','radiobutton','value',0,'pref',0,'pos',[h+hs*9.5 (n+0.05)*vs hs*0.45 vs]);
        SetParamUI(me,'Abort_TimeOutLED','label','','string','abort','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.44 0]);

        n=n+1;
        InitParam(me,'H2O_limit','ui','edit','value',3600,'range',[.5 inf],'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'H2O_limit','label','<H2O-->Stop Exp','background',[1 .7 .7],'labelbackground',[1 .7 .7],'labelpos',[-3 0 hs*.48 0]);
        InitParam(me,'leftH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*1.37 n*vs hs*.38 vs]);
        SetParamUI(me,'leftH2OReward','label','l_H2O','background',[0 1 1],'labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'DeliverLeftH2O','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.12 n*vs hs*.3 vs]);
        SetParamUI(me,'DeliverLeftH2O','String','0','label','','background',[0 .5 1],'labelpos',[-10 0 -hs*.29 0]);
        InitParam(me,'rightH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*2.54 n*vs hs*.38 vs]);
        SetParamUI(me,'rightH2OReward','label','r_H2O','background',[0 1 1],'labelpos',[-5 0 hs*.26 0]);
        InitParam(me,'DeliverRightH2O','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*3.28 n*vs hs*.3 vs]);
        SetParamUI(me,'DeliverRightH2O','String','0','label','','background',[0 .5 1],'labelpos',[-10 0 -hs*.29 0]);

        InitParam(me,'L_H2O_size','ui','disp','value',1,'pref',0,'pos',[h+hs*5.13 n*vs hs*.33 vs]);
        SetParamUI(me,'L_H2O_size','label','L- H2O size -R','labelpos',[-8 2 hs*.39 -2],'labelbackground',[0 1 1]);
        InitParam(me,'R_H2O_size','ui','disp','value',3,'pref',0,'pos',[h+hs*6.23 n*vs hs*.33 vs]);
        SetParamUI(me,'R_H2O_size','label','','labelpos',[0 0 hs*-.32 0]);
        InitParam(me,'AdaptiveTimeOut','ui','checkbox','value',0,'pref',0,'pos',[h+hs*6.73 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'AdaptiveTimeOut','label','','string','Adaptive Timeout','BackgroundColor',[1 1 .5]);
        InitParam(me,'UseShortTimeOut','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.79 (n+0.05)*vs hs*1.2 vs]);
        SetParamUI(me,'UseShortTimeOut','label','','string','Short Timeout','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*1.19 0]);
        InitParam(me,'Miss_ShortTimeOut','ui','radiobutton','value',0,'pref',0,'pos',[h+hs*8.65 (n+0.05)*vs hs*.425 vs]);
        SetParamUI(me,'Miss_ShortTimeOut','label','','string','miss','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.415 0]);
        InitParam(me,'False_ShortTimeOut','ui','radiobutton','value',0,'pref',0,'pos',[h+hs*9.06 (n+0.05)*vs hs*.45 vs]);
        SetParamUI(me,'False_ShortTimeOut','label','','string','false','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.44 0]);
        InitParam(me,'Abort_ShortTimeOut','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*9.5 (n+0.05)*vs hs*0.45 vs]);
        SetParamUI(me,'Abort_ShortTimeOut','label','','string','abort','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*.44 0]);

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
        InitParam(me,'TrackAbort','ui','checkbox','value',0,'pref',0,'pos',[h+hs*9.2 n*vs hs*0.75 vs]);
        SetParamUI(me,'TrackAbort','label','','string','TrackAbort','BackgroundColor',[1 1 .5],'labelpos',[-10 0 -hs*0.74 0]);

        n=n+1.2;
        % message box
        uicontrol(fig,'tag','message','style','edit','enable','inact','horiz','left','pos',[h n*vs hs*2.5 vs]);
        InitParam(me,'ChangeSchedule','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5 n*vs hs*.75 vs]);
        SetParamUI(me,'ChangeSchedule','label','','string','New Schedule','BackgroundColor',[1 1 0],'labelpos',[-10 0 -hs*.74 0]);
        InitParam(me,'StimEditGUI','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*6 n*vs hs*.75 vs]);
        SetParamUI(me,'StimEditGUI','label','','string','Edit Stimuli','BackgroundColor',[0 1 0],'labelpos',[-10 0 -hs*.74 0]);
        InitParam(me,'UseScriptTrialLimit','ui','checkbox','value',1,'pref',0,'pos',[h+hs*8.3 n*vs hs*1.37 vs]);
        SetParamUI(me,'UseScriptTrialLimit','label','','string','Use_TrialLimit_in_script','background',[1 .7 .7],'labelpos',[-10 0 -hs*1.36 0]);

        n=n+1.2;
        InitParam(me,'Stim_Disp','ui','disp','user',Str,'value',Str{1},'pref',0,'pos',[h n*vs hs*1.25 vs]);
        SetParamUI(me,'Stim_Disp','label','','HorizontalAlignment','Left','labelpos',[-10 0 -hs*1.24 0]);
        InitParam(me,'PlotAxes_Back','value',0,'user',0);
        InitParam(me,'PlotAxes_Forward','value',0,'user',0);
        InitParam(me,'SetPlotAxes_Back2Start','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.3 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back2Start','label','','string','|<<','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Back','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back','label','','string','<','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Default','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*6 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Default','label','','string','< reset >','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Forward','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*8.5 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward','label','','string','>','labelpos',[-10 0 -hs*.49 0]);
        InitParam(me,'SetPlotAxes_Forward2End','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*9 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward2End','label','','string','>>|','labelpos',[-10 0 -hs*.49 0]);

        InitParam(me,'Trial_Events','value',[],'trial',[]);

        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        InitParam(me,'OdorChannel','value',BlankSchedule);
        InitParam(me,'OdorName','value',BlankSchedule);
        InitParam(me,'Schedule','value',BlankSchedule);
        InitParam(me,'OdorSchedule','value',BlankSchedule);
        InitParam(me,'OdorDelaySchedule','user',BlankSchedule);
        InitParam(me,'RewardDelaySchedule','user',BlankSchedule);
        InitParam(me,'LeftRewardDelaySchedule','value',BlankSchedule);
        InitParam(me,'RightRewardDelaySchedule','value',BlankSchedule);
        InitParam(me,'LeftRewardSizeSchedule','value',BlankSchedule);
        InitParam(me,'RightRewardSizeSchedule','value',BlankSchedule);
        InitParam(me,'Port_Side','value',BlankSchedule);
        InitParam(me,'Chosen_Port_Side','value',BlankSchedule);
        InitParam(me,'VP_LED','value',BlankSchedule);
        InitParam(me,'Result','value',BlankSchedule);
        InitParam(me,'OdorPokeDur','value',BlankSchedule);
        InitParam(me,'nTonePoke','value',BlankSchedule);
        InitParam(me,'WPort_in2LastOut','value',BlankSchedule,'user',0);
        InitParam(me,'WPort_in2_2ndLastOut','value',BlankSchedule);
        
        RP = rpbox('getstatemachine');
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
        figure_property=get(fig);
        if isfield(figure_property,'PaperPositionMode')
            set(fig,'PaperPositionMode','auto');
        end
        set(fig,'pos',[140 100 hs*10 (n+26)*vs],'visible','on');
        update_plot;
        
        vp_sound=InitVP_Sound;
        rpbox('initrpsound');
        rpbox('loadrpsound',vp_sound,1+OneChSound_ID,OneChSound_side);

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
        SetParam(me,'Schedule','value',BlankSchedule);
        SetParam(me,'OdorChannel','value',BlankSchedule);
        SetParam(me,'OdorName','value',BlankSchedule);
        SetParam(me,'Port_Side','value',BlankSchedule);
        SetParam(me,'Chosen_Port_Side','value',BlankSchedule);
        SetParam(me,'VP_LED','value',BlankSchedule);
        SetParam(me,'Result','value',BlankSchedule);
        SetParam(me,'OdorPokeDur','value',BlankSchedule);
        SetParam(me,'nTonePoke','value',BlankSchedule);
        SetParam(me,'OdorSchedule','value',BlankSchedule);
        SetParam(me,'OdorDelaySchedule','user',BlankSchedule);
        SetParam(me,'RewardDelaySchedule','user',BlankSchedule);
        SetParam(me,'LeftRewardDelaySchedule','value',BlankSchedule);
        SetParam(me,'RightRewardDelaySchedule','value',BlankSchedule);
        SetParam(me,'WPort_in2LastOut','value',BlankSchedule,'user',0);
        SetParam(me,'WPort_in2_2ndLastOut','value',BlankSchedule);
        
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
        Message('control','');

    case {'lwatervalvedur' 'rwatervalvedur'}
        RP = rpbox('getstatemachine');
        [state_matrix rdd vpd stm_dur]=state_transition_matrix;
        RP = SetScheduledWaves(RP,[0 6  -1 -1 0     rdd .01 .01;
                                   1 6  -1 -1 0     vpd .01 .01;
                                   2 6  -1 -1 0 stm_dur .01 .01]);  %sched_wave for fixed stimulus duration
        RP = rpbox('setstatemachine', RP);
        RPbox('send_matrix',state_matrix);

    case {'init_schedule','changeschedule'}
        change_schedule;
        if ~getparam('rpbox','run')
            RP = rpbox('getstatemachine');
            [state_matrix rdd vpd stm_dur]=state_transition_matrix;
            RP = SetScheduledWaves(RP,[0 6  -1 -1 0     rdd .01 .01;
                                       1 6  -1 -1 0     vpd .01 .01;
                                       2 6  -1 -1 0 stm_dur .01 .01]);  %sched_wave for fixed stimulus duration
            RP = rpbox('setstatemachine', RP);
            RPbox('send_matrix',state_matrix);
        end
        update_plot;

    case 'setplotaxes_back2start'
        SetParam(me,'PlotAxes_Back',GetParam(me,'MaxTrial'));
        update_plot;
    case 'setplotaxes_back'
        SetParam(me,'PlotAxes_Back',GetParam(me,'PlotAxes_Back')+50);
        update_plot;
    case 'setplotaxes_default'
        SetParam(me,'PlotAxes_Back',0);
        SetParam(me,'PlotAxes_Forward',0);
        update_plot;
    case 'setplotaxes_forward'
        SetParam(me,'PlotAxes_Forward',GetParam(me,'PlotAxes_Forward')+50);
        update_plot;
    case 'setplotaxes_forward2end'
        SetParam(me,'PlotAxes_Forward',GetParam(me,'MaxTrial'));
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
        Result          =GetParam(me,'Result');
        New_Events      =GetParam(me,'Trial_Events','value');
        Trial_Events    =GetParam(me,'Trial_Events','trial');
        RightHit=GetParam(me,'RightHit');
        LeftHit=GetParam(me,'LeftHit');
        RightAbort=GetParam(me,'RightAbort');
        LeftAbort=GetParam(me,'LeftAbort');
        RightMiss=GetParam(me,'RightMiss');
        LeftMiss=GetParam(me,'LeftMiss');
        RightFalse=GetParam(me,'RightFalse');
        LeftFalse=GetParam(me,'LeftFalse');
        Port_Side       =GetParam(me,'Port_Side');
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

        SetParam(me,'TotalScore',str2double(sprintf('%0.4g',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse+RightAbort+LeftAbort))));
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

        OdorSchedule=GetParam(me,'OdorSchedule');
        Schedule=GetParam(me,'Schedule');
        OdorChannel = GetParam(me,'OdorChannel');
        OdorName = GetParam(me,'OdorName');
        VP_LED = GetParam(me,'VP_LED');
        if (GetParam(me,'False_Correction')&& Result(CountedTrial)==2)||(GetParam(me,'Miss_Correction')&& Result(CountedTrial)==3)||...
                (GetParam(me,'Abort_Correction')&& Result(CountedTrial)==4)
            Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
            RewardDelaySchedule=     GetParam(me,'RewardDelaySchedule','user');
            LeftRewardDelaySchedule=GetParam(me,'LeftRewardDelaySchedule');
            RightRewardDelaySchedule=GetParam(me,'RightRewardDelaySchedule');
            LeftRewardSizeSchedule=GetParam(me,'LeftRewardSizeSchedule');
            RightRewardSizeSchedule=GetParam(me,'RightRewardSizeSchedule');
            RewardDelaySchedule(CountedTrial+Delay_correction)=RewardDelaySchedule(CountedTrial);
            LeftRewardDelaySchedule(CountedTrial+Delay_correction)=LeftRewardDelaySchedule(CountedTrial);
            RightRewardDelaySchedule(CountedTrial+Delay_correction)=RightRewardDelaySchedule(CountedTrial);
            LeftRewardSizeSchedule(CountedTrial+Delay_correction)=LeftRewardSizeSchedule(CountedTrial);
            RightRewardSizeSchedule(CountedTrial+Delay_correction)=RightRewardSizeSchedule(CountedTrial);
            Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
            Port_Side(CountedTrial+Delay_correction)=pts;
            OdorChannel(CountedTrial+Delay_correction)=OdorChannel(CountedTrial);
            OdorName(CountedTrial+Delay_correction) =OdorName(CountedTrial);
            OdorSchedule(CountedTrial+Delay_correction)=OdorSchedule(CountedTrial);
            VP_LED(CountedTrial+Delay_correction)=VP_LED(CountedTrial);
            SetParam(me,'OdorSchedule',OdorSchedule);
            SetParam(me,'Schedule',Schedule);
            SetParam(me,'Port_Side',Port_Side);
            SetParam(me,'VP_LED',VP_LED);
            SetParam(me,'OdorChannel',OdorChannel);
            SetParam(me,'OdorName',OdorName);
            SetParam(me,'RewardDelaySchedule','user',RewardDelaySchedule);
            SetParam(me,'LeftRewardDelaySchedule',LeftRewardDelaySchedule);
            SetParam(me,'RightRewardDelaySchedule',RightRewardDelaySchedule);
            SetParam(me,'LeftRewardSizeSchedule',LeftRewardSizeSchedule);
            SetParam(me,'RightRewardSizeSchedule',RightRewardSizeSchedule);
       end

        % adaptive timeout
        if Getparam(me,'AdaptiveTimeOut') && CountedTrial>20
            performance_index=[-1 .5  .6  .65 .7 .75  .8 .85 .9];
            suggested_timeout=[ 2 2.5  3  3.5  4  4.5  5  6   7];
            Setparam(me,'TimeOut',suggested_timeout(find(GetParam(me,'ValidScore')>performance_index, 1, 'last' )));
        end

        RP = rpbox('getstatemachine');
        [state_matrix rdd vpd stm_dur]=state_transition_matrix;
        %       ID IN_EVENT_COL OUT_EVENT_COL DIO_LINE SOUND_TRIG PREAMBLE SUSTAIN REFRACTION
        RP = SetScheduledWaves(RP,[0 6  -1 -1 0     rdd .01 .01;
                                   1 6  -1 -1 0     vpd .01 .01;
                                   2 6  -1 -1 0 stm_dur .01 .01]);  %sched_wave for fixed stimulus duration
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
                (GetParam(me,'lefth2oreward')+GetParam(me,'righth2oreward')) > GetParam(me,'H2O_limit')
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
        if ismember(cScrpt,2) % pseudo-radom delay
            BlockLength=GetParam(me,'blocklength');
            StimParam=getparam(me,'stimparam');
            param_string=GetParam(me,'StimParam','user');
            stim_prob_idx=find(strcmp(param_string,'stimulus probability'));
            if CountedTrial>BlockLength*5
                CountedTrial=round(mod(CountedTrial,BlockLength*5));
            end             
            if CountedTrial<BlockLength*1
                if BlockLength>=20 && CountedTrial<=10 && ~strcmp(StimParam(1,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(1,stim_prob_idx)={'0.6'};
                        StimParam(2,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>10 && ~strcmp(StimParam(3,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(1,stim_prob_idx)={'0.2'};
                        StimParam(2,stim_prob_idx)={'0.2'};
                        StimParam(3,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(3,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(1,stim_prob_idx)={'0.2'};
                        StimParam(2,stim_prob_idx)={'0.2'};
                        StimParam(3,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*1 && CountedTrial<BlockLength*2
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*1) && ~strcmp(StimParam(13,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(13,stim_prob_idx)={'0.6'};
                        StimParam(14,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*1) && ~strcmp(StimParam(15,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(13,stim_prob_idx)={'0.2'};
                        StimParam(14,stim_prob_idx)={'0.2'};
                        StimParam(15,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(15,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(13,stim_prob_idx)={'0.2'};
                        StimParam(14,stim_prob_idx)={'0.2'};
                        StimParam(15,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*2 && CountedTrial<BlockLength*3
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*2) && ~strcmp(StimParam(4,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(4,stim_prob_idx)={'0.6'};
                        StimParam(5,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*2) && ~strcmp(StimParam(6,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(4,stim_prob_idx)={'0.2'};
                        StimParam(5,stim_prob_idx)={'0.2'};
                        StimParam(6,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(6,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(4,stim_prob_idx)={'0.2'};
                        StimParam(5,stim_prob_idx)={'0.2'};
                        StimParam(6,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*3 && CountedTrial<BlockLength*4
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*3) && ~strcmp(StimParam(10,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(10,stim_prob_idx)={'0.6'};
                        StimParam(11,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*3) && ~strcmp(StimParam(12,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(10,stim_prob_idx)={'0.2'};
                        StimParam(11,stim_prob_idx)={'0.2'};
                        StimParam(12,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(12,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(10,stim_prob_idx)={'0.2'};
                        StimParam(11,stim_prob_idx)={'0.2'};
                        StimParam(12,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*4 && CountedTrial<BlockLength*5
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*4) && ~strcmp(StimParam(7,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(7,stim_prob_idx)={'0.6'};
                        StimParam(8,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*4) && ~strcmp(StimParam(9,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(7,stim_prob_idx)={'0.2'};
                        StimParam(8,stim_prob_idx)={'0.2'};
                        StimParam(9,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(9,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(7,stim_prob_idx)={'0.2'};
                        StimParam(8,stim_prob_idx)={'0.2'};
                        StimParam(9,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            end
        elseif ismember(cScrpt,3) % Short==>Long delay
            BlockLength=GetParam(me,'blocklength');
            StimParam=getparam(me,'stimparam');
            param_string=GetParam(me,'StimParam','user');
            stim_prob_idx=find(strcmp(param_string,'stimulus probability'));
            if CountedTrial>BlockLength*5
                CountedTrial=round(mod(CountedTrial,BlockLength*5));
            end             
            if CountedTrial<BlockLength*1
                if BlockLength>=20 && CountedTrial<=10 && ~strcmp(StimParam(1,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(1,stim_prob_idx)={'0.6'};
                        StimParam(2,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>10 && ~strcmp(StimParam(3,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(1,stim_prob_idx)={'0.2'};
                        StimParam(2,stim_prob_idx)={'0.2'};
                        StimParam(3,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(3,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(1,stim_prob_idx)={'0.2'};
                        StimParam(2,stim_prob_idx)={'0.2'};
                        StimParam(3,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*1 && CountedTrial<BlockLength*2
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*1) && ~strcmp(StimParam(4,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(4,stim_prob_idx)={'0.6'};
                        StimParam(5,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*1) && ~strcmp(StimParam(6,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(4,stim_prob_idx)={'0.2'};
                        StimParam(5,stim_prob_idx)={'0.2'};
                        StimParam(6,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(15,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(4,stim_prob_idx)={'0.2'};
                        StimParam(5,stim_prob_idx)={'0.2'};
                        StimParam(6,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*2 && CountedTrial<BlockLength*3
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*2) && ~strcmp(StimParam(7,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(7,stim_prob_idx)={'0.6'};
                        StimParam(8,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*2) && ~strcmp(StimParam(9,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(7,stim_prob_idx)={'0.2'};
                        StimParam(8,stim_prob_idx)={'0.2'};
                        StimParam(9,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(9,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(7,stim_prob_idx)={'0.2'};
                        StimParam(8,stim_prob_idx)={'0.2'};
                        StimParam(9,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*3 && CountedTrial<BlockLength*4
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*3) && ~strcmp(StimParam(10,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(10,stim_prob_idx)={'0.6'};
                        StimParam(11,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*3) && ~strcmp(StimParam(12,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(10,stim_prob_idx)={'0.2'};
                        StimParam(11,stim_prob_idx)={'0.2'};
                        StimParam(12,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(12,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(10,stim_prob_idx)={'0.2'};
                        StimParam(11,stim_prob_idx)={'0.2'};
                        StimParam(12,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            elseif CountedTrial>=BlockLength*4 && CountedTrial<BlockLength*5
                if BlockLength>=20 && CountedTrial<=(10+BlockLength*4) && ~strcmp(StimParam(13,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(13,stim_prob_idx)={'0.6'};
                        StimParam(14,stim_prob_idx)={'0.4'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength>=20 && CountedTrial>(10+BlockLength*4) && ~strcmp(StimParam(15,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(13,stim_prob_idx)={'0.2'};
                        StimParam(14,stim_prob_idx)={'0.2'};
                        StimParam(15,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                elseif BlockLength<20
                    if ~strcmp(StimParam(9,stim_prob_idx),'0.6')
                        StimParam(1:end,stim_prob_idx)={'0'};
                        StimParam(13,stim_prob_idx)={'0.2'};
                        StimParam(14,stim_prob_idx)={'0.2'};
                        StimParam(15,stim_prob_idx)={'0.6'};
                        Setparam(me,'StimParam',StimParam);
                        change_schedule_flag=1;
                    end
                end
            end
        end
        if change_schedule_flag
            change_schedule;
            PortSide=GetParam(me,'Port_Side');
            if PortSide(1)==0
                PortSide(1)=PortSide(find(PortSide,1));
            end
            if PortSide(CountedTrial+1)==0
                PortSide(CountedTrial+1)=PortSide(CountedTrial+find(PortSide(CountedTrial+1:end),1));
            end
            SetParam(me,'Port_Side',PortSide);
            if ~getparam('rpbox','run')
                RP = rpbox('getstatemachine');
                [state_matrix rdd vpd stm_dur]=state_transition_matrix;
                RP = SetScheduledWaves(RP,[0 6  -1 -1 0     rdd .01 .01;
                                           1 6  -1 -1 0     vpd .01 .01;
                                           2 6  -1 -1 0 stm_dur .01 .01]);  %sched_wave for fixed stimulus duration
                RP = rpbox('setstatemachine', RP);
                RPbox('send_matrix',state_matrix);
            end
            update_plot;
        end

    case 'load'
        Result=GetParam(me,'result');
        n_missing_results=sum(Result(1:GetParam(me,'countedtrial'))==0);
        if n_missing_results
            str=[num2str(n_missing_results) ' missing results, Do you want to re-analyze the data?'];
            ButtonName = questdlg(str,'re-analyze trial_events data','Yes','No','No');
            if strcmp(ButtonName,'Yes')
                SetParam(me,'LastOdorPokeDur',0);
                SetParam(me,'TotalScore',0);
                SetParam(me,'RecentScore',0);
                SetParam(me,'rLeftScore',0);
                SetParam(me,'rRightScore',0);
                SetParam(me,'LeftScore',0);
                SetParam(me,'LeftHit',0);
                SetParam(me,'LeftMiss',0);
                SetParam(me,'LeftFalse',0);
                SetParam(me,'LeftAbort',0);
                SetParam(me,'RightScore',0);
                SetParam(me,'RightHit',0);
                SetParam(me,'RightMiss',0);
                SetParam(me,'RightFalse',0);
                SetParam(me,'RightAbort',0);
                eval([me '(''restore_event'');']);
            end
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
            prompt={'Enter a name for setting file'};
            name='Select setting file name';
            numlines=1;
            defaultanswer={'mousename'};
            answer=inputdlg(prompt,name,numlines,defaultanswer);
            if ~isempty(answer)
                save([getparam(me,'datapath') filesep me '_load_' answer{1} '_settings.mat'],'mouse_settings');
                SetParam(me,'LoadMouseSetting','list',Load_Seting_Strs);
            else
                return;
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

    case 'deliverlefth2o'
        wvd=GetParam(me,'lWaterValveDur');
        rpbox('bit',log2(left1water),1);
        pause(wvd);
        rpbox('bit',log2(left1water),0);
        message(me,['Left Valve Opened ' num2str(wvd) ' Sec'],'cyan');
        SetParamUI(me,'DeliverLeftH2O','String',num2str(str2double(GetParamUI(me,'DeliverLeftH2O','String'))+1));

    case 'deliverrighth2o'
        wvd=GetParam(me,'rWaterValveDur');
        rpbox('bit',log2(right1water),1);
        pause(wvd);
        rpbox('bit',log2(right1water),0);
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
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [state_matrix rdd vpd stm_dur]=state_transition_matrix
% varargin={vpd,wad,pts,tnd,tmo}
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
c1l=center1led*1;
CountedTrial = GetParam(me,'CountedTrial')+1;
vpd=GetParam(me,'ValidOdorPokeDur');
if vpd < 0.001 % vpd has to be larger than the sampling reate of RPDevice
    vpd=0.001;  % sec
end
wad=GetParam(me,'WaterAvailDur');
Port_Side=GetParam(me,'Port_Side');
pts=Port_Side(CountedTrial);         % water port_side 1:Right, 2:Left, 3:Both
OdorSchedule=GetParam(me,'OdorSchedule');
OdorDelaySchedule=       GetParam(me,'OdorDelaySchedule','user');
RewardDelaySchedule=     GetParam(me,'RewardDelaySchedule','user');
LeftRewardDelaySchedule= GetParam(me,'LeftRewardDelaySchedule');
RightRewardDelaySchedule=GetParam(me,'RightRewardDelaySchedule');
LeftRewardSizeSchedule=  GetParam(me,'LeftRewardSizeSchedule');
RightRewardSizeSchedule= GetParam(me,'RightRewardSizeSchedule');

StimParam   =GetParam(me,'StimParam','value');
param_string=GetParam(me,'StimParam','user');
LeftRewardP  =str2double(StimParam(:,strcmp(param_string,'left reward ratio')));
RightRewardP =str2double(StimParam(:,strcmp(param_string,'right reward ratio')));

lrs=[46 45 44 43]; % state for 4,3,2,1 drop of left water
lrs=lrs(LeftRewardSizeSchedule(CountedTrial));
rrs=[50 49 48 47]; % state for 4,3,2,1 drop of right water
rrs=rrs(RightRewardSizeSchedule(CountedTrial));

LeftRewardP=LeftRewardP(OdorSchedule(CountedTrial));
RightRewardP=RightRewardP(OdorSchedule(CountedTrial));
if LeftRewardP==-1 && RightRewardP==-1
    pts=-1;         % water port_side -1:No-Go 1:Right, 2:Left, 3:Both
end
lrd=max(LeftRewardDelaySchedule(CountedTrial),0.001);
rrd=max(RightRewardDelaySchedule(CountedTrial),0.001);
% if GetParam(me,'UseMinRewardDelay')
%     rdd=GetParam(me,'minRewardDelay')/1000;
% else
%     DelayTau = 2.5;
%     DelayMin = GetParam(me,'minRewardDelay')/1000;
%     DelayMax = GetParam(me,'maxRewardDelay')/1000;
%     x=DelayMin+DelayMax;
%     while x>(DelayMax-DelayMin)
%         x=exprnd(DelayTau,1,1);
%     end
%     rdd = DelayMin + x;
% end
% if rdd < 0.001
%     rdd=0.001;
% end

if pts>0
    rdd=[rrd lrd max(lrd,rrd)]; % pts: water port_side 1:Right, 2:Left, 3:Both
    rdd=rdd(pts);
else
    rdd=1;
end
RewardDelaySchedule(CountedTrial)=rdd;
SetParam(me,'RewardDelaySchedule','value',rdd*1000,'user',RewardDelaySchedule);

stim_name=StimParam(:,strcmp(param_string,'stimulus name'));
stim_name=stim_name{OdorSchedule(CountedTrial)};
% C1Poke_TTL=~isempty(strfind(stim_name,'TTL@C1Poke'));
% C1Poke_TTLL=~isempty(strfind(stim_name,'TTLL@C1Poke'));
% H2O_TTL=~isempty(strfind(stim_name,'TTL@H2O'));
% H2O_TTLL=~isempty(strfind(stim_name,'TTLL@H2O'));
% ctw=C1Poke_TTL*2^3 + C1Poke_TTLL*2^4;
% htw=H2O_TTL*2^3+H2O_TTLL*2^4;
OdorCh=str2double(StimParam(:,strcmp(param_string,'Dout Channel')));
och=OdorCh(OdorSchedule(CountedTrial));
odr=(2^och + 2^0)*(och>0);
dlo=GetParam(me,'DelayOdor');
dlo=odr*(~dlo);

VPD_LED_cue=str2double(StimParam(:,strcmp(param_string,'VP LED cue')));
VPD_LED_cue=VPD_LED_cue(OdorSchedule(CountedTrial));
if VPD_LED_cue==1 %use VP LED cue
    if strmatch(stim_name,'B_VPLED_N')
        vpl=[0 0 right1led left1led right1led+left1led];
    elseif strmatch(stim_name,'B_VPLED_G')
        vpl=[0 0 right1led+left2led left1led+right2led right1led+left1led];
    elseif strmatch(stim_name,'G_VPLED_N')
        vpl=[0 0 right2led left2led right2led+left2led];
    elseif strmatch(stim_name,'G_VPLED_B')
        vpl=[0 0 right2led+left1led left2led+right1led right2led+left2led];
    else
        vpl=[0 0 right1led left1led right1led+left1led];
    end
    vpl=vpl(pts+2);
elseif VPD_LED_cue==2 % both LED cue
    vpl=right1led+left1led;
else
    vpl=0;
end
r1L=right1led;
l1L=left1led;

uto=GetParam(me,'UseTimeOutLED');
% toLED=(center1led+right1led+left1led)*uto;
toLED=(center1led)*uto;
mtL=GetParam(me,'Miss_TimeOutLED')*toLED;
ftL=GetParam(me,'False_TimeOutLED')*toLED;
atL=GetParam(me,'Abort_TimeOutLED')*toLED;
rdL=GetParam(me,'UseRewardDelayLED');

iti=GetParam(me,'ITI');
Result = GetParam(me,'Result');
if CountedTrial>=2 && round(Result(CountedTrial-1))==1
    if mod(Result(CountedTrial-1)*10,1)*10==1 % last trial animal choose right
        iti=max(iti-max(RightRewardDelaySchedule(CountedTrial-1),0.001),0.001);
    elseif mod(Result(CountedTrial-1)*10,1)*10==2 % last trial animal choose left
        iti=max(iti-max(LeftRewardDelaySchedule(CountedTrial-1),0.001),0.001);
    end
else
end

iri=GetParam(me,'IRI');
tmo=GetParam(me,'TimeOut');

usto=GetParam(me,'UseShortTimeOut');
sto=tmo*0.1*usto;
mto=tmo*~(usto*GetParam(me,'Miss_ShortTimeOut')) +sto*GetParam(me,'Miss_ShortTimeOut');
fto=tmo*~(usto*GetParam(me,'False_ShortTimeOut'))+sto*GetParam(me,'False_ShortTimeOut');
ato=tmo*~(usto*GetParam(me,'Abort_ShortTimeOut'))+sto*GetParam(me,'Abort_ShortTimeOut');

lvd=GetParam(me,'lWaterValveDur');
rvd=GetParam(me,'rWaterValveDur');

stm_dur=str2double(StimParam(:,strcmp(param_string,'stimulus duration')));
stm_dur=stm_dur(OdorSchedule(CountedTrial));
stw=2^2;        % ScheduleWave_for_stimulus_delivery
if stm_dur==0
    stw=0;
    stm_dur=0.001;  % sec
elseif stm_dur < 0.001  % ltd has to be larger than the sampling reate of RPDevice
    stm_dur=0.001;  % sec
end

if GetParam(me,'UseMinOdorDelay')
    dly=GetParam(me,'minOdorDelay')/1000;
else
    dly=(GetParam(me,'minOdorDelay')+exp(-rand)*(GetParam(me,'maxOdorDelay')-GetParam(me,'minOdorDelay'))/(exp(1)-1))/1000;
end
if dly < 0.001
    dly=0.001;
end
OdorDelaySchedule(CountedTrial)=dly;
SetParam(me,'OdorDelaySchedule','value',round(dly*1000*10)/10,'user',OdorDelaySchedule);

gpo=GetParam(me,'GracePokeOutTime')/1000;
dfs=GetParam(me,'Deliver_Full_Stim')*odr;
vps=1+OneChSound_ID;

if pts==1
    if usto*GetParam(me,'TrackAbort')
        abw=2^1;abt=69;ab2=69;
    else
        abw=0;abt=3;ab2=68;
    end
    state_transition_matrix=[ ...                               % Right Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0    0   0    0   0    0    0     1           iti   0     0    0;   % State  0 "ITI-State"
        2    1  32   32  32   32    1     1           180  c1l    0    0;   % State  1 "Pre-State"
        2    1   2    2   2    2    2     3           dly dlo+c1l 0    0;   % State  2 "Center Poke in, before tone on / Start Odor delivery"
        3   abt  3    3   3    3    4    68          .001 odr+c1l 0  abw;   % State  3 "Odor/stim on"
        4    5   9    4  34    4    6    10           wad odr+vpl vps stw;  % State  4 "Valid Poke Signal ==> Set ScheduleWave: 2^2"
        5    5   9    5  34    5    6    10           wad dfs+vpl 0    0;   % State  5 "Valid Poke Signal, nose out"
        6    6   9    6  34    6    6    10           wad  vpl    0    0;   % State  6 "Valid Poke Signal, Odor/stim off, Reward Avaiable Dur"
        7    7   7    7   7    7    7   rrs          .001 r1L*rdL 0    0;   % State  7 "Valid Poke ==> Water!!! :)"
        8    8   8    8   8    8    8   512           ato   atL   0    0;   % State  8 "ShortPoke => Abort => House Light "
        9    9   9    9   9    9    9   512           fto   ftL   0    0;   % State  9 "FalsePoke, wrong side => House Light "
        10   10  10   10  10   10   10  512           mto   mtL   0    0;   % State 10 "ValidTonePoke but missed reward => House Light "
        zeros(21,12);
        32   32  32   32  32   32   32     1           dly  dlo   0    0;   % State 32 
        33   33  33   33  33   33   33    36          .001  l1L   0  0*1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001  r1L   0  0*1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        512  512 512  512 512  512  512    0           999   0    0    0;   % State 35 "End Of Trial"
        36   36  36   36  19   19   17    17           lrd l1L*rdL 0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        20   20  36   37  19   19   38    20           gpo l1L*rdL 0    0;   % State 37 Reward poke out "Grace period"
        20   20  17   38  19   19   38    20           gpo l1L*rdL 0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   39    7     7           rrd r1L*rdL 0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        10   10   9    9  39   40   41    10           gpo r1L*rdL 0    0;   % State 40 Reward poke out "Grace period"
        10   10   9    9   7   41   41    10           gpo r1L*rdL 0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0         0.001    0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    51          .001 l1L*rdL 0    0;   % State 43 state for 4 drops of left water
        44   44  44   44  44   44   44    53          .001 l1L*rdL 0    0;   % State 44 state for 3 drops of left water
        45   45  45   45  45   45   45    55          .001 l1L*rdL 0    0;   % State 45 state for 2 drops of left water
        46   46  46   46  46   46   46    57          .001 l1L*rdL 0    0;   % State 46 state for 1 drops of left water
        47   47  47   47  47   47   47    58          .001 r1L*rdL 0    0;   % State 47 state for 4 drops of right water
        48   48  48   48  48   48   48    60          .001 r1L*rdL 0    0;   % State 48 state for 3 drops of right water
        49   49  49   49  49   49   49    62          .001 r1L*rdL 0    0;   % State 49 state for 2 drops of right water
        50   50  50   50  50   50   50    64          .001 r1L*rdL 0    0;   % State 50 state for 1 drops of right water
        51   51  51   51  51   51   51    52           lvd   l1w   0    0;   % State 51 deliver 1 of 4 drops of left water
        52   52  52   52  52   52   52    53           iri l1L*rdL 0    0;   % State 52 deliver 1 of 4 drops of left water
        53   53  53   53  53   53   53    54           lvd   l1w   0    0;   % State 53 deliver 1 of 3 drops of left water
        54   54  54   54  54   54   54    55           iri l1L*rdL 0    0;   % State 54 deliver 1 of 3 drops of left water
        55   55  55   55  55   55   55    56           lvd   l1w   0    0;   % State 55 deliver 1 of 2 drops of left water
        56   56  56   56  56   56   56    57           iri l1L*rdL 0    0;   % State 56 deliver 1 of 2 drops of left water
        57   57  57   57  57   57   57   512           lvd   l1w   0    0;   % State 57 deliver 1 of 1 drops of left water
        58   58  58   58  58   58   58    59           rvd   r1w   0    0;   % State 58 deliver 1 of 4 drops of right water
        59   59  59   59  59   59   59    60           iri r1L*rdL 0    0;   % State 59 deliver 1 of 4 drops of right water
        60   60  60   60  60   60   60    61           rvd   r1w   0    0;   % State 60 deliver 1 of 3 drops of right water
        61   61  61   61  61   61   61    62           iri r1L*rdL 0    0;   % State 61 deliver 1 of 3 drops of right water
        62   62  62   62  62   62   62    63           rvd   r1w   0    0;   % State 62 deliver 1 of 2 drops of right water
        63   63  63   63  63   63   63    64           iri r1L*rdL 0    0;   % State 63 deliver 1 of 2 drops of right water
        64   64  64   64  64   64   64   512           rvd   r1w   0    0;   % State 64 deliver 1 of 1 drops of right water
        zeros(3,12);
        68  ab2  68   68  68   68    4     4           vpd odr+c1l 0    0;   % State 68 Valid Center Poke, Odor/stim on ==> Wait for Go cue
        68   69  69   69  69   69   70     8           gpo odr+c1l 0    0;   % State 69 Center Poke out "Grace period"
         4   70  70   70  70   70   70     8           gpo odr+c1l 0    0;]; % State 70 Center Poke out "Grace period" after right reward delay

elseif pts==2
    if usto*GetParam(me,'TrackAbort')
        abw=2^1;abt=79;ab2=79;
    else
        abw=0;abt=13;ab2=78;
    end
    state_transition_matrix=[ ...                               % Left Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0    0   0    0   0    0     0    11           iti   0     0    0;   % State 0 "ITI-State"
        zeros(10,12);
        12   11  32   32  32   32   11    11           180   c1l   0    0;   % State 11 "Pre-State"
        12   11  12   12  12   12   12    13           dly dlo+c1l 0    0;   % State 12 "Center Poke in, before tone on / Start Odor delivery"
        13  abt  13   13  13   13   14    78          .001 odr+c1l 0  abw;   % State 13 "Odor/stim on"
        14   15  33   14  19   14   16    20           wad odr+vpl vps stw;   % State 14 "Valid Poke Signal ==> Set ScheduleWave: 2^2"
        15   15  33   15  19   15   16    20           wad dfs+vpl 0    0;   % State 15 "Valid Poke Signal, nose out"
        16   16  33   16  19   16   16    20           wad  vpl    0    0;   % State 16 "Valid Poke Signal, Odor/stim off, Reward Avaiable Dur"
        17   17  17   17  17   17   17   lrs          .001 l1L*rdL 0    0;   % State 17 "Valid Poke ==> Water!!! :)"
        18   18  18   18  18   18   18   512           ato  atL    0    0;   % State 18 "ShortPoke => Abort => House Light "
        19   19  19   19  19   19   19   512           fto  ftL    0    0;   % State 19 "FalsePoke, wrong side => House Light "
        20   20  20   20  20   20   20   512           mto  mtL    0    0;   % State 20 "ValidTonePoke but missed reward => House Light "
        zeros(11,12);
        32   32  32   32  32   32   32    11           dly  dlo   0    0;   % State 32 
        33   33  33   33  33   33   33    36          .001  l1L   0  0*1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001  r1L   0  0*1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        512  512 512  512 512  512  512    0           999   0    0    0;   % State 35 "End Of Trial"
        36   36  36   36  19   19   17    17           lrd l1L*rdL 0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        20   20  36   37  19   19   38    20           gpo l1L*rdL 0    0;   % State 37 Reward poke out "Grace period"
        20   20  17   38  19   19   38    20           gpo l1L*rdL 0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   39    7     7           rrd r1L*rdL 0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        10   10   9    9  39   40   41    10           gpo r1L*rdL 0    0;   % State 40 Reward poke out "Grace period"
        10   10   9    9   7   41   41    10           gpo r1L*rdL 0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0         0.001    0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    51          .001 l1L*rdL 0    0;   % State 43 state for 4 drops of left water
        44   44  44   44  44   44   44    53          .001 l1L*rdL 0    0;   % State 44 state for 3 drops of left water
        45   45  45   45  45   45   45    55          .001 l1L*rdL 0    0;   % State 45 state for 2 drops of left water
        46   46  46   46  46   46   46    57          .001 l1L*rdL 0    0;   % State 46 state for 1 drops of left water
        47   47  47   47  47   47   47    58          .001 r1L*rdL 0    0;   % State 47 state for 4 drops of right water
        48   48  48   48  48   48   48    60          .001 r1L*rdL 0    0;   % State 48 state for 3 drops of right water
        49   49  49   49  49   49   49    62          .001 r1L*rdL 0    0;   % State 49 state for 2 drops of right water
        50   50  50   50  50   50   50    64          .001 r1L*rdL 0    0;   % State 50 state for 1 drops of right water
        51   51  51   51  51   51   51    52           lvd   l1w   0    0;   % State 51 deliver 1 of 4 drops of left water
        52   52  52   52  52   52   52    53           iri l1L*rdL 0    0;   % State 52 deliver 1 of 4 drops of left water
        53   53  53   53  53   53   53    54           lvd   l1w   0    0;   % State 53 deliver 1 of 3 drops of left water
        54   54  54   54  54   54   54    55           iri l1L*rdL 0    0;   % State 54 deliver 1 of 3 drops of left water
        55   55  55   55  55   55   55    56           lvd   l1w   0    0;   % State 55 deliver 1 of 2 drops of left water
        56   56  56   56  56   56   56    57           iri l1L*rdL 0    0;   % State 56 deliver 1 of 2 drops of left water
        57   57  57   57  57   57   57   512           lvd   l1w   0    0;   % State 57 deliver 1 of 1 drops of left water
        58   58  58   58  58   58   58    59           rvd   r1w   0    0;   % State 58 deliver 1 of 4 drops of right water
        59   59  59   59  59   59   59    60           iri r1L*rdL 0    0;   % State 59 deliver 1 of 4 drops of right water
        60   60  60   60  60   60   60    61           rvd   r1w   0    0;   % State 60 deliver 1 of 3 drops of right water
        61   61  61   61  61   61   61    62           iri r1L*rdL 0    0;   % State 61 deliver 1 of 3 drops of right water
        62   62  62   62  62   62   62    63           rvd   r1w   0    0;   % State 62 deliver 1 of 2 drops of right water
        63   63  63   63  63   63   63    64           iri r1L*rdL 0    0;   % State 63 deliver 1 of 2 drops of right water
        64   64  64   64  64   64   64   512           rvd   r1w   0    0;   % State 64 deliver 1 of 1 drops of right water
        zeros(13,12);
        78  ab2  78   78  78   78   14    14           vpd odr+c1l 0    0;  % State 78 Valid Center Poke, Odor/stim on ==> Wait for Go cue
        78   79  79   79  79   79   80    18           gpo odr+c1l 0    0;  % State 79 Center Poke out "Grace period"
        14   80  80   80  80   80   80    18           gpo odr+c1l 0    0;];% State 80 Center Poke out "Grace period" after right reward delay
     
elseif pts==3
    if usto*GetParam(me,'TrackAbort')
        abw=2^1;abt=89;ab2=89;
    else
        abw=0;abt=23;ab2=88;
    end
    state_transition_matrix=[ ...                               % Both Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0    0   0    0   0    0     0   21           iti   0     0    0;   % State 0 "ITI-State"
        2    1  65   65  65   65    1     1           180  c1l    0    0;   % State  1 "Pre-State"
        2    1   2    2   2    2    2     3           dly dlo+c1l 0    0;   % State  2 "Center Poke in, before tone on / Start Odor delivery"
        3   abt  3    3   3    3    4    68          .001 odr+c1l 0  abw;   % State  3 "Odor/stim on"
        4    5   9    4  34    4    6    10           wad odr+vpl vps stw;  % State  4 "Valid Poke Signal ==> Set ScheduleWave: 2^2"
        5    5   9    5  34    5    6    10           wad dfs+vpl 0    0;   % State  5 "Valid Poke Signal, nose out"
        6    6   9    6  34    6    6    10           wad  vpl    0    0;   % State  6 "Valid Poke Signal, Odor/stim off, Reward Avaiable Dur"
        7    7   7    7   7    7    7   rrs          .001  r1L    0    0;   % State  7 "Valid Poke ==> Water!!! :)"
        8    8   8    8   8    8    8   512           ato   atL   0    0;   % State  8 "ShortPoke => Abort => House Light "
        9    9   9    9   9    9    9   512           fto   ftL   0    0;   % State  9 "FalsePoke, wrong side => House Light "
        10   10  10   10  10   10   10  512           mto   mtL   0    0;   % State 10 "ValidTonePoke but missed reward => House Light "
        12   11  65   65  65   65   11    11           180   c1l   0    0;   % State 11 "Pre-State"
        12   11  12   12  12   12   12    13           dly dlo+c1l 0    0;   % State 12 "Center Poke in, before tone on / Start Odor delivery"
        13  abt  13   13  13   13   14    78          .001 odr+c1l 0  abw;   % State 13 "Odor/stim on"
        14   15  33   14  19   14   16    20           wad odr+vpl vps stw;   % State 14 "Valid Poke Signal ==> Set ScheduleWave: 2^2"
        15   15  33   15  19   15   16    20           wad dfs+vpl 0    0;   % State 15 "Valid Poke Signal, nose out"
        16   16  33   16  19   16   16    20           wad  vpl    0    0;   % State 16 "Valid Poke Signal, Odor/stim off, Reward Avaiable Dur"
        17   17  17   17  17   17   17   lrs          .001  l1L    0    0;   % State 17 "Valid Poke ==> Water!!! :)"
        18   18  18   18  18   18   18   512           ato  atL    0    0;   % State 18 "ShortPoke => Abort => House Light "
        19   19  19   19  19   19   19   512           fto  ftL    0    0;   % State 19 "FalsePoke, wrong side => House Light "
        20   20  20   20  20   20   20   512           mto  mtL    0    0;   % State 20 "ValidTonePoke but missed reward => House Light "
        
        22   21  32   32  32   32   21    21           180   c1l   0    0;   % State 21 "Pre-State"
        22   21  22   22  22   22   22    23           dly dlo+c1l 0    0;   % State 22 "Center Poke in, before tone on / Start Odor delivery"
        23  abt  23   23  23   23   24    88          .001 odr+c1l 0  abw;   % State 23 "Odor/stim on"
        24   25  33   24  34   24   26    30           wad odr+vpl vps stw;   % State 24 "Valid Poke Signal ==> Set ScheduleWave: 2^2"
        25   25  33   25  34   25   26    30           wad dfs+vpl 0    0;   % State 25 "Valid Poke Signal, nose out"
        26   26  33   26  34   26   26    30           wad  vpl    0    0;   % State 26 "Valid Poke Signal, Odor/stim off, Reward Avaiable Dur"
        27   27  27   27  27   27   27   rrs          .001   0     0    0;   % State 27 "Valid Poke ==> Water!!! :)"
        28   28  28   28  28   28   28   512           ato  atL    0    0;   % State 28 "ShortPoke => Abort => House Light "
        29   29  29   29  29   29   29   512           fto  ftL    0    0;   % State 29 "FalsePoke, wrong side => House Light "
        30   30  30   30  30   30   30   512           mto  mtL    0    0;   % State 30 "ValidTonePoke but missed reward => House Light "
        zeros(1,12);
        32   32  32   32  32   32   32    21           dly  dlo   0    0;   % State 32 
        33   33  33   33  33   33   33    36          .001  l1L   0  0*1;   % State 33 "Left Valid Poke ==> Set ScheduleWave: 2^0 )"
        34   34  34   34  34   34   34    39          .001  r1L   0  0*1;   % State 34 "Right Valid Poke ==> Set ScheduleWave: 2^0 )"
        512  512 512  512 512  512  512    0           999   0    0    0;   % State 35 "End Of Trial"
        36   36  36   36  19   19   17    17           lrd l1L*rdL 0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        20   20  36   37  19   19   38    20           gpo l1L*rdL 0    0;   % State 37 Reward poke out "Grace period"
        20   20  17   38  19   19   38    20           gpo l1L*rdL 0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   39    7     7           rrd r1L*rdL 0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        10   10   9    9  39   40   41    10           gpo r1L*rdL 0    0;   % State 40 Reward poke out "Grace period"
        10   10   9    9   7   41   41    10           gpo r1L*rdL 0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0         0.001    0    0    0;   % State 42 poke-in in ITI state, reset ITI timer
        43   43  43   43  43   43   43    51          .001 l1L*rdL 0    0;   % State 43 state for 4 drops of left water
        44   44  44   44  44   44   44    53          .001 l1L*rdL 0    0;   % State 44 state for 3 drops of left water
        45   45  45   45  45   45   45    55          .001 l1L*rdL 0    0;   % State 45 state for 2 drops of left water
        46   46  46   46  46   46   46    57          .001 l1L*rdL 0    0;   % State 46 state for 1 drops of left water
        47   47  47   47  47   47   47    58          .001 r1L*rdL 0    0;   % State 47 state for 4 drops of right water
        48   48  48   48  48   48   48    60          .001 r1L*rdL 0    0;   % State 48 state for 3 drops of right water
        49   49  49   49  49   49   49    62          .001 r1L*rdL 0    0;   % State 49 state for 2 drops of right water
        50   50  50   50  50   50   50    64          .001 r1L*rdL 0    0;   % State 50 state for 1 drops of right water
        51   51  51   51  51   51   51    52           lvd   l1w   0    0;   % State 51 deliver 1 of 4 drops of left water
        52   52  52   52  52   52   52    53           iri l1L*rdL 0    0;   % State 52 deliver 1 of 4 drops of left water
        53   53  53   53  53   53   53    54           lvd   l1w   0    0;   % State 53 deliver 1 of 3 drops of left water
        54   54  54   54  54   54   54    55           iri l1L*rdL 0    0;   % State 54 deliver 1 of 3 drops of left water
        55   55  55   55  55   55   55    56           lvd   l1w   0    0;   % State 55 deliver 1 of 2 drops of left water
        56   56  56   56  56   56   56    57           iri l1L*rdL 0    0;   % State 56 deliver 1 of 2 drops of left water
        57   57  57   57  57   57   57   512           lvd   l1w   0    0;   % State 57 deliver 1 of 1 drops of left water
        58   58  58   58  58   58   58    59           rvd   r1w   0    0;   % State 58 deliver 1 of 4 drops of right water
        59   59  59   59  59   59   59    60           iri r1L*rdL 0    0;   % State 59 deliver 1 of 4 drops of right water
        60   60  60   60  60   60   60    61           rvd   r1w   0    0;   % State 60 deliver 1 of 3 drops of right water
        61   61  61   61  61   61   61    62           iri r1L*rdL 0    0;   % State 61 deliver 1 of 3 drops of right water
        62   62  62   62  62   62   62    63           rvd   r1w   0    0;   % State 62 deliver 1 of 2 drops of right water
        63   63  63   63  63   63   63    64           iri r1L*rdL 0    0;   % State 63 deliver 1 of 2 drops of right water
        64   64  64   64  64   64   64   512           rvd   r1w   0    0;   % State 64 deliver 1 of 1 drops of right water
        zeros(23,12);
        88  ab2  88   88  88   88   24    24           vpd odr+c1l 0   0;   % State 88 Valid Center Poke, Odor/stim on ==> Wait for Go cue
        88   89  89   89  89   89   90    28           gpo odr+c1l 0   0;   % State 89 Center Poke out "Grace period"
        24   90  90   90  90   90   90    28           gpo odr+c1l 0   0;]; % State 90 Center Poke out "Grace period" after right reward delay
end
state_matrix=state_transition_matrix;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function clear_score
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SetParam(me,'CountedTrial',0);
SetParam(me,'LastOdorPokeDur',0);

SetParam(me,'TotalScore',0);
SetParam(me,'RecentScore',0);
SetParam(me,'rLeftScore',0);
SetParam(me,'rRightScore',0);

SetParam(me,'LeftScore',0);
SetParam(me,'LeftHit',0);
SetParam(me,'LeftMiss',0);
SetParam(me,'LeftFalse',0);
SetParam(me,'LeftAbort',0);

SetParam(me,'RightScore',0);
SetParam(me,'RightHit',0);
SetParam(me,'RightMiss',0);
SetParam(me,'RightFalse',0);
SetParam(me,'RightAbort',0);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_event
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
CountedTrial    =GetParam(me,'CountedTrial')+1;
Trial_Events    =GetParam(me,'Trial_Events','value');
Result          =GetParam(me,'Result');
OdorPokeDur     =GetParam(me,'OdorPokeDur');
nTonePoke       =GetParam(me,'nTonePoke');
WPort_in2LastOut    =GetParam(me,'WPort_in2LastOut');
WPort_in2_2ndLastOut=GetParam(me,'WPort_in2_2ndLastOut');
OdorSchedule    =GetParam(me,'OdorSchedule');
StimParam       =GetParam(me,'StimParam','value');
param_string    =GetParam(me,'StimParam','user');
LeftRewardP     =str2double(StimParam(:,strcmp(param_string,'left reward ratio')));
RightRewardP    =str2double(StimParam(:,strcmp(param_string,'right reward ratio')));
LeftRewardP     =LeftRewardP(OdorSchedule(CountedTrial));
RightRewardP    =RightRewardP(OdorSchedule(CountedTrial));
Port_Side       =GetParam(me,'Port_Side');
Chosen_Port_Side=GetParam(me,'Chosen_Port_Side');

if LeftRewardP==-1 && RightRewardP==-1
elseif Port_Side(CountedTrial)==0
else
    rHit =[7 8];
    lHit =[17 8];
    rAbort =[69 8;70 8];
    lAbort =[79 8;80 8];
    bAbort =[89 8;90 8];
    lFalse =[ 4 3; 5 3; 6 3;39 3;40 3;41 3];
    rFalse =[14 5;15 5;16 5;36 5;37 5;38 5];
    rMiss =[ 4 8; 5 8; 6 8];
    lMiss =[14 8;15 8;16 8];
    bMiss =[24 8;25 8;26 8];
    rEW =[40 8;41 8];
    lEW =[37 8;38 8];
    H2Ox4=[43 8;47 8];
    H2Ox3=[44 8;48 8];
    H2Ox2=[45 8;49 8];
end

Event=Getparam('rpbox','event','user'); % [state,chan,event time]
for i=1:size(Event,1)
    if Event(i,2)==1        %tone poke in
%       if Event(i,1:2)==[0 1] && (CountedTrial-1)
%        using && will cause error
        if Event(i,1:2)==[0 1] & (CountedTrial-1)
            nTonePoke(CountedTrial-1)=nTonePoke(CountedTrial-1)+nTonePoke(CountedTrial);
            nTonePoke(CountedTrial)=1;
        else
            nTonePoke(CountedTrial)=nTonePoke(CountedTrial)+1;
        end
        SetParam(me,'LastOdorPokeDur','user1',Event(i,3));

    elseif Event(i,2)==2    %tone poke out
        lastpkdur=(Event(i,3)-GetParam(me,'LastOdorPokeDur','user1'))*1000;
        SetParam(me,'LastOdorPokeDur','user2',Event(i,3));
        SetParam(me,'LastOdorPokeDur',round(lastpkdur*10)/10);
        if nTonePoke(CountedTrial)==1
            SetParam(me,'FirstOdorPokeDur',round(lastpkdur*10)/10);
            OdorPokeDur(CountedTrial)=lastpkdur;
            SetParam(me,'OdorPokeDur',OdorPokeDur);
        end
    elseif Event(i,2)==3    %Left poke in
        if sum(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2))
            Result(CountedTrial) =2;  % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'LeftFalse')+1)],'red');
            SetParam(me,'LeftFalse',GetParam(me,'LeftFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            Chosen_Port_Side(CountedTrial)=2;
        end
        if ~WPort_in2LastOut(CountedTrial)&& nTonePoke(CountedTrial)
            SetParam(me,'WPort_in2LastOut','user',Event(i,3));
        end
    elseif Event(i,2)==4    %Left poke out
        if ~WPort_in2LastOut(CountedTrial) && ~nTonePoke(CountedTrial) && CountedTrial>1
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif ~WPort_in2LastOut(CountedTrial) && nTonePoke(CountedTrial)
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif WPort_in2LastOut(CountedTrial) && ~nTonePoke(CountedTrial) && CountedTrial>1
            WPort_in2_2ndLastOut(CountedTrial-1)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        else
            WPort_in2_2ndLastOut(CountedTrial)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        end

    elseif Event(i,2)==5    %Right poke in
        if sum(prod(double(repmat(Event(i,1:2),size(rFalse,1),1)==rFalse),2))
            Result(CountedTrial) =2;  % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'RightFalse')+1)],'red');
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            Chosen_Port_Side(CountedTrial)=1;
        end
        if ~WPort_in2LastOut(CountedTrial)&& nTonePoke(CountedTrial)
            SetParam(me,'WPort_in2LastOut','user',Event(i,3));
        end
    elseif Event(i,2)==6    %Right poke out
        if ~WPort_in2LastOut(CountedTrial) && ~nTonePoke(CountedTrial) && CountedTrial>1
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif ~WPort_in2LastOut(CountedTrial) && nTonePoke(CountedTrial)
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        elseif WPort_in2LastOut(CountedTrial) && ~nTonePoke(CountedTrial) && CountedTrial>1
            WPort_in2_2ndLastOut(CountedTrial-1)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial-1)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        else
            WPort_in2_2ndLastOut(CountedTrial)=WPort_in2LastOut(CountedTrial);
            WPort_in2LastOut(CountedTrial)=Event(i,3)-GetParam(me,'WPort_in2LastOut','user');
        end

    elseif Event(i,2)==8    % time up
        if sum(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))
            Result(CountedTrial) =1.11;  % Hit
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            Chosen_Port_Side(CountedTrial)=1;
        elseif sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1.12;  % Hit
            message(me,['Left Hit #' num2str(GetParam(me,'LeftHit')+1)],'cyan');
            SetParam(me,'LeftHit',GetParam(me,'LeftHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            Chosen_Port_Side(CountedTrial)=2;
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
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+1);
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bAbort,1),1)==bAbort),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+.5);
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(rEW,1),1)==rEW),2))
            Result(CountedTrial) =1.0;  % Valid response but withdraw before reward
            message(me,'withdraw before reward');
            SetParam(me,'RightEarlyWithdraw',GetParam(me,'RightEarlyWithdraw')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            Chosen_Port_Side(CountedTrial)=1;
        elseif sum(prod(double(repmat(Event(i,1:2),size(lEW,1),1)==lEW),2))
            Result(CountedTrial) =1.0;  % Valid response but withdraw before reward
            message(me,'withdraw before reward');
            SetParam(me,'LeftEarlyWithdraw',GetParam(me,'LeftEarlyWithdraw')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
            Chosen_Port_Side(CountedTrial)=2;
        elseif sum(prod(double(repmat(Event(i,1:2),size(H2Ox4,1),1)==H2Ox4),2))
            Result(CountedTrial) =1.4+mod(Result(CountedTrial)*10,1)/10; % 4 drops of H2O
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(H2Ox3,1),1)==H2Ox3),2))
            Result(CountedTrial) =1.3+mod(Result(CountedTrial)*10,1)/10; % 3 drops of H2O
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(H2Ox2,1),1)==H2Ox2),2))
            Result(CountedTrial) =1.2+mod(Result(CountedTrial)*10,1)/10; % 2 drops of H2O
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(rAbort,1),1)==rAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort
            message(me,['ShortPoke => RightAbort #' num2str(GetParam(me,'RightAbort')+1)],'green');
            SetParam(me,'RightAbort',GetParam(me,'RightAbort')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lAbort,1),1)==lAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort
            message(me,['ShortPoke => LeftAbort #' num2str(GetParam(me,'LeftAbort')+1)],'green');
            SetParam(me,'LeftAbort',GetParam(me,'LeftAbort')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bAbort,1),1)==bAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort
            message(me,['ShortPoke => Abort #' num2str(GetParam(me,'LeftAbort')+GetParam(me,'RightAbort'))],'green');
            SetParam(me,'RightAbort',GetParam(me,'RightAbort')+.5);
            SetParam(me,'LeftAbort',GetParam(me,'LeftAbort')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
    elseif Event(i,2)==7    % SchWV


    end
end
SetParam(me,'Result',Result);
SetParam(me,'nTonePoke',nTonePoke);
SetParam(me,'Trial_Events','value',Trial_Events);
Setparam('rpbox','event','user',[]);    %clearing events so it won't get counted twice
SetParam(me,'WPort_in2LastOut',WPort_in2LastOut);
SetParam(me,'WPort_in2_2ndLastOut',WPort_in2_2ndLastOut);
SetParam(me,'Chosen_Port_Side',Chosen_Port_Side);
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
        axh_flag=1;
    elseif length(axh)>=2
        delete(axh(2:length(axh)));
        axes(axh(1));
        set(axh(1),'pos',[0.1 0.36 0.85 0.26]);
        axh_flag=2;
    end
else
    axh = axes('tag','plot_schedule','pos',[0.1 0.36 0.85 0.26]);
    axh_flag=3;
end
axh=axh(1);
OdorSchedule=GetParam(me,'OdorSchedule');
Schedule=GetParam(me,'Schedule');
Port_Side=GetParam(me,'Port_Side');
% Chosen_Port_Side=GetParam(me,'Chosen_Port_Side');
Result=GetParam(me,'Result');
Rewarded_Result=Result.*(Port_Side>0);
NonRewarded_Result=Result.*(Port_Side==0);
CountedTrial = GetParam(me,'CountedTrial');
MaxTrial = GetParam(me,'MaxTrial');
WPort_in2LastOut    =GetParam(me,'WPort_in2LastOut');
WPort_in2_2ndLastOut=GetParam(me,'WPort_in2_2ndLastOut');

future_trial_idx=[CountedTrial+1:MaxTrial];
right_future_trial_idx=future_trial_idx(Port_Side(future_trial_idx)==1);
if ~isempty(right_future_trial_idx)
    marker_h=plot(axh,right_future_trial_idx,Schedule(right_future_trial_idx),'c>');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 .7 1],'Color',[0 .7 1]);
end
left_future_trial_idx =future_trial_idx(Port_Side(future_trial_idx)==2);
if ~isempty(left_future_trial_idx)
    marker_h=plot(axh,left_future_trial_idx,Schedule(left_future_trial_idx),'c<');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 1 1]);
end
null_future_trial_idx =future_trial_idx(Port_Side(future_trial_idx)==0);
if ~isempty(null_future_trial_idx)
    marker_h=plot(axh,null_future_trial_idx,Schedule(null_future_trial_idx),'ks');hold(axh,'on');
    set(marker_h,'MarkerSize',3,'MarkerFaceColor',[0 0 0]);
end
FreeChoice_future_trial_idx =future_trial_idx(Port_Side(future_trial_idx)==3);
if ~isempty(FreeChoice_future_trial_idx)
    marker_h=plot(axh,FreeChoice_future_trial_idx,Schedule(FreeChoice_future_trial_idx),'cd');hold(axh,'on');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 .85 1],'Color',[0 .85 1]);
end
Hit4=find(round(Rewarded_Result*10)/10==1.4);
if Hit4
    plot(axh,Hit4,Schedule(Hit4),'b^');
end
Hit3=find(round(Rewarded_Result*10)/10==1.3);
if Hit3
    plot(axh,Hit3,Schedule(Hit3),'bd');
end
Hit2=find(round(Rewarded_Result*10)/10==1.2);
if Hit2
    plot(axh,Hit2,Schedule(Hit2),'b+');
end
Hit=find(round(Rewarded_Result*10)/10==1.1);
if Hit
    plot(axh,Hit,Schedule(Hit),'b.');
end
NonRewarded_Hit=find(NonRewarded_Result==1.1);
if NonRewarded_Hit
    marker_h=plot(axh,NonRewarded_Hit,Schedule(NonRewarded_Hit),'bs');
    set(marker_h,'MarkerSize',3,'MarkerFaceColor',[0 0 1]);
end
EW=find(Rewarded_Result==1.0);
if EW
    plot(axh,EW,Schedule(EW),'bh');
end
false=find(Rewarded_Result==2);
if false
    plot(axh,false,Schedule(false),'r.');
end
NonRewarded_false=find(NonRewarded_Result==2);
if NonRewarded_false
    marker_h=plot(axh,NonRewarded_false,Schedule(NonRewarded_false),'rs');
    set(marker_h,'MarkerSize',3,'MarkerFaceColor',[1 0 0]);
end

miss=find(Result==3);
if miss
    plot(axh,miss,Schedule(miss),'ro');
end
abort=find(Result==4);
if abort
    plot(axh,abort,Schedule(abort),'g.');
end
right_Hit_trials  =(ismember(Port_Side(1:CountedTrial),[1 3]) & round(mod(Rewarded_Result(1:CountedTrial)*100,10))==1);
SetParam(me,'rightH2OReward',sum(round((Rewarded_Result(right_Hit_trials)-1)*10)));
left_Hit_trials  =(ismember(Port_Side(1:CountedTrial),[2 3]) & round(mod(Rewarded_Result(1:CountedTrial)*100,10))==2);
SetParam(me,'leftH2OReward',sum(round((Rewarded_Result(left_Hit_trials)-1)*10)));

plot(axh,CountedTrial+1,Schedule(CountedTrial+1),'or');
Str=GetParam(me,'Stim_Disp','user');
SetParam(me,'Stim_Disp',Str{OdorSchedule(CountedTrial+1)});
ax = axis;
hold(axh,'off');

PlotAxes_Back   =GetParam(me,'PlotAxes_Back');
PlotAxes_Forward=GetParam(me,'PlotAxes_Forward');
axis(axh,[min(max(ceil((CountedTrial-90-PlotAxes_Back)/50)*50,0),max((MaxTrial-100-PlotAxes_Back),0)) ...
    min(max(ceil((CountedTrial+10+PlotAxes_Forward)/50)*50,100),MaxTrial) ax(3)-.3 ax(4)+.8]);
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

%%%%%%%%%%%%%%%%% plot performance %%%%%%%%%%%%%%%%
ax2h = findobj(fig,'tag','plot_performance');
if ~isempty(ax2h)
    if length(ax2h)==1
        axes(ax2h);
        set(ax2h,'pos',[0.10 0.72 0.4 0.25]);
        ax2h_flag=1;
    elseif length(ax2h)>=2
        delete(ax2h(2:length(ax2h)));
        axes(ax2h(1));
        set(ax2h(1),'pos',[0.10 0.72 0.4 0.25]);
        ax2h_flag=2;
    end
else
    ax2h = axes('tag','plot_performance','pos',[0.10 0.72 0.4 0.25]);
    ax2h_flag=3;
end
ax2h=ax2h(1);
Valid_Performance=[];
if CountedTrial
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
    for i=1:length(Ratio)
        trial_idx=find(Schedule(1:CountedTrial)==i);
        n_trial(i)=length(trial_idx);
        n_Hit(i)=size(find(floor(Result(trial_idx))==1),2);
        n_EW(i) =size(find(Result(trial_idx)==1.0),2);
        n_Fls(i)=size(find(Result(trial_idx)==2),2);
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
    plot(ax2h,x,Performance,'b*',x,EarlyWithdraw,'bh',x,Valid_Performance,'c-',x,Miss_Performance,'bo',x,Abort_Performance,'g.',x,False_Performance,'r.');
end

axis(ax2h,[0.5 length(Ratio)+.5 0 1]);
set(ax2h,'XTick',[1:1:length(Ratio)],'XTickLabel',[1:1:length(Ratio)]);
xlabel(ax2h,[ sprintf('%6.2g',Valid_Performance)  sprintf('\n') 'Stim #']);
ylabel(ax2h,['Performance' sprintf('\n') 'Fraction correct']);
set(ax2h,'tag','plot_performance');

% %%%%%%%%%%%%%%%%% plot discounting curve %%%%%%%%%%%%%%%%
ax3h = findobj(fig,'tag','plot_jnt_performance');
if ~isempty(ax3h)
    if length(ax3h)==1
        axes(ax3h);
        set(ax3h,'pos',[0.6 0.72 0.35 0.25]);
        ax3h_flag=1;
    elseif length(ax3h)>=2
        delete(ax3h(2:length(ax3h)));
        axes(ax3h(1));
        set(ax3h(1),'pos',[0.6 0.72 0.35 0.25]);
        ax3h_flag=2;
    end
else
    ax3h = axes('tag','plot_jnt_performance','pos',[0.6 0.72 0.35 0.25]);
    ax3h_flag=3;
end
ax3h=ax3h(1);cla(ax3h);
if CountedTrial
    LongDelayChoice=zeros(size(Ratio))*NaN;
    LongDelay=zeros(size(Ratio))*NaN;
    for i=1:length(Ratio)
        trial_idx=find(Schedule(1:CountedTrial)==i & Port_Side(1:CountedTrial)==3);
        n_trial(i)=length(trial_idx);
        if n_trial(i)>0
            left_reward_delay(i)=str2num(StimParam{i,strcmp(param_string,'left reward delay')});
            right_reward_delay(i)=str2num(StimParam{i,strcmp(param_string,'right reward delay')});
            left_reward_size(i)=str2num(StimParam{i,strcmp(param_string,'left reward size')});
            right_reward_size(i)=str2num(StimParam{i,strcmp(param_string,'right reward size')});
            if right_reward_delay(i)>left_reward_delay(i)
                n_LongDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==1);
                n_ShortDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==2);
                LongDelay(i)=right_reward_delay(i);
            elseif left_reward_delay(i)>right_reward_delay(i)
                n_LongDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==2);
                n_ShortDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==1);
                LongDelay(i)=left_reward_delay(i);
            elseif right_reward_size(i)>left_reward_size(i)
                n_LongDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==1);
                n_ShortDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==2);
                LongDelay(i)=right_reward_delay(i);
            elseif left_reward_size(i)>right_reward_size(i)
                n_LongDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==2);
                n_ShortDelayChoice(i)=sum(round(mod(Result(trial_idx)*100,10))==1);
                LongDelay(i)=left_reward_delay(i);
            end
            LongDelayChoice(i)=n_LongDelayChoice(i)/n_trial(i);
        end
    end
    plot(ax3h,LongDelay(3:3:end),LongDelayChoice(3:3:end),'b*');
    ax=axis;
    axis([0 ax(2) 0 1]);
end
set(ax3h,'tag','plot_jnt_performance');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function change_schedule(varargin)
a=clock;
rand('state', ceil(a(end)));

CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run');
Schedule     = GetParam(me,'Schedule');
OdorSchedule = GetParam(me,'OdorSchedule');
Port_Side    = GetParam(me,'Port_Side');
VP_LED       = GetParam(me,'VP_LED');
OdorChannel  = GetParam(me,'OdorChannel');
OdorName     = GetParam(me,'OdorName');
LeftRewardDelaySchedule= GetParam(me,'LeftRewardDelaySchedule');
RightRewardDelaySchedule=GetParam(me,'RightRewardDelaySchedule');
LeftRewardSizeSchedule=  GetParam(me,'LeftRewardSizeSchedule');
RightRewardSizeSchedule= GetParam(me,'RightRewardSizeSchedule');

StimParam   = GetParam(me,'StimParam');
param_string=GetParam(me,'StimParam','user');
OdrCh_List=str2double(StimParam(:,strcmp(param_string,'Dout Channel')));
OdrNm_List=StimParam(:,strcmp(param_string,'Odor Name'));
vpled_List=StimParam(:,strcmp(param_string,'VP LED cue'));
LRwdDelay_List=StimParam(:,strcmp(param_string,'left reward delay'));
RRwdDelay_List=StimParam(:,strcmp(param_string,'right reward delay'));
LRwdSize_List=StimParam(:,strcmp(param_string,'left reward size'));
RRwdSize_List=StimParam(:,strcmp(param_string,'right reward size'));

Ratio_cell = StimParam(:,strcmp(param_string,'stimulus probability'));
Ratio=zeros(1,length(Ratio_cell));
for i=1:length(Ratio_cell)
    Ratio(i)=str2double(Ratio_cell{i});
end
Ratio=Ratio/sum(Ratio);

MaxTrial = GetParam(me,'MaxTrial');

Cum_Ratio   =[0 cumsum(Ratio)/sum(Ratio)];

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
    if strcmp(StimParam(chan,strcmp(param_string,'left reward ratio')),'1') && strcmp(StimParam(chan,strcmp(param_string,'right reward ratio')),'1')
            if RightRewardP(chan)==1 && LeftRewardP(chan)==1
            Port_Side(i)=3;
            else
                error('mmm');
            end
        
    else
        if sum([RightRewardP(chan) LeftRewardP(chan)])>1
            LeftRewardP(chan)  =LeftRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
            RightRewardP(chan) =RightRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
        end
        Cum_RewardP  =[0 cumsum([RightRewardP(chan) LeftRewardP(chan)])];
        random_num = rand;
        Port_Side(i)=0;
        for j = 1:2
            if Cum_RewardP(j) <= random_num && random_num < Cum_RewardP(j+1)
                Port_Side(i)=j;
                break
            end
        end
    end
    if last_port_side==Port_Side(i) && last_port_side~=3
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
        if RightRewardP(chan)==1 && LeftRewardP(chan)==1
            Port_Side(i)=3;
        else
            if sum([RightRewardP(chan) LeftRewardP(chan)])>1
                LeftRewardP(chan)  =LeftRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
                RightRewardP(chan) =RightRewardP(chan)/sum([RightRewardP(chan) LeftRewardP(chan)]);
            end
            Cum_RewardP  =[0 cumsum([RightRewardP(chan) LeftRewardP(chan)])];
            random_num = rand;
            for j = 1:2
                if Cum_RewardP(j) <= random_num && random_num < Cum_RewardP(j+1)
                    Port_Side(i)=j;
                    break
                end
            end
        end
        if last_port_side==Port_Side(i)&&last_port_side~=3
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
    OdorSchedule(i)=chan;
    OdorChannel(i)=OdrCh_List(chan);
    OdorName(i) =double(OdrNm_List{chan});
    VP_LED(i)=str2double(vpled_List{chan});
    last_port_side=Port_Side(i);
    LeftRewardDelaySchedule(i)=str2double(LRwdDelay_List{chan});
    RightRewardDelaySchedule(i)=str2double(RRwdDelay_List{chan});
    LeftRewardSizeSchedule(i)=str2double(LRwdSize_List{chan});
    RightRewardSizeSchedule(i)=str2double(RRwdSize_List{chan});
end

SetParam(me,'Schedule','value',Schedule);
SetParam(me,'Port_Side','value',Port_Side);
SetParam(me,'VP_LED','value',VP_LED);
SetParam(me,'OdorChannel','value',OdorChannel);
SetParam(me,'OdorName','value',OdorName);
SetParam(me,'OdorSchedule','value',OdorSchedule);
SetParam(me,'LeftRewardDelaySchedule',LeftRewardDelaySchedule);
SetParam(me,'RightRewardDelaySchedule',RightRewardDelaySchedule);
SetParam(me,'LeftRewardSizeSchedule',LeftRewardSizeSchedule);
SetParam(me,'RightRewardSizeSchedule',RightRewardSizeSchedule);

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
gui_h=thispos(4)*9/10;
gui_w=thispos(3);
set(stimparamfig,'Position',[main_fig_pos(1)-30 sum(main_fig_pos([2 4]))-20-gui_h gui_w gui_h]);
StimParam=GetParam(me,'StimParam');
param_string=GetParam(me,'StimParam','user');
winstep=1/(size(StimParam,1)+4);
winheight=1/(size(StimParam,1)+5);
OdrNm_List=StimParam(:,strcmp(param_string,'Odor Name'));
DoutCh_List=StimParam(:,strcmp(param_string,'Dout Channel'));
DoutDur_List=StimParam(:,strcmp(param_string,'stimulus duration'));
LRwdProb_List=StimParam(:,strcmp(param_string,'left reward ratio'));
RRwdProb_List=StimParam(:,strcmp(param_string,'right reward ratio'));
LRwdDelay_List=StimParam(:,strcmp(param_string,'left reward delay'));
RRwdDelay_List=StimParam(:,strcmp(param_string,'right reward delay'));
LRwdSize_List=StimParam(:,strcmp(param_string,'left reward size'));
RRwdSize_List=StimParam(:,strcmp(param_string,'right reward size'));
% Stimulus Number
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus number', ...
    'Position',[0 (size(StimParam,1)+1)*winstep .03 winheight],'String','#');
% Odor Name
uicontrol(stimparamfig,'Style','text','Units','normal','tag','Odor Name',...
    'Position',[.03 (size(StimParam,1)+1)*winstep .06 winheight*2], ...
    'String','Odor Name');
% Digital Out channel
uicontrol(stimparamfig,'Style','text','Units','normal','tag','Dout Channel',...
    'Position',[.09 (size(StimParam,1)+1)*winstep .075 winheight*2], ...
    'String','DOut Channel');
% Stimulus Duration
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus duration',...
    'Position',[.165 (size(StimParam,1)+1)*winstep .092 winheight*2.2], ...
    'String','DOut duration (sec)');
% Reward ratio
uicontrol(stimparamfig,'Style','text','Units','normal','tag','reward ratio',...
    'Position',[.257 (size(StimParam,1)+1)*winstep .15 winheight*3], ...
    'String','L-reward prob-R between 0~1 No-Go:[-1 -1] Free Choice:[1 1]');
% Reward delay
uicontrol(stimparamfig,'Style','text','Units','normal','tag','reward ratio',...
    'Position',[.407 (size(StimParam,1)+1)*winstep .12 winheight*2.4], ...
    'String','Reward delay(sec) L       R');
% Reward size
uicontrol(stimparamfig,'Style','text','Units','normal','tag','reward ratio',...
    'Position',[.527 (size(StimParam,1)+1)*winstep .12 winheight*2.4], ...
    'String','Reward size(1~4) L       R');
% VP LED cue
uicontrol(stimparamfig,'Style','text','Units','normal','tag','VP LED cue',...
    'Position',[.647 (size(StimParam,1)+1)*winstep .065 winheight*3], ...
    'String','LEDcue 0:off 1:on 2:both');
% Stimulus Probability
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus probability',...
    'Position',[.712 (size(StimParam,1)+1)*winstep .11 winheight*2.4], ...
    'String','Probability (% of trials)');
% Stimulus Name
uicontrol(stimparamfig,'Style','text','Units','normal','tag','stimulus name',...
    'Position',[.82 (size(StimParam,1)+1)*winstep .16 winheight], ...
    'String','stimulus name');

for i=1:size(StimParam,1)
    i_str=num2str(i);
    uicontrol(stimparamfig,'Style','text','Units','normal','tag',['stimulus number' ' ' i_str], ...
        'Position',[0 (size(StimParam,1)+1-i)*winstep .03 winheight],'String',i_str);
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{1} ' ' i_str], ...
        'Position',[.03 (size(StimParam,1)+1-i)*winstep .06 winheight],'BackgroundColor',[1 1 1],...
        'String',OdrNm_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{2} ' ' i_str],...
        'Position',[.09 (size(StimParam,1)+1-i)*winstep .075 winheight],'BackgroundColor',[1 1 1],...
        'String',DoutCh_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{3} ' ' i_str],...
        'Position',[.165 (size(StimParam,1)+1-i)*winstep .092 winheight],'BackgroundColor',[1 1 1],...
        'String',DoutDur_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{4} ' ' i_str],...
        'Position',[.259 (size(StimParam,1)+1-i)*winstep .075 winheight],'BackgroundColor',[1 .7 .7],'userdata',[1 .7 .7],...
        'String',LRwdProb_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{5} ' ' i_str],...
        'Position',[.331 (size(StimParam,1)+1-i)*winstep .075 winheight],'BackgroundColor',[1 .7 .7],'userdata',[1 .7 .7],...
        'String',RRwdProb_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{6} ' ' i_str],...
        'Position',[.407 (size(StimParam,1)+1-i)*winstep .06 winheight],'BackgroundColor',[1 1 .5],'userdata',[1 1 .5],...
        'String',LRwdDelay_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{7} ' ' i_str],...
        'Position',[.466 (size(StimParam,1)+1-i)*winstep .06 winheight],'BackgroundColor',[1 1 .5],'userdata',[1 1 .5],...
        'String',RRwdDelay_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{8} ' ' i_str],...
        'Position',[.527 (size(StimParam,1)+1-i)*winstep .06 winheight],'BackgroundColor',[0 1 1],'userdata',[0 1 1],...
        'String',LRwdSize_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{9} ' ' i_str],...
        'Position',[.586 (size(StimParam,1)+1-i)*winstep .06 winheight],'BackgroundColor',[0 1 1],'userdata',[0 1 1],...
        'String',RRwdSize_List{i},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{10} ' ' i_str],...
        'Position',[.647 (size(StimParam,1)+1-i)*winstep .065 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,10},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{11} ' ' i_str],...
        'Position',[.712 (size(StimParam,1)+1-i)*winstep .09 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,11},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol(stimparamfig,'Style','edit','Units','normal','tag',[param_string{12} ' ' i_str],...
        'Position',[.803 (size(StimParam,1)+1-i)*winstep .20 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,12},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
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
        h=findobj(paramfig,'tag',[param_string{j} ' ' i_str]);
        if ~isempty(get(h,'userdata'))
            set(h,'BackgroundColor',get(h,'userdata'));
        else
            set(h,'BackgroundColor',[1 1 1]);
        end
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
        if ismember(param_string{j},{'left reward size' 'right reward size'})
            if ~ismember(get(h,'String'),{'1' '2' '3' '4'})
                set(h,'String',StimParam{i,j});
            end
        end
        StimParam{i,j}=get(h,'String');
    end
    if lNoGo_flag==1 && rNoGo_flag==1
        reward_ratio= [-1 -1];
    elseif left_reward_ratio==1 && right_reward_ratio==1
        reward_ratio= [1 1];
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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function restore_event(varargin)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin
    trial_events=varargin{1};
else
    trial_events=GetParam('rpbox','trial_events');
end

CountedTrial    =GetParam(me,'CountedTrial');
% Trial_Events    =GetParam(me,'Trial_Events','value');
% nTonePoke       =GetParam(me,'nTonePoke');
% Port_Side       =GetParam(me,'Port_Side');
Result          =GetParam(me,'Result');
missing_result_idx=find(Result(1:GetParam(me,'countedtrial'))==0);

end_of_trial_ind=trial_events(:,3)==512;
end_of_trial_ind=find([diff(end_of_trial_ind);0]& end_of_trial_ind);

for i=1:length(end_of_trial_ind)
    if i==1
        begin_of_trial_ind=1;
    else
        begin_of_trial_ind=end_of_trial_ind(i-1)+1;
    end
    Event=trial_events(begin_of_trial_ind:end_of_trial_ind(i),[3 4 2 5]); % [state,chan,event time, new state]
    SetParam(me,'CountedTrial',i-1);
    Setparam('rpbox','event','user',Event);
    update_event;
end
SetParam(me,'CountedTrial',CountedTrial);
% double check if anything goes wrong
Result2=GetParam(me,'Result');
% check if all non-processed trial is now processed
if sum(Result2((Result(1:CountedTrial)==0))==0)
    disp('not all non-processed trial is processed');
    SetParam(me,'Result',Result);
    % check if all processed trial is processed the same way
elseif sum((Result2((Result(1:CountedTrial)~=0))==Result((Result(1:CountedTrial)~=0)))~=1)
    disp('not all processed trial is processed the same way');
    SetParam(me,'Result',Result);
end