function out = AM2AFC(varargin)

global exper
global right1led left1led right1water left1water

if nargin > 0
    action = lower(varargin{1});
else
    action = lower(get(gcbo,'tag'));
end
warning off 'MATLAB:divideByZero'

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

        R=1;    %Right
        L=2;    %Left
        B=3;    %Both

        Blnk = 0;
        Ch_A= 2^3;
        Ch_B= 2^4;

        FC  =[2000 2500 3000 5000 5612 6300 7071 7937 8909 10000 11225 12599 14142 15874 17818 20000 22449 NaN NaN];   % frequency of choice, Hz
        FL ={'2k','2.5k','3k','5k','5.6k','6.3k','7k','7.9k','8.9k','10k','11k','12.6k','14.1k','15.8k','17.8k','20k','22.4k','Wav file','Wav file'};  % list of frequency of choice
        % also copy to line 312
        rc=9;
        lc=4;
        rf=FC(rc);
        lf=FC(lc);
        rl=FL{rc};
        ll=FL{lc};

        OdorCh=[Blnk Blnk  Blnk    Blnk      Blnk      Blnk  Blnk   Blnk  Blnk Blnk];
%         Freq  =[rf   2345    lf      rf        rf        lf    lf     rf  2345   lf ];  %Hz
%         Dur   =[400   400   400     400       400       400   400    400   400  400 ];  %msec
%         SPL   =[ 60  -100    60      60        60        60    60     60  -100   60 ];  %Max=PPdB SPL
%         Str   ={[rl ' 60dB 200ms'],'Odor B 200ms',['Odor B >' ll ' 200ms'],['Odor B =' rl ' 200ms'],['Odor A<' rl ' 200ms' ],['Odor B<' ll ' 200ms'],['Odor A =' ll ' 200ms'],['Odor A >' rl ' 200ms'],'Odor A 200ms',[ll ' 60dB 200ms']};
%       StimParam={carr,SPL,duration,AM_d,AM_f, LR_p, RR_p,Prob,     Stim
%       Name  ; }
        StimParam={'-1','35','400','80','40','  1',  '0','.5','AM40Hz-L 400ms';...
                   '-1','35','400','50','14','.95',  '0', '0','AM14Hz-L 400ms';...
                   '-1','35','400','50','20','.95',  '0', '0','AM20Hz-L 400ms';...
                   '-1','35','400','50','25','.45','.45', '0','AM25Hz-B 400ms';...
                   '-1','35','400','50','30',  '0','.95', '0','AM30Hz-R 400ms';...
                   '-1','35','400','50','36',  '0','.95', '0','AM36Hz-R 400ms';...
                   '-1','35','400','80','100', '0','  1','.5','AM100Hz-R 400ms';};
        InitParam(me,'StimParam','value',StimParam);
        Str        = StimParam(:,9)';
        Toneset_Str = {'basic'};        

        %         Freq=fliplr(Freq);
        %         Str=fliplr(Str);
        %         TmOut=fliplr(TmOut);

        JntGrp={[ 1  2 3;   % For ploting joint performance in the same column, ie, mean of tone 1 and 10 is ploted in a group.
                  8  7 6],[ 4 ] };    % Additional group lists can be added in the cell array.
        JntGrpXTitle={'aud' 'olf' 'odrB' 'odrA' 'A+B' 'AVG'};
        ScriptList={'none','sound L<-->R','sound R<-->L','Odor A<-->B','Odor B<-->A','Odor<-->sound','Sound<-->Odor','Aud<->AvB w/tone'};

        VPS_Freq=[  -1    -1    -1     -1     -1];  %Hz
        VPS_Dur =[  10    10    10     25     25];  %msec
        VPS_SPL =[ -10    65    55     65     55];  %Max=PPdB SPL
        VPS_Str ={'silence' '10ms-65dBwn' '10ms-55dBwn' '25ms-65dBwn' '25ms-55dBwn','XPDing'};
        InitParam(me,'VPS_Freq','value',VPS_Freq);
        InitParam(me,'VPS_Dur','value',VPS_Dur);
        InitParam(me,'VPS_SPL','value',VPS_SPL);

        WN_SPL =[ 50     40     30    -10 ];  %Max=PPdB SPL
        WN_Str ={'20dB atten' '30dB atten' '40dB atten' 'silence'};
        InitParam(me,'WN_SPL','value',WN_SPL);

        InitParam(me,'MaxTrial','value',1600);

        n=n+.2;
        InitParam(me,'LastTonePokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'LastTonePokeDur','label','Last TnPokeDur');
        InitParam(me,'LeftAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftAbort','label','Left Abort');
        InitParam(me,'RightAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'RightAbort','label','Right Abort');
        InitParam(me,'rWaterValveDur','ui','edit','value',.076,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'rWaterValveDur','label','R_WaterV_Dur');
        InitParam(me,'WN_for_Odor','ui','checkbox','value',0,'pref',0,'pos',[h+hs*5.9 n*vs hs*1.5 vs]);
        SetParamUI(me,'WN_for_Odor','label','','string','play wn for Odor');
        InitParam(me,'Tn_for_VP','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.5 n*vs hs*1.5 vs]);
        SetParamUI(me,'Tn_for_VP','label','','string','play tone for VP');
        InitParam(me,'ToneSet','ui','popupmenu','list',Toneset_Str,'value',1,'user',1,'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'ToneSet','label','Tn Ratio Setting');

        n=n+1;
        InitParam(me,'FirstTonePokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'FirstTonePokeDur','label','TnPokeDur (ms)');
        InitParam(me,'LeftFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftFalse','label','Left False');
        InitParam(me,'RightFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'RightFalse','label','Right False');
        InitParam(me,'lWaterValveDur','ui','edit','value',.082,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'lWaterValveDur','label','L_WaterV_Dur');
        InitParam(me,'WN_Level','ui','popupmenu','list',WN_Str,'value',4,'user',4,'pos',[h+hs*5.9 n*vs hs*.7 vs]);
        SetParamUI(me,'WN_Level','label','WhiteNoise_L');
        InitParam(me,'Ignore_Short_Poke','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.5 n*vs hs*1.5 vs]);
        SetParamUI(me,'Ignore_Short_Poke','label','','string','play full tone after PO');
        InitParam(me,'VP_Signal','ui','popupmenu','list',VPS_Str,'value',1,'user',1,'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'VP_Signal','label','VP_Signal');

        n=n+1;
        InitParam(me,'CountedTrial','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'CountedTrial','label','Counted Trial');
        InitParam(me,'LeftMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftMiss','label','Left Miss');
        InitParam(me,'RightMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'RightMiss','label','Right Miss');
        InitParam(me,'ValidTonePokeDur','ui','edit','value',0.05,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'ValidTonePokeDur','label','ValidPokeDur');
        InitParam(me,'DelayTone','ui','checkbox','value',1,'pref',0,'pos',[h+hs*5.9 n*vs hs*1 vs]);
        SetParamUI(me,'DelayTone','label','','string','Delay Tone');
        InitParam(me,'DelayOdor','ui','checkbox','value',1,'pref',0,'pos',[h+hs*6.7 n*vs hs*1 vs]);
        SetParamUI(me,'DelayOdor','label','','string','Delay Odor');
        InitParam(me,'GracePokeOutTime','ui','edit','value',150,'pos',[h+hs*7.5 n*vs hs*.7 vs]);
        SetParamUI(me,'GracePokeOutTime','label','Grace PO time');

        InitParam(me,'VP_Odor','ui','popupmenu','list',{'no odor' 'odor A' 'odor B'},'value',1,'user',[0 2^2+2^3 2^2+2^4],'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'VP_Odor','label','VP_Odor');

        n=n+1;
        InitParam(me,'ValidScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'ValidScore','label','Valid Score');
        InitParam(me,'LeftHit','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftHit','label','Left Hit');
        InitParam(me,'RightHit','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'RightHit','label','Right Hit');
        InitParam(me,'WaterAvailDur','ui','edit','value',3,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'WaterAvailDur','label','WaterAvailDur');
        InitParam(me,'ToneDelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*5.9 n*vs hs*.7 vs]);
        SetParamUI(me,'ToneDelaySchedule','label','Tn Delay (ms)');
        InitParam(me,'RewardDelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*7.5 n*vs hs*.7 vs]);
        SetParamUI(me,'RewardDelaySchedule','label','RwdDelay(ms)');
        InitParam(me,'TimeOut','ui','edit','value',4,'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'TimeOut','label','TimeOut');

        n=n+1;
        InitParam(me,'RecentScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'RecentScore','label','Recent Score =>');
        InitParam(me,'rLeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'rLeftScore','label','rLeftScore');
        InitParam(me,'rRightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'rRightScore','label','rRightScore');
        InitParam(me,'RecentHistory','ui','edit','value',20,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'RecentHistory','label','Recent History');
        InitParam(me,'maxToneDelay','ui','edit','value',100,'pos',[h+hs*5.9 n*vs hs*.7 vs]);
        SetParamUI(me,'maxToneDelay','label','maxToneDelay');
        InitParam(me,'maxRewardDelay','ui','edit','value',150,'pos',[h+hs*7.5 n*vs hs*.7 vs]);
        SetParamUI(me,'maxRewardDelay','label','maxRwdDelay');
        InitParam(me,'BlockLength','ui','edit','value',50,'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'BlockLength','label','Block Lgth');

        n=n+1;
        InitParam(me,'TotalScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'TotalScore','label','Total Score');
        InitParam(me,'LeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftScore','label','Left Score');
        InitParam(me,'RightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'RightScore','label','Right Score');
        InitParam(me,'DirectDelivery','ui','edit','value',0,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'DirectDelivery','label','Direct Delivery');
        InitParam(me,'minToneDelay','ui','edit','value',50,'pos',[h+hs*5.9 n*vs hs*.7 vs]);
        SetParamUI(me,'minToneDelay','label','minToneDelay');
        InitParam(me,'minRewardDelay','ui','edit','value',50,'pos',[h+hs*7.5 n*vs hs*.7 vs]);
        SetParamUI(me,'minRewardDelay','label','minRwdDelay');
        InitParam(me,'Script','ui','popupmenu','list',ScriptList,'value',1,'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'Script','label','add. Script');

        n=n+1;
        datapath=GetParam('control','datapath');
        setting_files=dir([datapath '\load_*_settings.mat']);
        Seting_Str{1}='none';
        if ~isempty(setting_files)
            for i=1:length(setting_files)
                str=str_sep(setting_files(i).name,'_');
                Seting_Str{i+1}=str{2};
            end
        end
        InitParam(me,'LoadRatSetting','ui','popupmenu','list',Seting_Str,'value',1,'user',1,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'LoadRatSetting','label','Load Rat Setting');
        InitParam(me,'LeftEarlyWithdraw','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftEarlyWithdraw','label','lErlyWthdr');
        InitParam(me,'RightEarlyWithdraw','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.6 vs]);
        SetParamUI(me,'RightEarlyWithdraw','label','rErlyWthdrw');
        InitParam(me,'SameSideLimit','ui','edit','value',3,'pos',[h+hs*4.3 n*vs hs*.7 vs]);
        SetParamUI(me,'SameSideLimit','label','SameSideLimit');
        InitParam(me,'UseMinToneDelay','ui','checkbox','value',0,'pref',0,'pos',[h+hs*5.9 n*vs hs*1.2 vs]);
        SetParamUI(me,'UseMinToneDelay','label','','string','TnDly=minToneDelay');
        InitParam(me,'UseMinRewardDelay','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.5 n*vs hs*1.5 vs]);
        SetParamUI(me,'UseMinRewardDelay','label','','string','RwdDly=minRewardDelay');        
        InitParam(me,'ITI','ui','edit','value',1,'pos',[h+hs*9.1 n*vs hs*.7 vs]);
        SetParamUI(me,'ITI','label','ITI');

        n=n+1;
        InitParam(me,'StimEditGUI','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5 n*vs hs*.75 vs]);
        SetParamUI(me,'StimEditGUI','label','','string','Edit Stimuli');
        InitParam(me,'UseTimeOutLED','ui','checkbox','value',0,'pref',0,'pos',[h+hs*5.9 n*vs hs*1.2 vs]);
        SetParamUI(me,'UseTimeOutLED','label','','string','TimeOut LED On');
        
        n=n+1.1;
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h n*vs hs*1.9 vs]);
        InitParam(me,'Miss_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2 n*vs hs*.425 vs]);
        SetParamUI(me,'Miss_Correction','label','','string','miss');
        InitParam(me,'False_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2.425 n*vs hs*.45 vs]);
        SetParamUI(me,'False_Correction','label','','string','false');
        InitParam(me,'Abort_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2.875 n*vs hs*1.4 vs]);
        SetParamUI(me,'Abort_Correction','label','','string','abort Correction in next');
        InitParam(me,'CorrectionTrial','ui','edit','value',5,'pref',0,'range',[1 10],'pos',[h+hs*4.2 n*vs hs*.25 vs]);
        SetParamUI(me,'CorrectionTrial','label','trials');
        InitParam(me,'ChangeSchedule','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5 n*vs hs*.75 vs]);
        SetParamUI(me,'ChangeSchedule','label','','string','New Schedule');

        InitParam(me,'ClearScore','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.5 n*vs hs*.8 vs]);
        SetParamUI(me,'ClearScore','label','','string','Clear Score');

        n=n+1.5;
        InitParam(me,'Stim_Disp','ui','disp','user',Str,'value',Str{1},'pref',0,'pos',[h n*vs hs*1.25 vs]);
        SetParamUI(me,'Stim_Disp','label','','HorizontalAlignment','Left');
        InitParam(me,'PlotAxes_Back','value',0,'user',0);
        InitParam(me,'PlotAxes_Forward','value',0,'user',0);
        InitParam(me,'SetPlotAxes_Back2Start','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.3 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back2Start','label','','string','|<<');
        InitParam(me,'SetPlotAxes_Back','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back','label','','string','<');
        InitParam(me,'SetPlotAxes_Default','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*6.4 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Default','label','','string','< reset >');
        InitParam(me,'SetPlotAxes_Forward','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*9.5 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward','label','','string','>');
        InitParam(me,'SetPlotAxes_Forward2End','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*10 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward2End','label','','string','>>|');

        InitParam(me,'Trial_Events','value',[],'trial',[]);

        InitParam(me,'OdorChannel','value',OdorCh);
        
%         nGrpLst=length(JntGrp);
%         for i=1:nGrpLst
%             JntGrp{i}=reshape(I(JntGrp{i}),size(JntGrp{i}));
%         end

        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        InitParam(me,'ToneFreq','value',BlankSchedule);
        InitParam(me,'ToneDur','value',BlankSchedule);
        InitParam(me,'ToneSPL','value',BlankSchedule);
        InitParam(me,'Schedule','value',BlankSchedule);
        InitParam(me,'ToneSchedule','value',BlankSchedule);
        InitParam(me,'ToneDelaySchedule','user',BlankSchedule);
        InitParam(me,'RewardDelaySchedule','user',BlankSchedule);
        InitParam(me,'Port_Side','value',BlankSchedule);
        InitParam(me,'Result','value',BlankSchedule);
        InitParam(me,'TonePokeDur','value',BlankSchedule);
        InitParam(me,'nTonePoke','value',BlankSchedule);
        InitParam(me,'JntGroup','value',JntGrp);
        InitParam(me,'JntGrpXTitle','value',JntGrpXTitle);
        InitParam(me,'WPort_in2LastOut','value',BlankSchedule,'user',0);
        InitParam(me,'WPort_in2_2ndLastOut','value',BlankSchedule);

        InitParam(me,'Beep','value',[]);
        beep=UpdateSounds(1:length(Str));
        InitParam(me,'vp_sound','value',[]);
        vp_sound=InitVP_Sound;
        change_schedule;
        
        fsm = rpbox('getstatemachine');
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) sound_trig(-1:none) pre on refrac])
        fsm = SetInputEvents(fsm, [1 -1 2 -2 3 -3 0 ], 'ai'); %'0' for virtual inputs (sched wave inputs)
        fsm = SetOutputRouting(fsm, { struct('type', 'dout', 'data', '0-30') ; ...
                                      struct('type', 'ext', 'data', '0') ; ...
                                      struct('type', 'sched_wave', 'data', '')});
        [state_matrix rdd]=state_transition_matrix;
        fsm = SetScheduledWaves(fsm,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        fsm = SetStateMatrix(fsm, [0 0 0 0 0 0 0 0 180 0 0 0]);
        fsm = SetStateMatrix(fsm, state_matrix);
        fsm = rpbox('setstatemachine', fsm);

        rpbox('InitRPSound');
        rpbox('houselightoff');
        ToneSchedule=GetParam(me,'ToneSchedule');
        next_tone=ToneSchedule(GetParam(me,'CountedTrial')+1);
        rpbox('loadrp3stereosound',{beep{next_tone}+fresh_wn(next_tone),vp_sound{GetParam(me,'VP_Signal')}});
        figure_property=get(fig);
        if isfield(figure_property,'PaperPositionMode')
            set(fig,'PaperPositionMode','auto');
        end
        set(fig,'pos',[140 100 hs*11 (n+26)*vs],'visible','on');
        update_plot;

    case 'trialend'
        
    case 'stimeditgui'
        StimEditGUI;

    case 'setstimparams'
        StimParam=SetStimParams;
        UpdateSounds(1:size(StimParam,1));
        eval([me '(''changeschedule'');']);
        Str        = StimParam(:,9)';
        SetParam(me,'Stim_Disp','user',Str);

    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        if Getparam(me,'ClearScore')
            clear_score;
        end
        SetParam(me,'Trial_Events','value',[],'trial',[]);
        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        SetParam(me,'Schedule','value',BlankSchedule);
        SetParam(me,'ToneFreq','value',BlankSchedule);
        SetParam(me,'ToneDur','value',BlankSchedule);
        SetParam(me,'ToneSPL','value',BlankSchedule);
        SetParam(me,'Port_Side','value',BlankSchedule);
        SetParam(me,'Result','value',BlankSchedule);
        SetParam(me,'TonePokeDur','value',BlankSchedule);
        SetParam(me,'nTonePoke','value',BlankSchedule);
        change_schedule(GetParam(me,'MaxTrial'));
        update_plot;
        rpbox('InitRPSound');
        %rpbox('InitRP3StereoSound');
        rpbox('houselightoff');
        fsm = rpbox('getstatemachine');
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) sound_trig(-1:none) pre on refrac])
        fsm = SetScheduledWaves(fsm,[0 6 -1 5 0 1 1 0.00]);  %sched_wave for fixed trial length
        fsm = SetInputEvents(fsm, [1 -1 2 -2 3 -3 0 ], 'ai'); %'0' for virtual inputs (sched wave inputs)
        fsm = SetOutputRouting(fsm, { struct('type', 'dout', 'data', '0-30') ; ...
                                      struct('type', 'ext', 'data', '0') ; ...
                                      struct('type', 'sched_wave', 'data', '')});
        [state_matrix rdd]=state_transition_matrix;
        fsm = SetScheduledWaves(fsm,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        fsm = SetStateMatrix(fsm, [0 0 0 0 0 0 0 0 180 0 0 0]);
        RPbox('send_matrix',state_matrix);
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
        eval([me '(''script'')']);
        ToneSchedule=GetParam(me,'ToneSchedule');
        next_tone=ToneSchedule(GetParam(me,'CountedTrial')+1);
        rpbox('loadrp3stereosound',{beep{next_tone}+fresh_wn(next_tone),vp_sound{GetParam(me,'VP_Signal')}});
        Message('control','');

    case {'lwatervalvedur' 'rwatervalvedur'}
        fsm = rpbox('getstatemachine');
        [state_matrix rdd]=state_transition_matrix;
        fsm = SetScheduledWaves(fsm,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        RPbox('send_matrix',state_matrix);

    case 'toneset'
        setting=GetParam(me,'ToneSet');

    case 'vp_signal'
        if GetParam(me,'VP_Signal')>1
            %             SetParam(me,'Tn_for_VP',1);
            SetParam(me,'VP_Signal','user',GetParam(me,'VP_Signal'));
        end
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
        ToneSchedule=GetParam(me,'ToneSchedule');
        next_tone=ToneSchedule(GetParam(me,'CountedTrial')+1);
        %         rpbox('LoadRPSound',{beep{next_tone}+fresh_wn(next_tone),vp_sound{GetParam(me,'VP_Signal')}});
        rpbox('loadrp3stereosound',{beep{next_tone}+fresh_wn(next_tone),vp_sound{GetParam(me,'VP_Signal')}});

    case 'tn_for_vp'
        if GetParam(me,'Tn_for_VP')
            SetParam(me,'VP_Signal',1);
        else
            SetParam(me,'VP_Signal',GetParam(me,'VP_Signal','user'));
        end
        eval([me '(''vp_signal'')']);

    case 'wn_level'
        beep=GetParam(me,'beep');
        vp_sound=GetParam(me,'vp_sound');
        ToneSchedule=GetParam(me,'ToneSchedule');
        next_tone=ToneSchedule(GetParam(me,'CountedTrial')+1);
        %         rpbox('LoadRPSound',{beep{next_tone}+fresh_wn(next_tone),vp_sound{GetParam(me,'VP_Signal')}});
        rpbox('loadrp3stereosound',{beep{next_tone}+fresh_wn(next_tone),vp_sound{GetParam(me,'VP_Signal')}});

    case {'init_schedule','changeschedule'}
        change_schedule;
        if ~getparam('rpbox','run')
            fsm = rpbox('getstatemachine');
            [state_matrix rdd]=state_transition_matrix;
            fsm = SetScheduledWaves(fsm,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
            RPbox('send_matrix',state_matrix);
            beep=GetParam(me,'beep');
            ToneSchedule=GetParam(me,'ToneSchedule');
            rpbox('loadrp3stereosound',{beep{ToneSchedule(GetParam(me,'CountedTrial')+1)}});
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

        SetParam(me,'TotalScore',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse+RightAbort+LeftAbort));
        SetParam(me,'ValidScore',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse));
        SetParam(me,'RightScore',RightHit/(RightHit+RightMiss+LeftFalse));
        SetParam(me,'LeftScore',LeftHit/(LeftHit+LeftMiss+RightFalse));

        RcntHis=GetParam(me,'RecentHistory');
        rcnt_trial=max(1,CountedTrial-RcntHis):CountedTrial;
        rRightHit   =size(find(Result(rcnt_trial)==1 & Port_Side(rcnt_trial)==1),2);
        rLeftHit    =size(find(Result(rcnt_trial)==1 & Port_Side(rcnt_trial)==2),2);
        rRightScore =rRightHit/size(find(Port_Side(rcnt_trial)==1),2);
        rLeftScore  =rLeftHit/size(find(Port_Side(rcnt_trial)==2),2);
        SetParam(me,'rRightScore',rRightScore);
        SetParam(me,'rLeftScore',rLeftScore);
        SetParam(me,'RecentScore',(rRightHit+ rLeftHit)/length(rcnt_trial) );

        SetParam(me,'CountedTrial',CountedTrial);
        SetParam(me,'Trial_Events','trial',[Trial_Events {New_Events} ]);
        SetParam(me,'Trial_Events','value',[]);
        eval([me '(''script'');']);
        ToneSchedule=GetParam(me,'ToneSchedule');
        Schedule=GetParam(me,'Schedule');
        ToneFreq = GetParam(me,'ToneFreq');
        ToneDur  = GetParam(me,'ToneDur');
        ToneSPL  = GetParam(me,'ToneSPL');
        Port_Side       =GetParam(me,'Port_Side');
        if (GetParam(me,'False_Correction') & Result(CountedTrial)==2)|(GetParam(me,'Miss_Correction') & Result(CountedTrial)==3)|...
                (GetParam(me,'Abort_Correction') & Result(CountedTrial)==4)
            Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
            Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
            Port_Side(CountedTrial+Delay_correction)=pts;
            ToneFreq(CountedTrial+Delay_correction)=ToneFreq(CountedTrial);
            ToneDur(CountedTrial+Delay_correction) =ToneDur(CountedTrial);
            ToneSPL(CountedTrial+Delay_correction) =ToneSPL(CountedTrial);
            ToneSchedule(CountedTrial+Delay_correction)=ToneSchedule(CountedTrial);
            SetParam(me,'ToneSchedule',ToneSchedule);
            SetParam(me,'Schedule',Schedule);
            SetParam(me,'Port_Side',Port_Side);
            SetParam(me,'ToneFreq',ToneFreq);
            SetParam(me,'ToneDur',ToneDur);
            SetParam(me,'ToneSPL',ToneSPL);
        end
        beep=GetParam(me,'beep');
        next_tone=ToneSchedule(CountedTrial+1);
        %         rpbox('LoadRPSound',{beep{next_tone}+fresh_wn(next_tone)});
        rpbox('loadrp3stereosound',{beep{next_tone}+fresh_wn(next_tone)});
        update_plot;
        fsm = rpbox('getstatemachine');
        [state_matrix rdd]=state_transition_matrix;
        fsm = SetScheduledWaves(fsm,[0 6  -1 -1 0 rdd .001 0.00]);  %sched_wave for fixed trial length
        RPbox('send_matrix',state_matrix);
        datapath=GetParam('control','datapath');
        str=GetParam(me,'LoadRatSetting','list');
        str=str{GetParam(me,'LoadRatSetting')};
        if ~strcmp(str,'none') & mod(CountedTrial,20)==1
            ds=str_sep(datestr(date,26),'/');
            ds=[ds{1} ds{2} ds{3}];
            save([datapath '\' str '_' ds  '_' me '_autosave.mat'],'exper');
        end
    case 'script'
        CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run')+ (GetParam(me,'CountedTrial')==0)+1;
        if GetParam(me,'Script')==2
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=5
                SetParam(me,'ToneSet',5);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=6
                SetParam(me,'ToneSet',6);
                eval([me '(''toneset'')']);
            end
        elseif GetParam(me,'Script')==3
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=6
                SetParam(me,'ToneSet',6);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=5
                SetParam(me,'ToneSet',5);
                eval([me '(''toneset'')']);
            end
        elseif GetParam(me,'Script')==4
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=2
                SetParam(me,'ToneSet',2);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=3
                SetParam(me,'ToneSet',3);
                eval([me '(''toneset'')']);
            end
        elseif GetParam(me,'Script')==5
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=3
                SetParam(me,'ToneSet',3);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=2
                SetParam(me,'ToneSet',2);
                eval([me '(''toneset'')']);
            end
        elseif GetParam(me,'Script')==6
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=1
                SetParam(me,'ToneSet',1);
                %                 SetParam(me,'ValidTonePokeDur',0.1);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                %                 SetParam(me,'ValidTonePokeDur',0.03);
                eval([me '(''toneset'')']);
            end
        elseif GetParam(me,'Script')==7
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                %                 SetParam(me,'ValidTonePokeDur',0.03);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=1
                SetParam(me,'ToneSet',1);
                %                 SetParam(me,'ValidTonePokeDur',0.1);
                eval([me '(''toneset'')']);
            end
        elseif GetParam(me,'Script')==8
            if  mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                eval([me '(''toneset'')']);
            elseif ~mod(ceil(CountedTrial/GetParam(me,'BlockLength')),2) & GetParam(me,'ToneSet')~=8
                SetParam(me,'ToneSet',8);
                eval([me '(''toneset'')']);
            end
        end

    case 'restore'
        var=lower(...
            {'LastTonePokeDur' 'LeftAbort'  'RightAbort'  'rWaterValveDur'   'WN_for_Odor'       'Tn_for_VP'            'VP_Signal'...
            'FirstTonePokeDur' 'LeftFalse'  'RightFalse'  'lWaterValveDur'   'WN_Level'          'Ignore_Short_Poke'    'ToneSet'...
            'CountedTrial'     'LeftMiss'   'RightMiss'   'ValidTonePokeDur' 'DelayTone' 'DelayOdor' 'GracePokeOutTime' 'VP_Odor' ...
            'ValidScore'       'LeftHit'    'RightHit'    'WaterAvailDur'    'ToneDelaySchedule' 'RewardDelaySchedule'  'TimeOut'...
            'RecentScore'      'rLeftScore' 'rRightScore' 'RecentHistory'    'maxToneDelay'      'maxRewardDelay'       'BlockLength'...
            'TotalScore'       'LeftScore'  'RightScore'  'DirectDelivery'   'minToneDelay'      'minRewardDelay'       'Script'...
            'stimparam'        'LeftEarlyWithdraw' 'RightEarlyWithdraw' ...  
            'LoadRatSetting'  'Stim_Disp'   'SameSideLimit'    'UseMinToneDelay'   'UseMinRewardDelay'    'ITI'    'UseTimeOutLED'});
        for i=1:length(var)
            fig=findobj('tag',me,'type','figure');
            h=findobj(fig,'tag',var{i});
            h_pb=findobj(fig,'tag',var{i},'style','pushbutton');
            h=h(h~=h_pb);
            Setparam(me,var{i},'h',h);
            if isfield(exper.am2afc.param,var{i})
                Setparam(me,var{i},'value',getparam(me,var{i}));
            end
        end
        StimParam=getparam(me,'stimparam');
        UpdateSounds(1:size(StimParam,1));
        eval([me '(''changeschedule'');']);
        Str        = StimParam(:,9)';
        SetParam(me,'Stim_Disp','user',Str);
        
    case 'saveratsetting'
        var=lower(...
            {'rWaterValveDur'   'WN_for_Odor'       'Tn_for_VP'            'VP_Signal'...
             'lWaterValveDur'   'WN_Level'          'Ignore_Short_Poke'    'ToneSet'...
             'ValidTonePokeDur' 'DelayTone' 'DelayOdor' 'GracePokeOutTime' 'VP_Odor' ...
             'WaterAvailDur'    'ToneDelaySchedule' 'RewardDelaySchedule'  'TimeOut'...
             'RecentHistory'    'maxToneDelay'      'maxRewardDelay'       'BlockLength'...
             'DirectDelivery'   'minToneDelay'      'minRewardDelay'       'Script'...
             'SameSideLimit'    'UseMinToneDelay'   'UseMinRewardDelay'    'ITI'    'stimparam' 'UseTimeOutLED'});
        [filename, pathname] = uigetfile({'*.mat','rat behavior .mat data file'},'pick a mat file');
        temp_setting=load([pathname filename]);
        rat_settings=struct;
        for i=1:length(var)
            rat_settings.(var{i})=temp_setting.exper.(me).param.(var{i}).value;
        end
        out=rat_settings;
        rat_name=str_sep(filename,'_');
        save([getparam('control','datapath') '\load_' rat_name{1} '_settings.mat'],'rat_settings');
        
    case 'saveexpersetting'
        var=lower(...
            {'rWaterValveDur'   'WN_for_Odor'       'Tn_for_VP'            'VP_Signal'...
             'lWaterValveDur'   'WN_Level'          'Ignore_Short_Poke'    'ToneSet'...
             'ValidTonePokeDur' 'DelayTone' 'DelayOdor' 'GracePokeOutTime' 'VP_Odor' ...
             'WaterAvailDur'    'ToneDelaySchedule' 'RewardDelaySchedule'  'TimeOut'...
             'RecentHistory'    'maxToneDelay'      'maxRewardDelay'       'BlockLength'...
             'DirectDelivery'   'minToneDelay'      'minRewardDelay'       'Script'...
             'SameSideLimit'    'UseMinToneDelay'   'UseMinRewardDelay'    'ITI'    'stimparam' 'UseTimeOutLED'});
        rat_settings=struct;
        for i=1:length(var)
            rat_settings.(var{i})=Getparam(me,var{i},'value');
        end
        out=rat_settings;
        str=GetParam(me,'LoadRatSetting','list');
        str=str{GetParam(me,'LoadRatSetting')};
        if ~strcmp(str,'none')
            save([getparam('control','datapath') '\load_' str '_settings.mat'],'rat_settings');
        else
            disp('Did not specify the rat name');
        end
        
    case 'loadratsetting'
        datapath=GetParam('control','datapath');
        str=GetParam(me,'LoadRatSetting','list');
        str=str{GetParam(me,'LoadRatSetting')};
        if ~strcmp(str,'none')
            load([datapath '\load_' str '_settings.mat']);
            fn=fieldnames(rat_settings);
            for i=1:length(fn)
                Setparam(me,fn{i},'value',rat_settings.(fn{i}));
            end
            out=rat_settings;
        end
        UpdateSounds(1:size(rat_settings.stimparam,1));
        eval([me '(''changeschedule'');']);
        StimParam=GetParam(me,'stimparam');
        Str        = StimParam(:,9)';
        SetParam(me,'Stim_Disp','user',Str);
        
    case 'close'
        toclose=findobj('Type','figure','Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);
        close(toclose);
        fsm = rpbox('getstatemachine');
        %SetScheduledWaves(machine, [trig_id(2^id for use) alin_col alout_col(-1:none) dioline(-1:none) pre on refrac])
        fsm = SetInputEvents(fsm, [1 -1 2 -2 3 -3 ], 'ai'); %'0' for virtual inputs (sched wave inputs)
        fsm = SetOutputRouting(fsm, { struct('type', 'dout', 'data', '0-30') ; ...
                                      struct('type', 'sound', 'data', '0')});
        global fake_rp_box
        if fake_rp_box~=3
            fsm = ClearScheduledWaves(fsm);
        end
        fsm = SetStateMatrix(fsm, [0 0 0 0 0 0 0 180 0 0 ]);                          
        rpbox('setstatemachine', fsm);
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=UpdateSounds(Tn_index)
RPFs = get_generic('sampling_rate');
beep=GetParam(me,'beep');
StimParam   = GetParam(me,'StimParam','value');

left_FilterPath=[GetParam('rpbox','protocol_path') '\PPfilter_left.mat'];
right_FilterPath=[GetParam('rpbox','protocol_path') '\PPfilter_right.mat'];
if ( size(dir(left_FilterPath),1) == 1 )
    PP_left=load(left_FilterPath);
    PP_left=PP_left.PP;
    message(me,'PPfilter found! Generating Calibrated Tones');
else
    PP_left=[];
    message(me,'Generating Non-calibrated Tones');
end
if ( size(dir(right_FilterPath),1) == 1 )
    PP_right=load(right_FilterPath);
    PP_right=PP_right.PP;
    message(me,'PPfilter found! Generating Calibrated Tones');
else
    PP_right=[];
    message(me,'Generating Non-calibrated Tones');
end

Freq=str2double(StimParam(:,1));
SPL=str2double(StimParam(:,2));
Dur=str2double(StimParam(:,3));  %ms
AM_depth=str2double(StimParam(:,4))/100; %%
AM_freq=str2double(StimParam(:,5));

n_tones=length(Freq);
ToneAttenuation = ones(n_tones,1)*70 -SPL;

for tn=Tn_index
    if isempty(PP_left) | Freq(tn)== -1
        ToneAttenuation_adj_left = ToneAttenuation(tn);
    else
        if log10(Freq(tn))>PP_left.breaks(end) || log10(Freq(tn))<PP_left.breaks(1)
            error('Frequency out of calibration filter range');
        end
%         ToneAttenuation_adj_left= ToneAttenuation(tn) - ppval(PP_left, log10(Freq(tn)));
        ToneAttenuation_adj_left = ToneAttenuation(tn) - interp1(PP_left.breaks',ppval(PP_left,PP_left.breaks)',log10(Freq(tn)));

        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_left = ToneAttenuation_adj_left .* (ToneAttenuation_adj_left > 0);
    end
    if isempty(PP_right) | Freq(tn)== -1
        ToneAttenuation_adj_right = ToneAttenuation(tn);
    else
        ToneAttenuation_adj_right= ToneAttenuation(tn) - interp1(PP_right.breaks',ppval(PP_right,PP_right.breaks)',log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero
        % attenuation.
        ToneAttenuation_adj_right = ToneAttenuation_adj_right .* (ToneAttenuation_adj_right > 0);
    end
    beep_left = 1 * makebeep(RPFs, ToneAttenuation_adj_left ,Freq(tn), Dur(tn),3);
    beep_right= 1 * makebeep(RPFs, ToneAttenuation_adj_right,Freq(tn), Dur(tn),3);
    AM_envelpoe=1 * makebeep(RPFs,             0         ,AM_freq(tn), Dur(tn),.5);
    AM_envelpoe=(1-0.5*AM_depth(tn))+(0.5*AM_depth(tn))*AM_envelpoe;
    beep{tn} = [beep_left.*AM_envelpoe;beep_right.*AM_envelpoe];
end
SetParam(me,'beep',beep);
out=beep;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=fresh_wn(next_tone)

StimParam   = GetParam(me,'StimParam','value');
Freq=str2double(StimParam(:,1));
SPL=str2double(StimParam(:,2));
Dur=str2double(StimParam(:,3));  %ms
WN_SPL =GetParam(me,'WN_SPL');
OdorCh =GetParam(me,'OdorChannel');
OdorCh =OdorCh(next_tone);
RPFs = get_generic('sampling_rate');
if OdorCh && ~GetParam(me,'WN_for_Odor')
    wn_mono= 1 * makebeep(RPFs, 200 ,-1, Dur(next_tone),3);
    wn     = [wn_mono;wn_mono];
else
    Attenuation = 70 - WN_SPL(GetParam(me,'wn_level'));
    wn_mono= 1 * makebeep(RPFs, Attenuation ,-1, Dur(next_tone),3);
    wn     = [wn_mono;wn_mono];
end
out=wn;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [state_matrix rdd]=state_transition_matrix
% varargin={vpd,wad,pts,tnd,tmo}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8)
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
global center1led right1led left1led right1water left1water
r1w=right1water;
l1w=left1water;
tol=center1led+right1led+left1led;
to2=tol*GetParam(me,'UseTimeOutLED');
CountedTrial = GetParam(me,'CountedTrial')+1;
dd=(GetParam(me,'DirectDelivery')>CountedTrial)*3;
vpd=GetParam(me,'ValidTonePokeDur');
if vpd < 0.001 % vpd has to be larger than the sampling reate of RPDevice
    vpd=0.001;  % sec
end
wad=GetParam(me,'WaterAvailDur');
Port_Side=GetParam(me,'Port_Side');
pts=Port_Side(CountedTrial);         % water port_side 1:Right, 2:Left, 3:Both
ToneSchedule=GetParam(me,'ToneSchedule');
ToneDelaySchedule=GetParam(me,'ToneDelaySchedule','user');
RewardDelaySchedule=GetParam(me,'RewardDelaySchedule','user');
och=GetParam(me,'OdorChannel');
och=och(ToneSchedule((CountedTrial)));
odr=och + (2^2)*(och>0);
dlo=GetParam(me,'DelayOdor');
dlo=odr*(~dlo);
vpo_ch=GetParam(me,'VP_Odor','user');
vpo=vpo_ch(GetParam(me,'VP_Odor'));
dlt=GetParam(me,'DelayTone');
dlt=1*(~dlt);
tnd=GetParam(me,'ToneDur');
tnd=tnd(CountedTrial)/1000;
iti=GetParam(me,'ITI');
tmo=GetParam(me,'TimeOut');
lvd=GetParam(me,'lWaterValveDur');
rvd=GetParam(me,'rWaterValveDur');

ltd=(tnd-vpd);  %leftover tone duration
ltd=ltd*(ltd>0);
if  0 < ltd & ltd < 0.001  % ltd has to be larger than the sampling reate of RPDevice
    ltd=0.001;  % sec
end
if GetParam(me,'UseMinToneDelay')
    dly=GetParam(me,'minToneDelay')/1000;
else
    dly=(GetParam(me,'minToneDelay')+exp(-rand)*(GetParam(me,'maxToneDelay')-GetParam(me,'minToneDelay'))/(exp(1)-1))/1000;
end
if dly < 0.001
    dly=0.001;
end
ToneDelaySchedule(CountedTrial)=dly;
SetParam(me,'ToneDelaySchedule','value',dly*1000,'user',ToneDelaySchedule);

if GetParam(me,'UseMinRewardDelay')
    rdd=GetParam(me,'minRewardDelay')/1000;
else
    DelayTau = 2.5;
    DelayMin = GetParam(me,'minRewardDelay')/1000;
    DelayMax = GetParam(me,'maxRewardDelay')/1000;
    x=DelayMin+DelayMax;
    while x>(DelayMax-DelayMin)
        x=exprnd(DelayTau,1,1);
    end
    rdd = DelayMin + x;
end
if rdd < 0.001
    rdd=0.001;
end
RewardDelaySchedule(CountedTrial)=rdd;
SetParam(me,'RewardDelaySchedule','value',rdd*1000,'user',RewardDelaySchedule);

vpt=GetParam(me,'Tn_for_VP')*(2^1);
gpo=GetParam(me,'GracePokeOutTime')/1000;
igs=GetParam(me,'Ignore_Short_Poke');
        
if pts+dd==0
    wad=999;
    rdd=2*rdd;
    state_transition_matrix=[ ...                               % No Reward WAD=inf
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp       Timer DIO  AO SChWv
       42   42   0    0   0    0    0     1           iti   0    0    0;   % State  0 "ITI-State"
       32    1   1    1   1    1    1     1           180   0    0    0;   % State  1 "Pre-State"
        2    1   2    2   2    2    2     3       dly*3/4  odr  dlt   0;   % State  2 "Center Poke in, before tone on / Start Odor delivery"
        3    8   3    3   3    3    3     4+(ltd==0)  vpd  odr 1-dlt  0;   % State  3 "tone on"
        4    5  33    4  34    4    4     5           ltd  odr   0    0;   % State  4 "pre- Center Poke out"
        6    6  33    5  34    5    5    10           wad  vpo igs-1  0;   % State  5 "Valid Poke Signal"
        6    6  33    6  34    6    6    10           wad   0    0    0;   % State  6 "Reward Avaiable Dur"
        7    7   7    7   7    7    7   512           rvd   0    0    0;   % State  7 "Valid Poke ==> Water!!! :)"
        8    8   8    8   8    8    8   512           tmo  tol  -1    0;   % State  8 "ShortPoke => Abort => House Light "
        9    9   9    9   9    9    9   512           tmo  to2   0    0;   % State  9 "FalsePoke, wrong side => House Light "
       10   10  10   10  10   10   10   512           tmo  to2   0    0;   % State 10 "ValidTonePoke but missed reward => House Light "
        zeros(21,12);
       32    1  32   32  32   32   32     2         dly/4   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
       33   33  33   33  33   33   33    36          .001   0   vpt   1;   % State 33 "Left Valid Poke ==> Set ScheduleWave!!! :)"
       34   34  34   34  34   34   34    39          .001   0   vpt   1;   % State 34 "Right Valid Poke ==> Set ScheduleWave!!! :)"
      512  512 512  512 512  512  512     0           999   0    0    0;   % State 35 "End Of Trial"
       36   36  36   37   9    9    7     7           rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
       10   10  36   37   9    9   38    10           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
       10   10   7   38   9    9   38    10           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay    
       39   39   9    9  39   40    7     7           rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
       10   10   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
       10   10   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
       42   42  42   42  42   42   42     0         0.001   0    0    0;]; % State 42 poke-in in ITI state, reset ITI timer
elseif pts+dd==1
    state_transition_matrix=[ ...                               % Right Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0    0   0    0   0    0    0     1           iti   0    0    0;   % State  0 "ITI-State"
       32    1   1    1   1    1    1     1           180   0    0    0;   % State  1 "Pre-State"
        2    1   2    2   2    2    2     3       dly*3/4   odr dlt   0;   % State  2 "Center Poke in, before tone on / Start Odor delivery"
        3    8   3    3   3    3    3     4+(ltd==0)  vpd   odr 1-dlt 0;   % State  3 "tone on"
        4    5   9    4  34    4    4     5           ltd   odr  0    0;   % State  4 "pre- Center Poke out"
        6    6   9    5  34    5    5    10           wad   vpo igs-1 0;   % State  5 "Valid Poke Signal"
        6    6   9    6  34    6    6    10           wad   0    0    0;   % State  6 "Reward Avaiable Dur"
        7    7   7    7   7    7    7   512           rvd   r1w  0    0;   % State  7 "Valid Poke ==> Water!!! :)"
        8    8   8    8   8    8    8   512           tmo   tol -1    0;   % State  8 "ShortPoke => Abort => House Light "
        9    9   9    9   9    9    9   512           tmo   to2  0    0;   % State  9 "FalsePoke, wrong side => House Light "
        10   10  10   10  10   10   10  512           tmo   to2  0    0;   % State 10 "ValidTonePoke but missed reward => House Light "
        zeros(21,12);
       32    1  32   32  32   32   32     2         dly/4   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
       33   33  33   33  33   33   33    36          .001   0   vpt   1;   % State 33 "Left Valid Poke ==> Set ScheduleWave!!! :)"
       34   34  34   34  34   34   34    39          .001   0   vpt   1;   % State 34 "Right Valid Poke ==> Set ScheduleWave!!! :)"
      512  512 512  512 512  512  512     0           999   0    0    0;   % State 35 "End Of Trial"
       36   36  36   37   9    9    7     7         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
       10   10  36   37   9    9   38    10           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
       10   10   7   38   9    9   38    10           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay    
       39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
       10   10   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
       10   10   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
       42   42  42   42  42   42   42     0         0.001   0    0    0;]; % State 42 poke-in in ITI state, reset ITI timer
elseif pts+dd==2
    state_transition_matrix=[ ...                               % Left Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        42   42  0    0   0    0     0    11           iti   0    0    0;   % State 0 "ITI-State"
        zeros(10,12);
        32   11  11   11  11   11   11    11           180   0    0    0;   % State 11 "Pre-State"
        12   11  12   12  12   12   12    13       dly*3/4   odr dlt   0;   % State 12 "Center Poke in, before tone on / Start Odor delivery"
        13   18  13   13  13   13   13    14+(ltd==0)  vpd   odr 1-dlt 0;   % State 13 "tone on"
        14   15  33   14  19   14   14    15           ltd   odr  0    0;   % State 14 "pre- Center Poke out"
        16   16  33   15  19   15   15    20           wad   vpo igs-1 0;   % State 15 "Reward Avaiable Dur"
        16   16  33   16  19   16   16    20           wad   0    0    0;   % State 16 "Reward Avaiable Dur"
        17   17  17   17  17   17   17   512           lvd  l1w   0    0;   % State 17 "Valid Poke ==> Water!!! :)"
        18   18  18   18  18   18   18   512           tmo  tol  -1    0;   % State 18 "ShortPoke => Abort => House Light "
        19   19  19   19  19   19   19   512           tmo  to2   0    0;   % State 19 "FalsePoke, wrong side => House Light "
        20   20  20   20  20   20   20   512           tmo  to2   0    0;   % State 20 "ValidTonePoke but missed reward => House Light "
        zeros(11,12);
        32   11  32   32  32   32   32    12         dly/4   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0   vpt   1;   % State 33 "Left Valid Poke ==> Set ScheduleWave!!! :)"
        34   34  34   34  34   34   34    39          .001   0   vpt   1;   % State 34 "Right Valid Poke ==> Set ScheduleWave!!! :)"
       512  512 512  512 512  512  512     0           999   0    0    0;   % State 35 "End Of Trial"
        36   36  36   37  19   19   17    17         2*rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        20   20  36   37  19   19   38    20           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        20   20  17   38  19   19   38    20           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39   9    9  39   40    7     7         2*rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        10   10   9    9  39   40   41    10           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        10   10   9    9   7   41   41    10           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0         0.001   0    0    0;]; % State 42 poke-in in ITI state, reset ITI timer
    
elseif pts+dd==3
    state_transition_matrix=[ ...                               % Both Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO AO
        42   42  0    0   0    0    0    21           iti    0    0    0;   % State 0 "ITI-State"
        zeros(20,12);                   
        32   21  21   21  21   21   21    21           180   0    0    0;   % State 21 "Pre-State"
        22   21  22   22  22   22   22    23       dly*3/4   odr dlt   0;   % State 22 "Center Poke in, before tone on / Start Odor delivery"
        23   29  23   23  23   23   23    24+(ltd==0)  vpd   odr 1-dlt 0;   % State 23 "tone on"
        24   25  33   24  34   24   24    25           ltd   odr  0    0;   % State 24 "pre- Center Poke out"
        26   26  33   25  34   25   25    31           wad   vpo igs-1 0;   % State 25 "Reward Avaiable Dur"
        26   26  33   26  34   26   26    31           wad   0    0    0;   % State 26 "Reward Avaiable Dur"
        27   27  27   27  27   27   27   512           lvd   l1w  0    0;   % State 27 "Valid Poke ==> Water!!! :)"
        28   28  28   28  28   28   28   512           rvd   r1w  0    0;   % State 28 "Valid Poke ==> Water!!! :)"
        29   29  29   29  29   29   29   512           tmo   tol -1    0;   % State 29 "ShortPoke => Abort => House Light "
        30   30  30   30  30   30   30   512           tmo   to2  0    0;   % State 30 "FalsePoke, wrong side => House Light "
        31   31  31   31  31   31   31   512           tmo   to2  0    0;   % State 31 "ValidTonePoke but missed reward => House Light "
        32   21  32   32  32   32   32    22         dly/4   dlo  0    0;   % State 32 "Center Poke in, before tone on / Delay Odor delivery"
        33   33  33   33  33   33   33    36          .001   0   vpt   1;   % State 33 "Left Valid Poke ==> Set ScheduleWave!!! :)"
        34   34  34   34  34   34   34    39          .001   0   vpt   1;   % State 34 "Right Valid Poke ==> Set ScheduleWave!!! :)"
        35   35  35   35  35   35   35     0           999   0    0    0;   % State 35 "End Of Trial"
        36   36  36   37  39   40   27    27           rdd   0    0    0;   % State 36 " Reward Delay time ==> Wait for water!!! :)"
        31   31  36   37  39   40   38    31           gpo   0    0    0;   % State 37 Reward poke out "Grace period"
        31   31  27   38  28   38   38    31           gpo   0    0    0;   % State 38 Reward poke out "Grace period" after left reward delay
        39   39  36   37  39   40   28    28           rdd   0    0    0;   % State 39 " Reward Delay time ==> Wait for water!!! :)"
        31   31  36   37  39   40   41    31           gpo   0    0    0;   % State 40 Reward poke out "Grace period"
        31   31  27   41  28   41   41    31           gpo   0    0    0;   % State 41 Reward poke out "Grace period" after right reward delay
        42   42  42   42  42   42   42     0         0.001   0    0    0;]; % State 42 poke-in in ITI state, reset ITI timer
    
elseif pts+dd==4
    state_transition_matrix=[ ...                               % Right Side Water Port direct delivery
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0    0   0    0    0   0     0    1           iti   0    0    0;   % State 0 "ITI-State"
        2    1   1    1    1   1     1    1           180   0    0    0;   % State 1 "Pre-State"
        2    7   2    2    2   2     2    3           dly   dlo dlt   0;   % State 2 "Center Poke in, before tone on"
        3    7   3    3    3   3     3    4+(ltd==0)  vpd   odr  1    0;   % State 3 "tone on"
        4    5   8    0    5   0     4    5           ltd   odr  0    0;   % State 4 "pre- Center Poke out"
        5    5   5    5    5   5     5    6           rdd   0    0    0;   % State 5 "Reward Delay period"
        6    6   6    6    6   6     6    7           rvd   r1w  0    0;   % State 6 "Valid Poke ==> Water!!! :)"
        7    7   7    7  512 512     7   10           wad   0   vpt   0;   % State 7 "rat finds Water!!! :)"
        8    8   8    8    8   8     8    0          .001   0    0    0;   % State 8 "ShortPoke => Abort"
        9    9   9    9    9   9     9    0          .001   0    0    0;   % State 9 "FalsePoke, wrong side "
       10   10  10   10   10  10    10    0          .001   0    0    0;   % State10 "ValidTonePoke but missed reward"
        zeros(24,12);                   
      512  512 512  512 512  512  512     0           999   0    0    0;]; % State 35 "End Of Trial"
elseif pts+dd==5
    state_transition_matrix=[ ...                                % Left Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0     0   0    0   0    0    0    11           iti   0    0    0;   % State 0 "ITI-State"
        zeros(10,12);
        12   11  11   11  11   11   11    11           180   0    0    0;   % State 11 "Pre-State"
        12   17  12   12  12   12   12    13           dly   dlo dlt   0;   % State 12 "Center Poke in, before tone on"
        13   17  13   13  13   13   13    14+(ltd==0)  vpd   odr  1    0;   % State 13 "tone on"
        14   15  15    0  18    0   14    15           ltd   odr  0    0;   % State 14 "pre- Center Poke out"
        15   15  15   15   15  15   15    16           rdd   0    0    0;   % State 15 "Reward Delay period"
        16   16  16   16   16  16   16    17           lvd   l1w  0    0;   % State 16 "Valid Poke ==> Water!!! :)"
        17   17 512  512   17  17   17    20           wad   0   vpt   0;   % State 17 "rat finds Water!!! :)"
        18   18  18   18   18  18   18     0          .001   0    0    0;   % State 18 "ShortPoke => Abort"
        19   19  19   19   19  19   19     0          .001   0    0    0;   % State 19 "FalsePoke, wrong side "
        10   10  10   10   10  10   10     0          .001   0    0    0;   % State 20 "ValidTonePoke but missed reward"
        zeros(14,12);                   
      512  512 512  512 512  512   512     0           999   0    0    0;]; % State 35 "End Of Trial"
elseif pts+dd==6
    state_transition_matrix=[ ...                                % Both Side Water Port
    %  Cin Cout Lin Lout Rin Rout SchWv TimeUp        Timer DIO  AO
        0    0   0    0   0    0    0     21          iti    0    0    0;   % State 0 "ITI-State"
        zeros(20,12);                 
        22   21  21   21  21   21   21    21          180    0    0    0;   % State 21 "Pre-State"
        22   27  22   22  22   22   22    23          dly   dlo dlt    0;   % State 22 "Center Poke in, before tone on"
        23   27  23   23  23   23   23    24+(ltd==0) vpd   odr   1    0;   % State 23 "tone on"
        24   25  25    0  25    0   24    25          ltd   odr  0     0;   % State 24 "pre- Center Poke out"
        25   25  25   25  25   25   25    26          rdd   0    0     0;   % State 25 "Reward Delay period"
        26   26  26   26  26   26   26    27   (rvd+lvd)/2 l1w+r1w 0   0;   % State 26 "Valid Poke ==> Water!!! :)"
        27   27 512  512 512  512   27    30          wad   0   vpt    0;   % State 27 "rat finds Water!!! :)"
        28   28  28   28  28   28   28     0         .001   0    0     0;   % State 28 "ShortPoke => Abort => House Light "
        29   29  29   29  29   29   29     0         .001   0    0     0;   % State 29 "FalsePoke, wrong side => House Light "
        30   30  30   30  30   30   30     0         .001   0    0     0;   % State 30 "ValidTonePoke but missed reward => House Light "
        zeros(4,12);                   
      512  512 512  512 512  512   512     0           999   0    0    0;]; % State 35 "End Of Trial"
end
state_matrix=state_transition_matrix;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function clear_score
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SetParam(me,'CountedTrial',0);
SetParam(me,'LastTonePokeDur',0);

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
dd=(GetParam(me,'DirectDelivery')>CountedTrial);
Trial_Events    =GetParam(me,'Trial_Events','value');
Result          =GetParam(me,'Result');
TonePokeDur     =GetParam(me,'TonePokeDur');
nTonePoke       =GetParam(me,'nTonePoke');
Port_Side       =GetParam(me,'Port_Side');
WPort_in2LastOut    =GetParam(me,'WPort_in2LastOut');
WPort_in2_2ndLastOut=GetParam(me,'WPort_in2_2ndLastOut');
pts             =Port_Side(CountedTrial);         % water port_side 1:Right, 2:Left, 3:Both
if dd
    rHit =[6 5;6 6;26 5;26 6];
    lHit =[16 3;16 4;26 3;26 4];
    rAbort =[0 0];
    lAbort =[0 0];
    bAbort =[0 0];
    lFalse =[0 0];
    rFalse =[0 0];
    rMiss =[0 0];
    lMiss =[0 0];
    bMiss =[0 0];
else
    rHit =[7 8];
    lHit =[17 8];
    rAbort =[3 2];
    lAbort =[13 2];
    bAbort =[23 2];
    lFalse =[4 3;5 3;6 3];
    rFalse =[14 5;15 5;16 5];
    rMiss =[5 8;  6 8];
    lMiss =[15 8;16 8];
    bMiss =[25 8;26 8 ];
    rEW =[40 8;41 8];
    lEW =[37 8;38 8];
end

Event=Getparam('rpbox','event','user'); % [state,chan,event time]
for i=1:size(Event,1)
    if Event(i,2)==1        %tone poke in
        if (Event(i,1:2)==[1 1] |Event(i,1:2)==[11 1] |Event(i,1:2)==[21 1] )& (CountedTrial-1)
            nTonePoke(CountedTrial-1)=nTonePoke(CountedTrial-1)+nTonePoke(CountedTrial);
            nTonePoke(CountedTrial)=1;
        else
            nTonePoke(CountedTrial)=nTonePoke(CountedTrial)+1;
        end
        SetParam(me,'LastTonePokeDur','user1',Event(i,3));

    elseif Event(i,2)==2    %tone poke out
        lastpkdur=(Event(i,3)-GetParam(me,'LastTonePokeDur','user1'))*1000;
        SetParam(me,'LastTonePokeDur','user2',Event(i,3));
        SetParam(me,'LastTonePokeDur',lastpkdur);
        if nTonePoke(CountedTrial)==1
            SetParam(me,'FirstTonePokeDur',lastpkdur);
            TonePokeDur(CountedTrial)=lastpkdur;
            SetParam(me,'TonePokeDur',TonePokeDur);
        end
        if sum(prod(double(repmat(Event(i,1:2),size(rAbort,1),1)==rAbort),2))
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
    elseif Event(i,2)==3    %Left poke in
        if sum(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2))
            Result(CountedTrial) =2;  % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'LeftFalse')+1)],'red');
            SetParam(me,'LeftFalse',GetParam(me,'LeftFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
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
            Result(CountedTrial) =1;  % Hit
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1;  % Hit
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
        elseif sum(prod(double(repmat(Event(i,1:2),size(bAbort,1),1)==bAbort),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+.5);
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(rEW,1),1)==rEW),2))
            Result(CountedTrial) =1.1;  % Valid response but withdraw before reward
            message(me,'withdraw before reward');
            SetParam(me,'RightEarlyWithdraw',GetParam(me,'RightEarlyWithdraw')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lEW,1),1)==lEW),2))
            Result(CountedTrial) =1.1;  % Valid response but withdraw before reward
            message(me,'withdraw before reward');
            SetParam(me,'LeftEarlyWithdraw',GetParam(me,'LeftEarlyWithdraw')+1);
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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_plot
global exper

fig = findobj('tag',me,'type','figure');
figure(fig);
h = findobj(fig,'tag','plot_schedule');
if ~isempty(h)
    if length(h)==1
        axes(h);
        set(h,'pos',[0.1 0.34 0.85 0.26]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));
        set(h(1),'pos',[0.1 0.34 0.85 0.26]);
    end
else
    h = axes('tag','plot_schedule','pos',[0.1 0.34 0.85 0.26]);
end
ToneSchedule=GetParam(me,'ToneSchedule');
Schedule=GetParam(me,'Schedule');
Port_Side=GetParam(me,'Port_Side');
Result=GetParam(me,'Result');
CountedTrial = GetParam(me,'CountedTrial');
MaxTrial = GetParam(me,'MaxTrial');
WPort_in2LastOut    =GetParam(me,'WPort_in2LastOut');
WPort_in2_2ndLastOut=GetParam(me,'WPort_in2_2ndLastOut');

future_trial_idx=[CountedTrial+1:MaxTrial];
right_future_trial_idx=future_trial_idx(Port_Side(future_trial_idx)==1);
left_future_trial_idx =future_trial_idx(Port_Side(future_trial_idx)==2);
null_future_trial_idx =future_trial_idx(Port_Side(future_trial_idx)==0);
marker_h=plot(right_future_trial_idx,Schedule(right_future_trial_idx),'c>'); hold on
set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 .7 1],'Color',[0 .7 1]);
marker_h=plot(left_future_trial_idx,Schedule(left_future_trial_idx),'c<');
set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 1 1]);
marker_h=plot(null_future_trial_idx,Schedule(null_future_trial_idx),'ks');
set(marker_h,'MarkerSize',3,'MarkerFaceColor',[0 0 0]);
Hit=find(floor(Result)==1);
if Hit
    plot(Hit,Schedule(Hit),'b.');
end
EW=find(Result==1.1);
if EW
    plot(EW,Schedule(EW),'bh');
end
false=find(Result==2);
if false
    plot(false,Schedule(false),'r.');
end
miss=find(Result==3);
if miss
    plot(miss,Schedule(miss),'bo');
end
abort=find(Result==4);
if abort
    plot(abort,Schedule(abort),'g.');
end

plot(CountedTrial+1,Schedule(CountedTrial+1),'or');
Str=GetParam(me,'Stim_Disp','user');
SetParam(me,'Stim_Disp',Str{ToneSchedule(CountedTrial+1)});
ax = axis;

hold off;
PlotAxes_Back   =GetParam(me,'PlotAxes_Back');
PlotAxes_Forward=GetParam(me,'PlotAxes_Forward');
axis([min(max(ceil((CountedTrial-90-PlotAxes_Back)/50)*50,0),max((MaxTrial-100-PlotAxes_Back),0)) ...
    min(max(ceil((CountedTrial+10+PlotAxes_Forward)/50)*50,100),MaxTrial) ax(3)-.3 ax(4)+.8]);
xlabel('Counted Trial');
ylabel('Stim. #');

StimParam=GetParam(me,'StimParam');
Ratio_cell = StimParam(:,8);
Ratio=[];
for i=1:length(Ratio_cell)
    Ratio(i)=str2num(Ratio_cell{i});
end
Ratio=Ratio/sum(Ratio);

YTickLabel=[];
for i=1:length(Ratio)
    YTickLabel{i}=sprintf('%d(%2.0f%%)',i,Ratio(i)*100 );
end
set(h,'YTick', [1:i],'YTickLabel',YTickLabel);
set(h,'tag','plot_schedule');

%%%%%%%%%%%%%%%%% plot performance %%%%%%%%%%%%%%%%
h = findobj(fig,'tag','plot_performance');
if ~isempty(h)
    if length(h)==1
        axes(h);
        set(h,'pos',[0.10 0.7 0.4 0.25]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));
        set(h(1),'pos',[0.10 0.7 0.4 0.25]);
    end
else
    h = axes('tag','plot_performance','pos',[0.10 0.7 0.4 0.25]);
end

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
        n_EW(i) =size(find(Result(trial_idx)==1.1),2);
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
            Valid_Performance(i)=n_Hit(i)/ (n_Hit(i)+n_Fls(i));
        end
    end
    x=1:length(Ratio);
    plot(x,Performance,'b*',x,EarlyWithdraw,'bh',x,Valid_Performance,'c-',x,Miss_Performance,'bo',x,Abort_Performance,'g.',x,False_Performance,'r.');
end

axis([0.5 length(Ratio)+.5 0 1]);
set(h,'XTick',[1:1:length(Ratio)],'XTickLabel',[1:1:length(Ratio)]);
xlabel([ sprintf('%6.2g',Valid_Performance)  sprintf('\n') 'Stim #']);
ylabel(['Performance' sprintf('\n') 'Fraction correct']);
set(h,'tag','plot_performance');

% %%%%%%%%%%%%%%%%% plot joint performance %%%%%%%%%%%%%%%%
h = findobj(fig,'tag','plot_jnt_performance');
if ~isempty(h)
    if length(h)==1
        axes(h);
        set(h,'pos',[0.6 0.7 0.35 0.25]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));
        set(h(1),'pos',[0.6 0.7 0.35 0.25]);
    end
else
    h = axes('tag','plot_jnt_performance','pos',[0.6 0.7 0.35 0.25]);
end

if CountedTrial
    Waiting_Time=zeros(size(Ratio));
    correct_trial_Waiting_Time=Waiting_Time;
    error_trial_Waiting_Time=Waiting_Time;
    for i=1:length(Ratio)
        correct_trial_idx=(Schedule(1:CountedTrial)==i & Result(1:CountedTrial)==1.1);
        if sum(correct_trial_idx)==0
            correct_trial_Waiting_Time(i)=NaN;
        else
            correct_trial_Waiting_Time(i)=mean(WPort_in2LastOut(correct_trial_idx));
        end
        error_trial_idx=(Schedule(1:CountedTrial)==i & Result(1:CountedTrial)==2);
        if sum(error_trial_idx)==0
            error_trial_Waiting_Time(i)=NaN;
        else
            error_trial_Waiting_Time(i)=mean(WPort_in2LastOut(error_trial_idx));
        end
    end
    x=1:length(Ratio);
    plot(x,error_trial_Waiting_Time,'r.',x,correct_trial_Waiting_Time,'b*');
end
ax=axis;
axis([0.5 length(Ratio)+.5 0 max(ax(4),0.1)]);
set(h,'XTick',[1:1:length(Ratio)],'XTickLabel',[1:1:length(Ratio)]);
% xlabel([ sprintf('%6.2g',Valid_Performance)  sprintf('\n') 'Stim #']);
ylabel(['reward waiting time' sprintf('\n') '(sec)']);


set(h,'tag','plot_jnt_performance');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function change_schedule(varargin)
a=clock;
rand('state', ceil(a(end)));

CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run');
Schedule    = GetParam(me,'Schedule');
ToneSchedule= GetParam(me,'ToneSchedule');
Port_Side   = GetParam(me,'Port_Side');
ToneFreq    = GetParam(me,'ToneFreq');
ToneDur     = GetParam(me,'ToneDur');
ToneSPL     = GetParam(me,'ToneSPL');

StimParam   = GetParam(me,'StimParam','value');
Freq_List=str2double(StimParam(:,1));
SPL_List=str2double(StimParam(:,2));
Dur_List=str2double(StimParam(:,3));  %ms

Ratio_cell = StimParam(:,8);
Ratio=[];
for i=1:length(Ratio_cell)
    Ratio(i)=str2num(Ratio_cell{i});
end
Ratio=Ratio/sum(Ratio);

MaxTrial = GetParam(me,'MaxTrial');

Cum_Ratio   =[0 cumsum(Ratio)/sum(Ratio)];

last_port_side=0;
same_side_cont=0;
same_side_limit=GetParam(me,'SameSideLimit');
for i = CountedTrial+1 : MaxTrial
    random_num = rand;
    for j = 1:length(Ratio)
        if Cum_Ratio(j) <= random_num && random_num < Cum_Ratio(j+1)
            chan=j;
        end
    end
    LeftRewardP  =str2double(StimParam(chan,6));
    RightRewardP =str2double(StimParam(chan,7));
    if sum([RightRewardP LeftRewardP])>1
        LeftRewardP  =LeftRewardP/sum([RightRewardP LeftRewardP]);
        RightRewardP =RightRewardP/sum([RightRewardP LeftRewardP]);
    end
    Cum_RewardP  =[0 cumsum([RightRewardP LeftRewardP])];
    random_num = rand;
    Port_Side(i)=0;
    for j = 1:2
        if Cum_RewardP(j) <= random_num && random_num < Cum_RewardP(j+1)
            Port_Side(i)=j;
        end
    end

    if last_port_side==Port_Side(i)
        same_side_cont=same_side_cont+1;
    else
        same_side_cont=0;
    end
    while (same_side_cont > same_side_limit)&& (2^(-same_side_limit))<min([RightRewardP LeftRewardP])
        random_num = rand;
        for j = 1:length(Ratio)
            if Cum_Ratio(j) <= random_num && random_num < Cum_Ratio(j+1)
                chan=j;
            end
        end
        random_num = rand;
        for j = 1:2
            if Cum_RewardP(j) <= random_num && random_num < Cum_RewardP(j+1)
                Port_Side(i)=j;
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
    ToneSchedule(i)=chan;
    ToneFreq(i)=Freq_List(chan);
    ToneDur(i) =Dur_List(chan);
    ToneSPL(i) =SPL_List(chan);

    last_port_side=Port_Side(i);
end

SetParam(me,'Schedule','value',Schedule);
SetParam(me,'Port_Side','value',Port_Side);
SetParam(me,'ToneFreq','value',ToneFreq);
SetParam(me,'ToneDur','value',ToneDur);
SetParam(me,'ToneSPL','value',ToneSPL);
SetParam(me,'ToneSchedule','value',ToneSchedule);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=InitVP_Sound
RPFs = get_generic('sampling_rate');

left_FilterPath=[GetParam('rpbox','protocol_path') '\PPfilter_left.mat'];
right_FilterPath=[GetParam('rpbox','protocol_path') '\PPfilter_right.mat'];
if ( size(dir(left_FilterPath),1) == 1 )
    PP_left=load(left_FilterPath);
    PP_left=PP_left.PP;
    message(me,'PPfilter found! Generating Calibrated Tones');
else
    PP_left=[];
    message(me,'Generating Non-calibrated Tones');
end
if ( size(dir(right_FilterPath),1) == 1 )
    PP_right=load(right_FilterPath);
    PP_right=PP_right.PP;
    message(me,'PPfilter found! Generating Calibrated Tones');
else
    PP_right=[];
    message(me,'Generating Non-calibrated Tones');
end
Freq=GetParam(me,'VPS_Freq');
Dur=GetParam(me,'VPS_Dur');
SPL=GetParam(me,'VPS_SPL');

n_tones=length(Freq);
ToneAttenuation = ones(1,n_tones)*70 -SPL;

for tn=1:n_tones
    if isempty(PP_left) | Freq(tn)== -1
        ToneAttenuation_adj_left = ToneAttenuation(tn);
    else
        if log10(Freq(tn))>PP_left.breaks(end) || log10(Freq(tn))<PP_left.breaks(1)
            error('Frequency out of calibration filter range');
        end
%         ToneAttenuation_adj_left= ToneAttenuation(tn) - ppval(PP_left, log10(Freq(tn)));
        ToneAttenuation_adj_left = ToneAttenuation(tn) - interp1(PP_left.breaks',ppval(PP_left,PP_left.breaks)',log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_left = ToneAttenuation_adj_left .* (ToneAttenuation_adj_left > 0);
    end
    if isempty(PP_right) | Freq(tn)== -1
        ToneAttenuation_adj_right = ToneAttenuation(tn);
    else
        ToneAttenuation_adj_right= ToneAttenuation(tn) - interp1(PP_right.breaks',ppval(PP_right,PP_right.breaks)',log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_right = ToneAttenuation_adj_right .* (ToneAttenuation_adj_right > 0);
    end
    vp_sound_left = 1 * makebeep(RPFs, ToneAttenuation_adj_left ,Freq(tn), Dur(tn),3);
    vp_sound_right= 1 * makebeep(RPFs, ToneAttenuation_adj_right,Freq(tn), Dur(tn),3);
    vp_sound{tn} = [vp_sound_left;vp_sound_right];
end
% RPFs=5e7/2^10;
[s, Fs]=wavread('XPding88200.wav');
%normalize s
s=(s-mean(s))/30; % this depends on the speaker you are using in your particular rig!!
% s=s/max(abs(s))/2;
[nrat,drat]=rat( RPFs / Fs );
sRPS=resample( s, nrat, drat );
vp_sound{tn+1}=[sRPS';sRPS'];

SetParam(me,'vp_sound',vp_sound);
out=vp_sound;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% StimEditGUI
%		Select characteristics of the filter to create.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function StimEditGUI

parentfig=gcbf;
ud=get(parentfig,'UserData');

toclose=findobj('Type','figure','Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);
close(toclose);
stimparamfig=figure('Name','Stimulus Parameters','NumberTitle','off','Menu','None','File',me);
thispos=get(stimparamfig,'Position');
set(stimparamfig,'Position',[thispos(1:3) thispos(4)*2/3]);
winstep=1/15;
winheight=1/16;

uicontrol('Style','text','Units','normal','FontWeight','bold','tag','stimulus param description','Position',[0 14*winstep 1 winstep], ...
    'String','Stimulus Parameters');

% Stimulus Number
uicontrol('Style','text','Units','normal','tag','stimulus number', ...
    'Position',[0 11*winstep+winheight .03 winheight],'String','#');
% Carrier freq
uicontrol('Style','text','Units','normal','tag','carrier frequency',...
    'Position',[.03 11*winstep+winheight .12 winheight*2], ...
    'String','Carrier Freq (Hz),wn=-1');
% Attenuation (dB)
uicontrol('Style','text','Units','normal','tag','attenuation',...
    'Position',[.155 11*winstep+winheight .06 winheight*2.5], ...
    'String','SPL max:70dB');
% Duration (ms)
uicontrol('Style','text','Units','normal','tag','duration',...
    'Position',[.22 11*winstep+winheight .075 winheight*2], ...
    'String','Duration (ms)');

% AM depth
uicontrol('Style','text','Units','normal','tag','am depth',...
    'Position',[.3 11*winstep+winheight .085 winheight*2], ...
    'String','AM depth (%)');
% AM freq
uicontrol('Style','text','Units','normal','tag','am freq',...
    'Position',[.395 11*winstep+winheight .09 winheight*2], ...
    'String','AM freq(Hz)');
% Reward ratio
uicontrol('Style','text','Units','normal','tag','reward ratio',...
    'Position',[.49 11*winstep+winheight .17 winheight], ...
    'String','L-reward ratio-R');
% Stimulus Probability
uicontrol('Style','text','Units','normal','tag','stimulus probability',...
    'Position',[.665 11*winstep+winheight .06 winheight], ...
    'String','Prob.');
% Stimulus Name
uicontrol('Style','text','Units','normal','tag','stimulus name',...
    'Position',[.73 11*winstep+winheight .26 winheight], ...
    'String','stimulus name');
StimParam=GetParam(me,'StimParam');
for i=1:7
    i_str=num2str(i);
    uicontrol('Style','text','Units','normal','tag',['stimulus number' i_str ' '], ...
        'Position',[0 (11-i)*winstep+winheight .03 winheight],'String',i_str);
    uicontrol('Style','edit','Units','normal','tag',['carrier frequency' i_str ' '], ...
        'Position',[.03 (11-i)*winstep+winheight .12 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,1},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['attenuation' i_str ' '],...
        'Position',[.155 (11-i)*winstep+winheight .06 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,2},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['duration' i_str ' '],...
        'Position',[.22 (11-i)*winstep+winheight .075 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,3},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['am depth' i_str ' '],...
        'Position',[.3 (11-i)*winstep+winheight .085 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,4},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['am freq' i_str ' '],...
        'Position',[.395 (11-i)*winstep+winheight .09 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,5},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['left reward ratio' i_str ' '],...
        'Position',[.49 (11-i)*winstep+winheight .08 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,6},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['right reward ratio' i_str ' '],...
        'Position',[.575 (11-i)*winstep+winheight .08 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,7},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['stimulus probability' i_str ' '],...
        'Position',[.665 (11-i)*winstep+winheight .06 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,8},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
    uicontrol('Style','edit','Units','normal','tag',['stimulus name' i_str ' '],...
        'Position',[.73 (11-i)*winstep+winheight .30 winheight],'BackgroundColor',[1 1 1],...
        'String',StimParam{i,9},'callback','set(gcbo,''BackgroundColor'',[1 0 0]);');
end

uicontrol('Style','push','Units','normal','tag','Apply_stimparam_change',...
    'Position',[.04 2.5*winstep+winheight .15 winheight], ...
    'String','Apply change','Callback',[me ' SetStimParams;']);


% Close button
uicontrol('Style','push','Units','normal','tag','close button', ...
    'Position',[.24 2.5*winstep+winheight .15 winheight], ...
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
param_string={'carrier frequency','attenuation','duration','am depth','am freq','left reward ratio','right reward ratio','stimulus probability','stimulus name'};
Ratio=[];
for i=1:7
    i_str=num2str(i);
    for j=1:9
        h=findobj(paramfig,'tag',[param_string{j} i_str ' ']);
        set(h,'BackgroundColor',[1 1 1]);
        StimParam{i,j}=get(h,'String');
        if strcmp(param_string{j},'stimulus probability')
            Ratio(i)=str2num(get(h,'String'));
        end
    end
end
Ratio=round(Ratio/sum(Ratio)*100)/100;
for i=1:7
    j=8;
    i_str=num2str(i);
    StimParam(i,8)={num2str(Ratio(i))};
    h=findobj(paramfig,'tag',[param_string{j} i_str ' ']);
    set(h,'string',num2str(Ratio(i)));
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

if (iscell(str) & ~isa(str{1},'char')) | (~isa(str,'char')& ~iscell(str))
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
        if i==1 & strs(i)==1
            starts(i)=1;
        elseif i>1 & strs(i-1)==0 & strs(i)==1
            starts(i)=1;
        end
	end
	
	%   find string end point 
	for i=str_sz:-1:1
        if i==str_sz & strs(i)==1
            ends(i)=1;
        elseif i<str_sz & strs(i+1)==0 & strs(i)==1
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