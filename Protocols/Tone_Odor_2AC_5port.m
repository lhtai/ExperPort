function out = Tone_Odor_2AC_5port(varargin)
global exper

if nargin > 0 
    action = lower(varargin{1});
else
    action = lower(get(gcbo,'tag'));
end

out=1;  
switch action
    case 'restore_event'
        restore_event(varargin{2});
        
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
        Ch_A= 2^6;
        Ch_B= 2^8;
        Ch_C= 2^10;
        Ch_D= 2^12;

        FC  =[4719 5297 5946 6300   6674 6870 7071 7278 7492 7712 7937 8170 8410 8655  8909  9170  9439  10000 10595 11892 13348 14983 16818 NaN NaN;
              4858 5452 6121 6485   6870 7071 7278 7492 7712 7937 8170 8410 8655 8909  9170  9439  9716  10293 10905 12240 13739 15422 17311 NaN NaN;
              5000 5612 6300 6674   7071 7278 7492 7712 7937 8170 8410 8655 8909 9170  9439  9716 10000  10595 11225 12599 14142 15874 17818 NaN NaN;
              5147 5776 6485 6870   7278 7492 7712 7937 8170 8410 8655 8909 9170 9439  9716 10000 10293  10905 11554 12968 14556 16339 18340 NaN NaN;
              5297 5946 6674 7071   7492 7712 7937 8170 8410 8655 8909 9170 9439 9716 10000 10293 10595  11225 11892 13348 14983 16818 18878 NaN NaN;];   % frequency of choice, Hz
        FL ={'5k','5.6k','6.3k','6.7k','7k','7.3k','7.5k','7.7k','7.9k','8.2k','8.4k','8.7k','8.9k','9.2k','9.4k','9.7k','10k','10.6k','11k','12.6k','14.1k','15.8k','17.8k','Wav file','Wav file'};  % list of frequency of choice
        rc=[3 4 5 6 7 8 9 10];
        lc=[19 18 17 16 15 14 13 12];
        rf=FC(3,rc);
        lf=FC(3,lc);
        rl=FL(rc);
        ll=FL(lc);
        Port = [  R     R     R     R      R    R     R     R     L     L     L    L     L     L    L     L    R   L  ];
        OdorCh=[Ch_A  Ch_C  Ch_B  Ch_D  Blnk  Blnk  Blnk Blnk   Blnk  Blnk  Blnk  Blnk Ch_C  Ch_A Ch_D  Ch_B Ch_A Ch_B];
        HLight=[  0     0     0     0      0    0     1     1     1     1     0     0    0     0     0     0   0   0  ];
        Ratio={[  0     0     0     0      0    0     0     0     0     0     0     0    0     0     0   100   0   0  ];
               [100     0     0     0      0    0     0     0     0     0     0     0    0     0     0     0   0   0  ];
               [ 50     0     0     0      0    0     0     0     0     0     0     0    0     0     0    50   0   0  ];
               [  0     0     6     7      8    9    10    10    10    10     9     8    7     6     0     0   0   0  ];
               [  0     0     0     0     10   10    16    14    14    16    10    10    0     0     0     0   0   0  ];
               [ 25    25     0     0      0    0     0     0     0     0     0     0    0     0    25    25   0   0  ];
               [  0     0    25    25      0    0     0     0     0     0     0     0   25    25     0     0   0   0  ];
               [  0    25    25     0      0    0     0     0     0     0     0     0    0    25    25     0   0   0  ];
               [ 25     0     0    25      0    0     0     0     0     0     0     0   25     0     0    25   0   0  ];
               [ 13     0    13    12      0   12     0     0     0     0    12     0   12    13     0    13   0   0  ];
               [  0    13     0    13      0   12    12     0     0    12    12     0   13     0    13     0   0   0  ];
               [  0    13     0    13      0   12     0    12    12     0    12     0   13     0    13     0   0   0  ];
               [  0     0     0     0      0    0     0     0     0     0     0     0    0     0     0     0  50  50  ];
               [ 20    15     0     0      0    0     0     0     0     0     0     0    0     0    15    20  15  15  ];};
%       Freq  =[rf(1) rf(2) rf(3) rf(4) rf(5) rf(6) rf(7) rf(8) lf(8) lf(7) lf(6) lf(5) lf(4) lf(3) lf(2) lf(1) 2345 2345];  %Hz
        Freq  =[2345  2345  2345  2345  rf(5) rf(6) rf(7) rf(8) lf(8) lf(7) lf(6) lf(5) 2345  2345  2345  2345  2345 2345];  %Hz
        Dur   =[ 300   300   300   300   300   300   300   300   300   300   300   300   300   300   300   300  300  300 ];  %msec
%       SPL   =[  70    70    70    70    70    70    70    60    60    70    70    70    70    70    70    70 -100 -100 ];  %Max=PPdB SPL
        SPL   =[-100  -100  -100   -100   70    70    70    60    60    70    70    70  -100  -100  -100  -100 -100 -100 ];  %Max=PPdB SPL
%         Str   ={[rl{1} ' 70dB 300ms'],[rl{2} ' 70dB 300ms'],[rl{3} ' 70dB 300ms'],[rl{4} ' 70dB 300ms'],...
%                 [rl{5} ' 70dB 300ms'],[rl{6} ' 70dB 300ms'],[rl{7} ' 70dB 300ms'],[rl{8} ' 70dB 300ms'],...
%                 [ll{8} ' 70dB 300ms'],[ll{7} ' 70dB 300ms'],[ll{6} ' 70dB 300ms'],[ll{5} ' 70dB 300ms'],...
%                 [ll{4} ' 70dB 300ms'],[ll{3} ' 70dB 300ms'],[ll{2} ' 70dB 300ms'],[ll{1} ' 70dB 300ms'],...
%                 'odor A 300ms','odor B 300ms'};
        Str   ={'odor A 300ms','odor C 300ms','odor B 300ms','odor D 300ms',...
                [rl{5} ' 70dB 300ms'],[rl{6} ' 70dB 300ms'],[rl{7} ' 70dB 300ms'],[rl{8} ' 70dB 300ms'],...
                [ll{8} ' 70dB 300ms'],[ll{7} ' 70dB 300ms'],[ll{6} ' 70dB 300ms'],[ll{5} ' 70dB 300ms'],...
                'odor C 300ms','odor A 300ms','odor D 300ms','odor B 300ms',...
                'odor A 300ms','odor B 300ms'};
        Toneset_Str ={[ll{1} 'Hz tone'],[rl{1} 'Hz tone'],'Auditory 70dB','6/12 Octave','4/12 Octave','IDS_4_Odors','IDR_4_Odors','IDR_EF_only',...
            'IDR_GH_only','4 freq pair-2','4 freq pair-3','4 freq pair-4','olfactory','Aud&Olf'};

%         Freq=fliplr(Freq);
%         Str=fliplr(Str);
%         TmOut=fliplr(TmOut);

        JntGrp={[ 1  2  3  4  5  6 7  8;   % For ploting joint performance in the same column, ie, mean of tone 1 and 16 is ploted in a group. 
                 16 15 14 13 12 11 10 9],...
                [ 1 2 3 4 ;16 15 14 13   ]',[17 18]' };   % Additional group lists can be added in the cell array.
        JntGrpXTitle={'10/12' '8/12' '6/12' '5/12' '4/12' '3/12' '2/12' 'Octv/12' 'hi' 'lo' 'Olf'};
        ScriptList={'none','in<-->out','adaptive-75%','Aud70<-->ledder','switch2left@101','switch2Rt@101'};
         
        VPS_Freq=[  -1    -1    -1     -1     -1];  %Hz
        VPS_Dur =[  10    10    10     25     25];  %msec
        VPS_SPL =[-100    65    55     65     55];  %Max=PPdB SPL
        VPS_Str ={'silence' '10ms-65dBwn' '10ms-55dBwn' '25ms-65dBwn' '25ms-55dBwn','XPDing','Wav file'}; 
        InitParam(me,'VPS_Freq','value',VPS_Freq);
        InitParam(me,'VPS_Dur','value',VPS_Dur);
        InitParam(me,'VPS_SPL','value',VPS_SPL);
        
        WN_SPL =[ 50     40     30    -100 ];  %Max=PPdB SPL
        WN_Str ={'20dB atten' '30dB atten' '40dB atten' 'silence'}; 
        InitParam(me,'WN_SPL','value',WN_SPL);
        
        InitParam(me,'MaxTrial','value',2000); 
        
        n=n+.2;
        InitParam(me,'LastTonePokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'LastTonePokeDur','label','Last TnPokeDur');
        InitParam(me,'LeftAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'LeftAbort','label','Left Abort');
        InitParam(me,'RightAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'RightAbort','label','Right Abort');
        InitParam(me,'manualSPL','ui','edit','value',0,'pref',1,'pos',[h+hs*4.4 n*vs hs*.3 vs]); 
        SetParamUI(me,'manualSPL','label','add. SPL adjust (-dB)');
        set(findobj('user',GetParamUI(me,'manualSPL'),'style','text'),'pos',[h+hs*4.7+10 n*vs hs*1.2 vs])
        InitParam(me,'r1WaterValveDur','ui','edit','value',.12,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'r1WaterValveDur','label','R1_wVDur');
        InitParam(me,'r2WaterValveDur','ui','edit','value',.12,'pos',[h+hs*7.17 n*vs hs*.55 vs]);
        SetParamUI(me,'r2WaterValveDur','label','R2_wVDur');
        InitParam(me,'WN_for_Odor','ui','checkbox','value',0,'pref',0,'pos',[h+hs*8.39 n*vs hs*1.1 vs]);
        SetParamUI(me,'WN_for_Odor','label','','string','play wn for Odor'); 
        InitParam(me,'AbortWN_for_FP','ui','checkbox','value',1,'pref',0,'pos',[h+hs*9.43 n*vs hs*1.1 vs]);
        SetParamUI(me,'AbortWN_for_FP','label','','string','abrtWN for error');
        InitParam(me,'Tn_for_VP','ui','checkbox','value',0,'pref',0,'pos',[h+hs*10.43 n*vs hs*1.1 vs]);
        SetParamUI(me,'Tn_for_VP','label','','string','play tone for VP');

        n=n+1;
        InitParam(me,'FirstTonePokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'FirstTonePokeDur','label','TnPokeDur (ms)');
        InitParam(me,'LeftFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'LeftFalse','label','Left False');
        InitParam(me,'RightFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'RightFalse','label','Right False');
        InitParam(me,'FuzzySPL','ui','popupmenu','list',[0 3 5 7],'value',4,'user',4,'pref',0,'pos',[h+hs*4.4 n*vs hs*.35 vs]);
        SetParamUI(me,'FuzzySPL','label','FuzzySPL (+ - dB)','enable','on');
        set(findobj('user',GetParamUI(me,'FuzzySPL'),'style','text'),'pos',[h+hs*4.75+10 n*vs hs*.9 vs])
        InitParam(me,'l1WaterValveDur','ui','edit','value',.12,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'l1WaterValveDur','label','L1_wVDur');
        InitParam(me,'l2WaterValveDur','ui','edit','value',.12,'pos',[h+hs*7.17 n*vs hs*.55 vs]);
        SetParamUI(me,'l2WaterValveDur','label','L2_wVDur');
        InitParam(me,'WN_Level','ui','popupmenu','list',WN_Str,'value',4,'user',4,'pos',[h+hs*8.39 n*vs hs*.75 vs]);
        SetParamUI(me,'WN_Level','label','WhiteNoise_L');
        InitParam(me,'VP_Signal','ui','popupmenu','list',VPS_Str,'value',1,'user',1,'pos',[h+hs*10.03 n*vs hs*.8 vs]);
        SetParamUI(me,'VP_Signal','label','VP_Signal');
        
        n=n+1;
        InitParam(me,'CountedTrial','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'CountedTrial','label','Counted Trial');
        InitParam(me,'LeftMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'LeftMiss','label','Left Miss');
        InitParam(me,'RightMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'RightMiss','label','Right Miss');
        InitParam(me,'RewardStepTime','ui','edit','value',.2,'range',[0.001 10],'pos',[h+hs*4.4 n*vs hs*.7 vs]);
        SetParamUI(me,'RewardStepTime','label','tm4_2xH20');
        InitParam(me,'R1_2xH2O','ui','checkbox','value',1,'pref',0,'pos',[h+hs*5.95 n*vs hs*1.2 vs]);
        SetParamUI(me,'R1_2xH2O','label','','string','enable R1_2xH2O'); 
        InitParam(me,'R2_2xH2O','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.17 n*vs hs*1.2 vs]);
        SetParamUI(me,'R2_2xH2O','label','','string','enable R2_2xH2O'); 
        InitParam(me,'Abort_Signal','ui','popupmenu','list',{'silence' '200ms -30dB' '200ms -40dB' },'value',2,'user',[0 200,200 30,200 40;],'pos',[h+hs*8.39 n*vs hs*.75 vs]);
        SetParamUI(me,'Abort_Signal','label','Abort_signl(wn)');
        InitParam(me,'VP_Odor','ui','popupmenu','list',{'no odor' 'odor A' 'odor B'},'value',1,'user',[0 2^2+2^3 2^2+2^4],'pos',[h+hs*10.03 n*vs hs*.8 vs]);
        SetParamUI(me,'VP_Odor','label','VP_Odor');
        
        n=n+1; 
        InitParam(me,'TotalScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'TotalScore','label','Total Score');
        InitParam(me,'LeftHit','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'LeftHit','label','Left Hit');
        InitParam(me,'RightHit','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'RightHit','label','Right Hit');
        InitParam(me,'leftH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*4.4 n*vs hs*.3 vs]); 
        SetParamUI(me,'leftH2OReward','label','l_H2O','background',[0 1 1]); 
        InitParam(me,'L1_2xH2O','ui','checkbox','value',1,'pref',0,'pos',[h+hs*5.95 n*vs hs*1.2 vs]);
        SetParamUI(me,'L1_2xH2O','label','','string','enable L1_2xH2O'); 
        InitParam(me,'L2_2xH2O','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.17 n*vs hs*1.2 vs]);
        SetParamUI(me,'L2_2xH2O','label','','string','enable L2_2xH2O'); 
        InitParam(me,'rightH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*5.15 n*vs hs*.31 vs]); 
        SetParamUI(me,'rightH2OReward','label','r_H2O','background',[0 1 1]); 
        InitParam(me,'DelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*8.39 n*vs hs*.75 vs]); 
        SetParamUI(me,'DelaySchedule','label','Delay (ms)');
        InitParam(me,'VPDSchedule','ui','disp','value',100,'pref',0,'user',[],'pos',[h+hs*10.03 n*vs hs*.8 vs]);
        SetParamUI(me,'VPDSchedule','label','VPDur (ms)');

        n=n+1;
        InitParam(me,'ValidScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'ValidScore','label','Valid Score');
        InitParam(me,'LeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'LeftScore','label','Left Score');
        InitParam(me,'RightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'RightScore','label','Right Score');
        InitParam(me,'RecentHistory','ui','edit','value',20,'pos',[h+hs*4.4 n*vs hs*.7 vs]); 
        SetParamUI(me,'RecentHistory','label','Recent History'); 
        InitParam(me,'L1R1TimeOut','ui','edit','value',9,'range',[.5 inf],'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'L1R1TimeOut','label','L1R1TmOut');
        InitParam(me,'L2R2TimeOut','ui','edit','value',2,'range',[.5 inf],'pos',[h+hs*7.17 n*vs hs*.55 vs]);
        SetParamUI(me,'L2R2TimeOut','label','L2R2TmOut');
        InitParam(me,'maxRndDelay','ui','edit','value',150,'pos',[h+hs*8.39 n*vs hs*.75 vs]); 
        SetParamUI(me,'maxRndDelay','label','maxRndDelay','enable','on');
        InitParam(me,'maxValidPokeDur','ui','edit','value',300,'pos',[h+hs*10.03 n*vs hs*.8 vs]);
        SetParamUI(me,'maxValidPokeDur','label','maxVPDur');
        
        n=n+1;
        InitParam(me,'RecentScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'RecentScore','label','Recent Score =>');
        InitParam(me,'rLeftScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'rLeftScore','label','rLeftScore');
        InitParam(me,'rRightScore','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'rRightScore','label','rRightScore');
        InitParam(me,'DirectDelivery','ui','edit','value',0,'pos',[h+hs*4.4 n*vs hs*.7 vs]); 
        SetParamUI(me,'DirectDelivery','label','Direct Delivery');
        InitParam(me,'ITI','ui','edit','value',1,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'ITI','label','ITI (sec)');        
        InitParam(me,'minRndDelay','ui','edit','value',50,'pos',[h+hs*8.39 n*vs hs*.75 vs]); 
        SetParamUI(me,'minRndDelay','label','minRndDelay','enable','on');
        InitParam(me,'minValidPokeDur','ui','edit','value',100,'pos',[h+hs*10.03 n*vs hs*.8 vs]);
        SetParamUI(me,'minValidPokeDur','label','minVPDur');
        
        n=n+1;
        InitParam(me,'Script','ui','popupmenu','list',ScriptList,'value',1,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'Script','label','add. Script');
        InitParam(me,'LeftGoSigSource','ui','popupmenu','list',{'left','both'},'value',2,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'LeftGoSigSource','label','VP_go cue');
        InitParam(me,'RightGoSigSource','ui','popupmenu','list',{'right','both'},'value',2,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]);
        SetParamUI(me,'RightGoSigSource','label','VP_go cue');
        InitParam(me,'SameSideLimit','ui','edit','value',Inf,'pos',[h+hs*4.4 n*vs hs*.7 vs]); 
        SetParamUI(me,'SameSideLimit','label','SameSideLimit');
        InitParam(me,'BlockLength','ui','edit','value',50,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'BlockLength','label','Block Lgth');
        InitParam(me,'Trial_limit','ui','edit','value',1000,'range',[.5 inf],'pos',[h+hs*7.17 n*vs hs*.545 vs]);
        SetParamUI(me,'Trial_limit','label','stop@trial#','background',[1 .4 .4]); 
        InitParam(me,'ToneDelay','ui','edit','value',50,'pos',[h+hs*8.39 n*vs hs*.75 vs]); 
        SetParamUI(me,'ToneDelay','label','ToneDelay','enable','off'); 
        InitParam(me,'UseMinVPD','ui','checkbox','value',1,'pref',0,'pos',[h+hs*10.02 n*vs hs*.8 vs]);
        SetParamUI(me,'UseMinVPD','label','','string','Use minVPD'); 
        InitParam(me,'LED_for_H2O','ui','checkbox','value',0,'pref',0,'pos',[h+hs*10.8 n*vs hs*1 vs]);
        SetParamUI(me,'LED_for_H2O','label','','string','LED4H2O');
        
        n=n+1;
        InitParam(me,'ToneSet','ui','popupmenu','list',Toneset_Str,'value',4,'user',4,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'ToneSet','label','Tn Ratio Setting');
        InitParam(me,'LeftToneFreq','ui','popupmenu','list',FL,'value',lc(1),'user',FC,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'LeftToneFreq','label','Left Freq');
        InitParam(me,'RightToneFreq','ui','popupmenu','list',FL,'value',rc(1),'user',FC,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]);
        SetParamUI(me,'RightToneFreq','label','Right Freq');
        InitParam(me,'ShiftToneFreq','ui','popupmenu','list',{'-1/12' '-0.5/12' '0' '0.5/12' '1/12' },'value',3,'user',3,'user_list',[-1 -.5 0 .5 1],'pref',1,'pos',[h+hs*4.4 n*vs hs*.7 vs]);
        SetParamUI(me,'ShiftToneFreq','label','Octv freq shift','enable','on');
        InitParam(me,'WaterAvailDur','ui','edit','value',3,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'WaterAvailDur','label','WtrAvailDur');
        InitParam(me,'H2O_limit','ui','edit','value',1400,'range',[.5 inf],'pos',[h+hs*7.17 n*vs hs*.545 vs]);
        SetParamUI(me,'H2O_limit','label','stop@H2O#','background',[1 .4 .4]); 
        InitParam(me,'Odor_Tone_SOA','ui','edit','value',50,'pos',[h+hs*8.39 n*vs hs*.75 vs]);
        SetParamUI(me,'Odor_Tone_SOA','label','Odor_Tn_SOA');
        InitParam(me,'DelayTone','ui','checkbox','value',1,'pref',1,'pos',[h+hs*10.02 n*vs hs*1 vs]);
        SetParamUI(me,'DelayTone','label','','string','Delay Tone'); 
        InitParam(me,'DelayOdor','ui','checkbox','value',1,'pref',0,'pos',[h+hs*10.72 n*vs hs*1 vs]);
        SetParamUI(me,'DelayOdor','label','','string','Delay Odor');
        
        n=n+1.6;
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h n*vs hs*2.3 vs]);
        InitParam(me,'Miss_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2.5 n*vs hs*.425 vs]);
        SetParamUI(me,'Miss_Correction','label','','string','miss'); 
        InitParam(me,'False_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2.925 n*vs hs*.45 vs]);
        SetParamUI(me,'False_Correction','label','','string','false'); 
        InitParam(me,'Abort_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*3.375 n*vs hs*1.4 vs]);
        SetParamUI(me,'Abort_Correction','label','','string','abort Correction in next'); 
        InitParam(me,'CorrectionTrial','ui','edit','value',3,'pref',0,'range',[1 10],'pos',[h+hs*4.7 n*vs hs*.25 vs]);
        SetParamUI(me,'CorrectionTrial','label','trials');
        InitParam(me,'ChangeSchedule','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5.4 n*vs hs*.75 vs]);
        SetParamUI(me,'ChangeSchedule','label','','string','New Schedule'); 
        InitParam(me,'AdaptiveTimeOut','ui','checkbox','value',1,'pref',0,'pos',[h+hs*6.6 n*vs hs*1.2 vs]);
        SetParamUI(me,'AdaptiveTimeOut','label','','string','Adaptive TimeOut'); 
        InitParam(me,'FixedDelay','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.7 n*vs hs*.8 vs]);
        SetParamUI(me,'FixedDelay','label','','string','FixedDelay','callback',['SetParam(''' mfilename ''',''RandomDelay'',GetParam(''' mfilename ''',''FixedDelay''));FigHandler']); 
        InitParam(me,'RandomDelay','ui','checkbox','value',1,'pref',0,'pos',[h+hs*8.45 n*vs hs*.8 vs]);
        SetParamUI(me,'RandomDelay','label','','string','Rnd Delay','callback',['SetParam(''' mfilename ''',''FixedDelay'',GetParam(''' mfilename ''',''RandomDelay''));FigHandler']); 
        InitParam(me,'ClearScore','ui','checkbox','value',1,'pref',0,'pos',[h+hs*9.23 n*vs hs*.8 vs]);
        SetParamUI(me,'ClearScore','label','','string','Clear Score'); 
        
        n=n+1.5;
        InitParam(me,'Stim_Disp','ui','disp','user',Str,'value',Str{1},'pref',0,'pos',[h n*vs hs*1.35 vs]); 
        SetParamUI(me,'Stim_Disp','label','','HorizontalAlignment','Left');        
        InitParam(me,'PlotAxes_Back','value',0,'user',0);
        InitParam(me,'PlotAxes_Forward','value',0,'user',0);
        InitParam(me,'SetPlotAxes_Back2Start','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.4 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back2Start','label','','string','|<<');
        InitParam(me,'SetPlotAxes_Back','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*1.9 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Back','label','','string','<');
        InitParam(me,'SetPlotAxes_Default','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5.5 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Default','label','','string','< reset >');
        InitParam(me,'SetPlotAxes_Forward','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*8.6 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward','label','','string','>');
        InitParam(me,'SetPlotAxes_Forward2End','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*9.1 n*vs hs*.5 vs]);
        SetParamUI(me,'SetPlotAxes_Forward2End','label','','string','>>|');
        
        n=n+1;
        InitParam(me,'Trial_Events','value',[],'trial',[]);
        InitParam(me,'WaterPort','value',Port);
        InitParam(me,'OdorChannel','value',OdorCh);
        InitParam(me,'HouseLight','value',0,'list',HLight);
        InitParam(me,'ToneRatio','ui','disp','pref',1,'pos',[h n*vs hs*.5 vs],'value',Ratio{GetParam(me,'ToneSet')}/sum(Ratio{GetParam(me,'ToneSet')}),'user',Ratio);
        tone_list=[];
        tone_list_n=[];
        for i=[1,3,2]   %Right Port==1, Left Port==2, Both ==3
            tone_list     =[tone_list find(Port==i)];
            tone_list_n   =[tone_list_n length(find(Port==i))];
        end
        InitParam(me,'Tone_list','value',tone_list,'user',tone_list_n);
        [Y,I]=sort(tone_list);
        nGrpLst=length(JntGrp);
        for i=1:nGrpLst
            JntGrp{i}=reshape(I(JntGrp{i}),size(JntGrp{i}));
        end
        
        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        InitParam(me,'ToneFreq','value',BlankSchedule,'user',Freq);
        InitParam(me,'ToneDur','value',BlankSchedule,'user',Dur,'default',Dur);
        InitParam(me,'ToneSPL','value',BlankSchedule,'user',SPL,'default',SPL);
        InitParam(me,'SPL_adjust','value',BlankSchedule);
        InitParam(me,'Schedule','value',BlankSchedule);        
        InitParam(me,'ToneSchedule','value',BlankSchedule);
        SetParam(me,'DelaySchedule','user',BlankSchedule);
        SetParam(me,'VPDSchedule','user',BlankSchedule);
        InitParam(me,'Port_Side','value',BlankSchedule);
        InitParam(me,'Result','value',BlankSchedule);
        InitParam(me,'TonePokeDur','value',BlankSchedule);
        InitParam(me,'nTonePoke','value',BlankSchedule);
        InitParam(me,'JntGroup','value',JntGrp);
        InitParam(me,'JntGrpXTitle','value',JntGrpXTitle);
        
        InitParam(me,'Beep','value',[]);
        Beep=UpdateTones(1:length(Freq));
        InitParam(me,'vp_sound','value',[]);
        vp_sound=InitVP_Sound;
        change_schedule;
        rpbox('InitRPSound');
%         if HLight(next_tone)
%             rpbox('houselighton');
%         else
%             rpbox('houselightoff');
%         end
        ToneSchedule=GetParam(me,'ToneSchedule');
        CountedTrial=GetParam(me,'CountedTrial')+1;
        next_tone=ToneSchedule(CountedTrial);
        FuzzySPL_list=GetParam(me,'FuzzySPL','list');
        FuzzySPL=FuzzySPL_list(GetParam(me,'FuzzySPL'))*(rand*2-1);
        manualSPL=GetParam(me,'manualSPL');
        
        SPL_adjust=FuzzySPL-manualSPL;
        SPL_adjust_schedule=GetParam(me,'SPL_adjust');
        SPL_adjust_schedule(CountedTrial)=SPL_adjust;
        SetParam(me,'SPL_adjust','value',SPL_adjust_schedule);
        
        Port_Side=GetParam(me,'Port_Side'); 
        pt_sd=Port_Side(CountedTrial);
        rpbox('LoadRPSound',{Beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),...
            [vp_sound{GetParam(me,'VP_Signal')}(1,:)*~(pt_sd==1&GetParam(me,'RightGoSigSource')==1);...
             vp_sound{GetParam(me,'VP_Signal')}(2,:)*~(pt_sd==2&GetParam(me,'LeftGoSigSource')==1)],abort_wn});
        rpbox('send_matrix', [0 0  0 0  0 0  0 0  0 0  0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix);
        
        set(fig,'pos',[140 100 hs*11.6 (n+27)*vs],'visible','on');
        update_plot;
        
    case 'trialend'

    case 'load'
        LoadParams(me);
        UpdateTones;
        InitVP_Sound;
        CallModule(me,'changeschedule');
        
    case 'reset'
        Message('control','wait for RP (RP2/RM1) reseting');
        if Getparam(me,'ClearScore')
            clear_score;
        end
        SetParam(me,'Trial_Events','value',[],'trial',[]);
        BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
        SetParam(me,'ToneFreq','value',BlankSchedule);
        SetParam(me,'ToneDur','value',BlankSchedule);
        SetParam(me,'ToneSPL','value',BlankSchedule);
        SetParam(me,'Port_Side','value',BlankSchedule);
%         SetParam(me,'Result','value',BlankSchedule);
%         SetParam(me,'Schedule','value',BlankSchedule);
        SetParam(me,'TonePokeDur','value',BlankSchedule);
        SetParam(me,'nTonePoke','value',BlankSchedule);
        SetParam(me,'DelaySchedule','user',BlankSchedule);
        SetParam(me,'VPDSchedule','user',BlankSchedule);
        change_schedule(GetParam(me,'MaxTrial'));
        SetParam(me,'BlockLength',50);
        update_plot;
        rpbox('InitRPSound');
        rpbox('houselightoff');
        rpbox('send_matrix',state_transition_matrix);
        Beep=GetParam(me,'Beep');
        vp_sound=GetParam(me,'vp_sound');
        eval([me '(''script'');']);
        ToneSchedule=GetParam(me,'ToneSchedule');
        CountedTrial=GetParam(me,'CountedTrial')+1;
        next_tone=ToneSchedule(CountedTrial);
        HLight=GetParam(me,'HouseLight','list');
        if HLight(next_tone)
            rpbox('houselighton');
        else
            rpbox('houselightoff');
        end
        FuzzySPL_list=GetParam(me,'FuzzySPL','list');
        FuzzySPL=FuzzySPL_list(GetParam(me,'FuzzySPL'))*(rand*2-1);
        manualSPL=GetParam(me,'manualSPL');

        SPL_adjust=FuzzySPL-manualSPL;
        SPL_adjust_schedule=GetParam(me,'SPL_adjust');
        SPL_adjust_schedule(CountedTrial)=SPL_adjust;
        SetParam(me,'SPL_adjust','value',SPL_adjust_schedule);

        Port_Side=GetParam(me,'Port_Side'); 
        pt_sd=Port_Side(CountedTrial);
        rpbox('LoadRPSound',{Beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),...
            [vp_sound{GetParam(me,'VP_Signal')}(1,:)*~(pt_sd==1&GetParam(me,'RightGoSigSource')==1);...
             vp_sound{GetParam(me,'VP_Signal')}(2,:)*~(pt_sd==2&GetParam(me,'LeftGoSigSource')==1)],abort_wn});
        Message('control','');

    case {'l1watervalvedur' 'r1watervalvedur' 'l2watervalvedur' 'r2watervalvedur'}
        rpbox('send_matrix',state_transition_matrix);
        
    case 'toneset'
        setting=GetParam(me,'ToneSet');
        Ratio=GetParam(me,'ToneRatio','user');
        SetParam(me,'ToneRatio','value',Ratio{setting}/sum(Ratio{setting}));
        if setting >3    % psychometric curve
%             SetParamUI(me,'LeftToneFreq','enable','off');
%             SetParamUI(me,'RightToneFreq','enable','off');
            SetParamUI(me,'ShiftToneFreq','enable','on');
            SetParam(me,'ShiftToneFreq','value',Getparam(me,'ShiftToneFreq','user'));
        else
            SetParamUI(me,'LeftToneFreq','enable','on');
            SetParamUI(me,'RightToneFreq','enable','on');
            SetParamUI(me,'ShiftToneFreq','enable','off');
            SetParam(me,'ShiftToneFreq','value',3);
        end            
        eval([me '(''changeschedule'');']);
        
    case {'shifttonefreq'}
        x=Getparam(me,'ShiftToneFreq');
        SetParam(me,'ShiftToneFreq','user',x);
        freqshift_list=Getparam(me,'ShiftToneFreq','user_list');
        freqshift=freqshift_list(Getparam(me,'ShiftToneFreq'));
        Str =GetParam(me,'Stim_Disp','user');
        Dur =GetParam(me,'ToneDur','user');
        SPL =GetParam(me,'ToneSPL','user');
        FC  =GetParam(me,'LeftToneFreq','user');
        FL  =GetParam(me,'LeftToneFreq','list');
        Freq  =GetParam(me,'ToneFreq','user');
        x_ind =[1:16];
        fl_ind=[ 3 4 5 6 7 8 9 10  12 13 14 15 16 17 18 19];
        x_odr_str={'','','','','','','','','','','','','','','',''};
        Freq(x_ind)=FC(x,fl_ind);  %Hz
        SetParam(me,'ToneFreq','user',Freq);
        for i=1:length(x_ind)
            Str{x_ind(i)} =[ x_odr_str{i} sprintf('%1.1f',round(Freq(x_ind(i))/100)/10) 'k ' num2str(SPL(x_ind(i))) 'dB ' num2str(Dur(x_ind(i))) 'ms'];
        end
        UpdateTones(x_ind);
        SetParam(me,'Stim_Disp','user',Str);
        
        eval([me '(''changeschedule'')']);
        
    case {'lefttonefreq' , 'righttonefreq'}
        RPFs = get_generic('sampling_rate');
        FC  =GetParam(me,'LeftToneFreq','user');
        FL  =GetParam(me,'LeftToneFreq','list');
        Dur        =GetParam(me,'ToneDur','user');
        Dur_default=GetParam(me,'ToneDur','default');
        SPL        =GetParam(me,'ToneSPL','user');
        SPL_default=GetParam(me,'ToneSPL','default');
        Str        =GetParam(me,'Stim_Disp','user');
        Toneset_Str  =GetParam(me,'ToneSet','list');
        Freq  =GetParam(me,'ToneFreq','user');
        rc=Getparam(me,'RightToneFreq');
        lc=Getparam(me,'leftToneFreq');
        rf=FC(3,rc);
        lf=FC(3,lc);
        switch action
            case 'righttonefreq'
                x=rc;
                x_ind=[1  ];
%                 x_odr_str={'','Odor B =','Odor A <','Odor B =','Odor A >'};
                x_odr_str={'' };
                x_ratio_ind=2; %Toneset_Str ={ [ll{1} 'Hz tone'],[rl{1} 'Hz tone'],'psychophysics'};
                Freq(x_ind)= rf;  %Hz
            case 'lefttonefreq'
                x=lc;
                x_ind=[16  ];
%                 x_odr_str={'Odor B >','Odor A =','Odor B <','Odor A =',''};
                x_odr_str={'' '' '' '' };
                x_ratio_ind=1;  %Toneset_Str ={ [ll{1} 'Hz tone'],[rl{1} 'Hz tone'],'psychophysics'};
                Freq(x_ind)= lf;  %Hz                
        end
        SetParam(me,'ToneFreq','user',Freq);
        if x>=length(FC)-1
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
            % s=s/max(abs(s))/2;
            [nrat,drat]=rat( RPFs / Fs );
            sRPS=resample( s, nrat, drat );
            Beep=GetParam(me,'Beep');
            Dur(x_ind)=length(sRPS)/RPFs*1000;
            SPL(x_ind)=NaN;
            FL{x}=[filename(1:end-4) ' ' num2str(Dur(x_ind(1))) 'ms'];
            xl=FL{x};
            for i=1:length(x_ind)
                Beep{x_ind(i)}=[sRPS';sRPS'];
                Str{x_ind(i)} =[ x_odr_str{i} xl];
            end
            SetParam(me,'Beep',Beep);
            SetParam(me,'ToneDur','user',Dur);
            SetParam(me,'ToneSPL','user',SPL);
            Toneset_Str{x_ratio_ind}=xl;
        else
            Dur(x_ind)=Dur_default(x_ind);
            SPL(x_ind)=SPL_default(x_ind);
            SetParam(me,'ToneDur','user',Dur);
            SetParam(me,'ToneSPL','user',SPL);
            xl=FL{x};
            Toneset_Str{x_ratio_ind}=[xl ' Hz tone'];
            for i=1:length(x_ind)
                    Str{x_ind(i)} =[ x_odr_str{i} xl ' ' num2str(SPL(x_ind(i))) 'dB ' num2str(Dur(x_ind(i))) 'ms'];
            end
            UpdateTones(x_ind);
        end
        SetParam(me,'ToneSet','list',Toneset_Str);
        SetParam(me,'Stim_Disp','user',Str);
        SetParam(me,'LeftToneFreq','list',FL,'value',lc);
        SetParam(me,'RightToneFreq','list',FL,'value',rc);
        
        eval([me '(''changeschedule'');']);
        
    case 'vp_signal'
        if GetParam(me,'VP_Signal')==7
            [filename, pathname] = uigetfile('*.wav','Pick an Wav file');
            [s, Fs]=wavread([ pathname filename]);
            nor_lvl={''}; % normalization level
            if strcmp(questdlg('Do you want to normalize the wav?','Normalization or not?','Yes','No','No'),'Yes')
                while isempty(str2num(nor_lvl{1})) %we want non-empty, numeric value
                    nor_lvl=inputdlg('Enter the normalization level (0~1), default=1 Volt','Sound level normaliztion',1,{'1'});
                end
                %normalize s
    %             s=s-mean(s);
                s=s./repmat(max(abs(s)),size(s,1),1)*str2num(nor_lvl{1});
            end
            RPFs = get_generic('sampling_rate');
            [nrat,drat]=rat( RPFs / Fs );
            sRPS=resample( s, nrat, drat )';
            VPS_Str=GetParam(me,'VP_Signal','list');
            VPS_Str{7}=[filename(1:end-4) ' ' num2str(length(sRPS)/RPFs*1000) 'ms'];
            SetParam(me,'VP_Signal','list',VPS_Str);
            if size(sRPS,1)==1
                sRPS=[sRPS;sRPS];
            end            
            vp_sound=GetParam(me,'vp_sound');
            vp_sound{7}=sRPS;
            SetParam(me,'vp_sound',vp_sound);
        else
            vp_sound=GetParam(me,'vp_sound');
        end
        if GetParam(me,'VP_Signal')>1
            SetParam(me,'VP_Signal','user',GetParam(me,'VP_Signal'));
        end
        CountedTrial=GetParam(me,'CountedTrial')+1;
        Port_Side=GetParam(me,'Port_Side'); 
        pt_sd=Port_Side(CountedTrial);
        rpbox('LoadRPSound2',{[],[vp_sound{GetParam(me,'VP_Signal')}(1,:)*~(pt_sd==1&GetParam(me,'RightGoSigSource')==1);...
                                        vp_sound{GetParam(me,'VP_Signal')}(2,:)*~(pt_sd==2&GetParam(me,'LeftGoSigSource')==1)]});

    case 'abort_signal'
        rpbox('LoadRPSound3',{[],[],abort_wn});
        
    case 'tn_for_vp'
        if GetParam(me,'Tn_for_VP')
            SetParam(me,'VP_Signal',1);
        else
            SetParam(me,'VP_Signal',GetParam(me,'VP_Signal','user'));
        end
        eval([me '(''vp_signal'');']);
        
    case 'wn_level'
        CountedTrial    =GetParam(me,'CountedTrial')+1;
        Beep=GetParam(me,'Beep');
        ToneSchedule=GetParam(me,'ToneSchedule');
        next_tone=ToneSchedule(GetParam(me,'CountedTrial')+1);
        FuzzySPL_list=GetParam(me,'FuzzySPL','list');
        FuzzySPL=FuzzySPL_list(GetParam(me,'FuzzySPL'))*(rand*2-1);
        manualSPL=GetParam(me,'manualSPL');
        SPL_adjust=FuzzySPL-manualSPL;
        SPL_adjust_schedule=GetParam(me,'SPL_adjust');
        SPL_adjust_schedule(CountedTrial)=SPL_adjust;
        SetParam(me,'SPL_adjust','value',SPL_adjust_schedule);
        
        rpbox('LoadRPSound',{Beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone)});
                
    case {'init_schedule','changeschedule'}
        change_schedule;
        if ~getparam('rpbox','run')
            rpbox('send_matrix',state_transition_matrix);
            Beep=GetParam(me,'Beep');
            vp_sound=GetParam(me,'vp_sound');
            ToneSchedule=GetParam(me,'ToneSchedule');
            CountedTrial    =GetParam(me,'CountedTrial')+1;
            next_tone=ToneSchedule(CountedTrial);
            HLight=GetParam(me,'HouseLight','list');
            if HLight(next_tone)
                rpbox('houselighton');
            else
                rpbox('houselightoff');
            end
            FuzzySPL_list=GetParam(me,'FuzzySPL','list');
            FuzzySPL=FuzzySPL_list(GetParam(me,'FuzzySPL'))*(rand*2-1);
            manualSPL=GetParam(me,'manualSPL');

            SPL_adjust=FuzzySPL-manualSPL;
            SPL_adjust_schedule=GetParam(me,'SPL_adjust');
            SPL_adjust_schedule(CountedTrial)=SPL_adjust;
            SetParam(me,'SPL_adjust','value',SPL_adjust_schedule);
            
            Port_Side=GetParam(me,'Port_Side');
            pt_sd=Port_Side(CountedTrial);
            rpbox('LoadRPSound',{Beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),...
                [vp_sound{GetParam(me,'VP_Signal')}(1,:)*~(pt_sd==1&GetParam(me,'RightGoSigSource')==1);...
                 vp_sound{GetParam(me,'VP_Signal')}(2,:)*~(pt_sd==2&GetParam(me,'LeftGoSigSource')==1)]});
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
        
    case 'fixeddelay'
        SetParamUI(me,'ToneDelay','enable','on');
        SetParamUI(me,'minRndDelay','enable','off');
        SetParamUI(me,'maxRndDelay','enable','off');        
        SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'ToneDelay')]);
        
    case 'randomdelay'
        SetParamUI(me,'ToneDelay','enable','off');
        SetParamUI(me,'minRndDelay','enable','on');
        SetParamUI(me,'maxRndDelay','enable','on');        
        SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')]);
        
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
        SetParam(me,'TotalScore',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse+RightAbort+LeftAbort));
        SetParam(me,'ValidScore',(RightHit+LeftHit)/(RightHit+LeftHit+RightMiss+LeftMiss+RightFalse+LeftFalse));
        SetParam(me,'RightScore',RightHit/(RightHit+RightMiss+RightFalse+RightAbort));
        SetParam(me,'LeftScore',LeftHit/(LeftHit+LeftMiss+LeftFalse+LeftAbort));
        SetParam(me,'Trial_Events','trial',[Trial_Events {New_Events} ]);
        SetParam(me,'Trial_Events','value',[]);

        eval([me '(''script'');']);
        SetParam(me,'CountedTrial',CountedTrial);
        
        Port_Side       =GetParam(me,'Port_Side');
        pt_sd             =Port_Side(CountedTrial);         % water Port_Side 1:Right, 2:Left, 3:Both

        RcntHis=GetParam(me,'RecentHistory');
        rcnt_trial=max(1,CountedTrial-RcntHis):CountedTrial;
        rRightHit   =size(find(floor(Result(rcnt_trial))==1 & Port_Side(rcnt_trial)==1),2);
        rLeftHit    =size(find(floor(Result(rcnt_trial))==1 & Port_Side(rcnt_trial)==2),2);
        rRightScore =rRightHit/size(find(Port_Side(rcnt_trial)==1&Result(rcnt_trial)~=4),2);
        rLeftScore  =rLeftHit/size(find(Port_Side(rcnt_trial)==2&Result(rcnt_trial)~=4),2);
        SetParam(me,'rRightScore',rRightScore);
        SetParam(me,'rLeftScore',rLeftScore);
        SetParam(me,'RecentScore',(rRightHit+ rLeftHit)/size(find(Result(rcnt_trial)~=4),2));
        
        ToneSchedule=GetParam(me,'ToneSchedule');
        Schedule=GetParam(me,'Schedule');
        ToneFreq = GetParam(me,'ToneFreq');
        ToneDur  = GetParam(me,'ToneDur');
        ToneSPL  = GetParam(me,'ToneSPL');       
        if (GetParam(me,'False_Correction') && round(Result(CountedTrial))==2)||(GetParam(me,'Miss_Correction') && Result(CountedTrial)==3)
            Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
            Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
            Port_Side(CountedTrial+Delay_correction)=pt_sd;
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
        elseif (GetParam(me,'Abort_Correction') && Result(CountedTrial)==4)
            DelaySchedule=GetParam(me,'DelaySchedule','user');
            Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
            Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
            Port_Side(CountedTrial+Delay_correction)=pt_sd;
            ToneFreq(CountedTrial+Delay_correction)=ToneFreq(CountedTrial);
            ToneDur(CountedTrial+Delay_correction) =ToneDur(CountedTrial);
            ToneSPL(CountedTrial+Delay_correction) =ToneSPL(CountedTrial);
            ToneSchedule(CountedTrial+Delay_correction)=ToneSchedule(CountedTrial);
            DelaySchedule(CountedTrial+Delay_correction)=DelaySchedule(CountedTrial);
            SetParam(me,'DelaySchedule','user',DelaySchedule);
            SetParam(me,'ToneSchedule',ToneSchedule);
            SetParam(me,'Schedule',Schedule);
            SetParam(me,'Port_Side',Port_Side);
            SetParam(me,'ToneFreq',ToneFreq);
            SetParam(me,'ToneDur',ToneDur);
            SetParam(me,'ToneSPL',ToneSPL);
        end
        Beep=GetParam(me,'Beep');
        next_tone=ToneSchedule(CountedTrial+1);
%         HLight=GetParam(me,'HouseLight','list');
%         if HLight(next_tone)
%             rpbox('houselighton');
%         else
%             rpbox('houselightoff');
%         end
        vp_sound=GetParam(me,'vp_sound');
        FuzzySPL_list=GetParam(me,'FuzzySPL','list');
        FuzzySPL=FuzzySPL_list(GetParam(me,'FuzzySPL'))*(rand*2-1);
        manualSPL=GetParam(me,'manualSPL');

        SPL_adjust=FuzzySPL-manualSPL;
        SPL_adjust_schedule=GetParam(me,'SPL_adjust');
        SPL_adjust_schedule(CountedTrial)=SPL_adjust;
        SetParam(me,'SPL_adjust','value',SPL_adjust_schedule);

        rpbox('LoadRPSound',{Beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),...
            [vp_sound{GetParam(me,'VP_Signal')}(1,:)*~(pt_sd==1&GetParam(me,'RightGoSigSource')==1);...
             vp_sound{GetParam(me,'VP_Signal')}(2,:)*~(pt_sd==2&GetParam(me,'LeftGoSigSource')==1)]});
        update_plot;
        if Getparam(me,'AdaptiveTimeOut') && CountedTrial>20
            performance_index=[-1 .5  .6  .65 .7 .75 .8 .85];
            suggested_timeout=[ 3 3.5  4  4.5  5 5.5  6  7];
            Setparam(me,'L1R1TimeOut',suggested_timeout(find(GetParam(me,'ValidScore')>performance_index, 1, 'last' )));
            Setparam(me,'L2R2TimeOut',suggested_timeout(find(GetParam(me,'ValidScore')>performance_index, 1, 'last' )));
        end
        rpbox('send_matrix',state_transition_matrix);
        
        % check trial_limit & H2O_limit
        if (RightHit+LeftHit+RightFalse+LeftFalse) > GetParam('tone_odor_2ac_5port','trial_limit') ||...
           (GetParam('tone_odor_2ac_5port','lefth2oreward')+GetParam('tone_odor_2ac_5port','righth2oreward')) > GetParam('tone_odor_2ac_5port','H2O_limit')
            SetParam('rpbox','Run',0);
            for i=1:10
                beep;
                pause(2);
            end
        end
        
    case 'script'
        CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run')+ (GetParam(me,'CountedTrial')==0)+1;
        block_length=GetParam(me,'BlockLength');
        if GetParam(me,'Script')==2
            if CountedTrial<3
                SetParam(me,'l1watervalvedur','user',GetParam(me,'l1watervalvedur'));
                SetParam(me,'r1watervalvedur','user',GetParam(me,'r1watervalvedur'));
                SetParam(me,'l2watervalvedur','user',GetParam(me,'l2watervalvedur'));
                SetParam(me,'r2watervalvedur','user',GetParam(me,'r2watervalvedur'));
            elseif  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=1
                SetParam(me,'l1watervalvedur',GetParam(me,'l1watervalvedur','user'));
                SetParam(me,'r1watervalvedur',GetParam(me,'r1watervalvedur','user'));
                SetParam(me,'l2watervalvedur',GetParam(me,'l2watervalvedur','user')/100);
                SetParam(me,'r2watervalvedur',GetParam(me,'r2watervalvedur','user')/100);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=5
                SetParam(me,'l1watervalvedur',GetParam(me,'l1watervalvedur','user')/100);
                SetParam(me,'r1watervalvedur',GetParam(me,'r1watervalvedur','user')/100);
                SetParam(me,'l2watervalvedur',GetParam(me,'l2watervalvedur','user'));
                SetParam(me,'r2watervalvedur',GetParam(me,'r2watervalvedur','user'));
            end        
        elseif GetParam(me,'Script')==3 % adaptive
            if  CountedTrial>block_length && mod( CountedTrial/block_length ,2)==0
                ToneRatio=GetParam(me,'ToneRatio')*100;
                dr=ToneRatio(end); %odor_ratio
                dr=dr*50/(50-dr);
                Schedule=GetParam(me,'Schedule');
                Result=GetParam(me,'Result');
                tone_list=GetParam(me,'Tone_List');
                Performance=zeros(size(tone_list));
                Valid_Performance=Performance;
                n_Hit=Performance;
                n_Abt=Performance;
                n_trial=Performance;
                for i=1:length(tone_list)
                    trial_idx=find(Schedule(1:CountedTrial)==i);
                    n_trial(i)=length(trial_idx);
                    n_Abt(i)=size(find(Result(trial_idx)==4),2);
                    n_Hit(i)=size(find(floor(Result(trial_idx))==1),2);
                    Performance(i)=n_Hit(i)/n_trial(i);
                    Valid_Performance(i)=n_Hit(i)/ (n_trial(i)-n_Abt(i));
                end
                if mean(Valid_Performance([9 18]))<.8
                    dr=20*50/(50-20);
                elseif mean(Valid_Performance([9 18]))>=.8
                    dr=15*50/(50-15);
                end
                progessive_ratio={
               [ 23    15    12     0      0    0     0     0     0     0     0     0    0    12    15    23  dr  dr  ];
               [ 13    15    22     0      0    0     0     0     0     0     0     0    0    22    15    13  dr  dr  ];
               [ 13    13    12    12      0    0     0     0     0     0     0     0   12    12    13    13  dr  dr  ];
               [  8     8    10    12     12    0     0     0     0     0     0    12   12    10     8     8  dr  dr  ];
               [  5     6     8    10     10   11     0     0     0     0    11    10   10     8     6     5  dr  dr  ];
               [  2     4     6     8      9   10    11     0     0    11    10     9    8     6     4     2  dr  dr  ];
               [  0     2     4     6      8    9    10     11   11    10     9     8    6     4     2     0  dr  dr  ];};

                if mean(Valid_Performance([1 2 16 17]))<.75 || isnan(mean(Valid_Performance([1 2 16 17])))
                    SetParam(me,'ToneRatio',progessive_ratio{1}/sum(progessive_ratio{1}));
                elseif mean(Valid_Performance([1 2 16 17]))>.8
                    if mean(Valid_Performance([2 3 15 16]))>.75
                        if mean(Valid_Performance([3 4 14 15]))>.7
                            if mean(Valid_Performance([4 5 13 14]))>.7
                                if mean(Valid_Performance([5 6 12 13]))>.65
                                    if mean(Valid_Performance([6 7 11 12]))>.65
                                        SetParam(me,'ToneRatio',progessive_ratio{7}/sum(progessive_ratio{7}));
                                    else
                                        SetParam(me,'ToneRatio',progessive_ratio{6}/sum(progessive_ratio{6}));
                                    end
                                else
                                    SetParam(me,'ToneRatio',progessive_ratio{5}/sum(progessive_ratio{5}));
                                end
                            else
                                SetParam(me,'ToneRatio',progessive_ratio{4}/sum(progessive_ratio{4}));
                            end
                        else
                            SetParam(me,'ToneRatio',progessive_ratio{3}/sum(progessive_ratio{3}));
                        end
                    else
                        SetParam(me,'ToneRatio',progessive_ratio{2}/sum(progessive_ratio{2}));
                    end
                end
                eval([me '(''changeschedule'');']);
            end
            
        elseif GetParam(me,'Script')==4
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=7
                SetParam(me,'ToneSet',7);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                eval([me '(''toneset'');']);
            end        
        elseif GetParam(me,'Script')==5
            if  CountedTrial >=99 && block_length~=5555&& block_length~=555
                Port_Side=GetParam(me,'Port_Side');
                Port_Side(101:end)=2;
                SetParam(me,'Port_Side',Port_Side);
                SetParam(me,'BlockLength',5555);
            end
            if  CountedTrial >=399 && block_length==5555
                eval([me '(''changeschedule'');']);
                SetParam(me,'BlockLength',555);
            end
            
        elseif GetParam(me,'Script')==6
            if  CountedTrial >=99 && block_length~=5555&& block_length~=555
                Port_Side=GetParam(me,'Port_Side');
                Port_Side(101:end)=1;
                SetParam(me,'Port_Side',Port_Side);
                SetParam(me,'BlockLength',5555);
            end
            if  CountedTrial >=399 && block_length==5555
                eval([me '(''changeschedule'');']);
                SetParam(me,'BlockLength',555);
            end
        elseif GetParam(me,'Script')==7
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=1
                SetParam(me,'ToneSet',1);
                eval([me '(''toneset'');']);
            end
        elseif GetParam(me,'Script')==8 % auditory block <==> olfactory A vs B w/ tone distractor
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                SetParam(me,'RandomDelay',1);
                SetParam(me,'FixedDelay',0);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=8
                SetParam(me,'ToneSet',8);
                SetParam(me,'RandomDelay',1);
                SetParam(me,'FixedDelay',0);
                eval([me '(''toneset'');']);
            end        
        elseif GetParam(me,'Script')==9 % MSA symmetric 1, odor && odor w/ tone <==> auditory && auditory w/ odor
            if  mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=4
                    SetParam(me,'ToneSet',4);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',60);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=14
                    SetParam(me,'ToneSet',14);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',60);
                    eval([me '(''toneset'');']);
                end
            elseif ~mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=1
                    SetParam(me,'ToneSet',1);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=15
                    SetParam(me,'ToneSet',15);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                end
            end
        elseif GetParam(me,'Script')==10 % MSA symmetric 2, odor && odor w/ tone <==> auditory && auditory w/ odor
            if  mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=4
                    SetParam(me,'ToneSet',4);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',80);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=14
                    SetParam(me,'ToneSet',14);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',80);
                    eval([me '(''toneset'');']);
                end
            elseif ~mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=1
                    SetParam(me,'ToneSet',1);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=15
                    SetParam(me,'ToneSet',15);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                end
            end
        elseif GetParam(me,'Script')==11 % Full MSA symmetric, odor w/ tone <==> auditory w/ odor
            if  mod(ceil(CountedTrial/block_length),2)
                 if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=4
                    SetParam(me,'ToneSet',4);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',90);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=13
                    SetParam(me,'ToneSet',13);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',90);
                    eval([me '(''toneset'');']);
                end
            elseif ~mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=1
                    SetParam(me,'ToneSet',1);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=8
                    SetParam(me,'ToneSet',8);
                    SetParam(me,'RandomDelay',1);
                    SetParam(me,'FixedDelay',0);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                end
            end
        elseif GetParam(me,'Script')==12 % increase vpd
            if GetParam(me,'RecentScore')>0.9
                SetParam(me,'minValidPokeDur',GetParam(me,'minValidPokeDur')+1);
            end
        end
        
    case 'restore'
        var=lower(...
            {'LastTonePokeDur'  'LeftAbort'  'RightAbort'  'l1WaterValveDur' 'r1WaterValveDur' ...
                'l2WaterValveDur' 'r2WaterValveDur' ...
                'FirstTonePokeDur' 'LeftFalse'  'RightFalse'  'minValidPokeDur'	'maxValidPokeDur'...
                'CountedTrial'     'LeftMiss'   'RightMiss'   'WaterAvailDur' 'Odor_Tone_SOA'...
                'ValidScore'       'LeftHit'    'RightHit'    'DirectDelivery'   'maxRndDelay'...
                'RecentScore'      'rLeftScore' 'rRightScore' 'RecentHistory'    'minRndDelay'...
                'TotalScore'       'LeftScore'  'RightScore'  'SameSideLimit'    'ToneDelay'});
        for i=1:length(var)
            Setparam(me,var{i},'h',findobj('tag',var{i},'style','edit'));
        end
        
    case 'close'
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=UpdateTones(varargin)
RPFs = get_generic('sampling_rate');
Beep=GetParam(me,'Beep');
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
Freq=GetParam(me,'ToneFreq','user');
Dur=GetParam(me,'ToneDur','user');
SPL=GetParam(me,'ToneSPL','user');
n_tones=length(Freq);
ToneAttenuation = ones(1,n_tones)*70 -SPL;
if nargin
    Tn_index=varargin{1};
else
    Tn_index=1:length(Freq);
end
for tn=Tn_index
    if isempty(PP_left) | Freq(tn)== -1
        ToneAttenuation_adj_left = ToneAttenuation(tn);
    else
        ToneAttenuation_adj_left = ToneAttenuation(tn) - ppval(PP_left, log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_left = ToneAttenuation_adj_left .* (ToneAttenuation_adj_left > 0);
    end
    if isempty(PP_right) | Freq(tn)== -1
        ToneAttenuation_adj_right = ToneAttenuation(tn);        
    else
        ToneAttenuation_adj_right= ToneAttenuation(tn) - ppval(PP_right, log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_right = ToneAttenuation_adj_right .* (ToneAttenuation_adj_right > 0);
    end
    Beep_left = 1 * MakeBeep(RPFs, ToneAttenuation_adj_left ,Freq(tn), Dur(tn),3);
    Beep_right= 1 * MakeBeep(RPFs, ToneAttenuation_adj_right,Freq(tn), Dur(tn),3);    
    Beep{tn} = [Beep_left;Beep_right];
end

SetParam(me,'Beep',Beep);
out=Beep;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=fresh_wn(next_tone)
Dur=GetParam(me,'ToneDur','user');
WN_SPL =GetParam(me,'WN_SPL');
OdorCh =GetParam(me,'OdorChannel');
OdorCh =OdorCh(next_tone);
RPFs = get_generic('sampling_rate');
if OdorCh && ~GetParam(me,'WN_for_Odor')
    wn_mono= 1 * MakeBeep(RPFs, 300 ,-1, Dur(next_tone),3);
    wn     = [wn_mono;wn_mono];
else
    Attenuation = 70 - WN_SPL(GetParam(me,'wn_level'));
    wn_mono= 1 * MakeBeep(RPFs, Attenuation ,-1, Dur(next_tone),3);
    wn     = [wn_mono;wn_mono];
end
out=wn;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=abort_wn(next_tone)
RPFs = get_generic('sampling_rate');
abrt_sig=GetParam(me,'Abort_Signal');
Dur_Atten=GetParam(me,'Abort_Signal','user');
Dur=Dur_Atten(abrt_sig*2-1);
Atten=Dur_Atten(abrt_sig*2);
if Dur==0
    wn=0;
else
    wn  = 1 * MakeBeep(RPFs, Atten ,-1, Dur,3);
end
out=wn;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_transition_matrix
% varargin={vpd,wad,pt_sd,tnd,tmo}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)

global right1led left1led right1water left1water left2led right2led right2water left2water center1led
LED_for_H2O=GetParam(me,'LED_for_H2O');
r1w=right1water+right1led*LED_for_H2O;
l1w=left1water+left1led*LED_for_H2O;
b1w=left1water+right1water+(right1led+left1led)*LED_for_H2O;
r2w=right2water;
l2w=left2water;
b2w=left2water+right2water;
c1led=center1led;
blLED=left1led+left2led;
brLED=right1led+right2led;
allLED=center1led+left1led+left2led+right1led+right2led;

CountedTrial = GetParam(me,'CountedTrial')+1;
dd=(GetParam(me,'DirectDelivery')>CountedTrial)*3;
wad=GetParam(me,'WaterAvailDur');
Port_Side=GetParam(me,'Port_Side'); 
pt_sd=Port_Side(CountedTrial);         % water Port_Side 1:Right, 2:Left, 3:Both
ToneSchedule=GetParam(me,'ToneSchedule');
DelaySchedule=GetParam(me,'DelaySchedule','user');
VPDSchedule=GetParam(me,'VPDSchedule','user');
och=GetParam(me,'OdorChannel');
och=och(ToneSchedule((CountedTrial)));
odr=och + (2^0)*(och~=0);    %RP2 only, turn on "null odor"
dlo=GetParam(me,'DelayOdor');
dlo=odr*(~dlo);
vpo_ch=GetParam(me,'VP_Odor','user');
vpo=vpo_ch(GetParam(me,'VP_Odor'));
dlt=GetParam(me,'DelayTone');
dlt=(1)*(~dlt);
tnd=GetParam(me,'ToneDur');
tnd=tnd(CountedTrial)/1000;
iti=GetParam(me,'ITI');
to1=GetParam(me,'L1R1TimeOut');
to2=GetParam(me,'L2R2TimeOut');
L1d=[32 49];
R1d=[30 45];
L2d=[33 51];
R2d=[31 47];
L1d=L1d(GetParam(me,'L1_2xH2O')+1);
R1d=R1d(GetParam(me,'R1_2xH2O')+1);
L2d=L2d(GetParam(me,'L2_2xH2O')+1);
R2d=R2d(GetParam(me,'R2_2xH2O')+1);
l1vd=GetParam(me,'l1WaterValveDur');
r1vd=GetParam(me,'r1WaterValveDur');
l2vd=GetParam(me,'l2WaterValveDur');
r2vd=GetParam(me,'r2WaterValveDur');
soa=GetParam(me,'Odor_Tone_SOA')/1000;
if soa < 0.003  % soa has to be larger than the sampling reate of RPDevice
    soa=0.003;  % sec
end
rst=GetParam(me,'RewardStepTime');

if VPDSchedule(CountedTrial) && getparam('rpbox','run')
    vpd=VPDSchedule(CountedTrial);
else
    if GetParam(me,'UseMinVPD')
        vpd=GetParam(me,'minValidPokeDur')/1000;
    else
        vpd=(GetParam(me,'minValidPokeDur')+(exp(-rand)-exp(-1))*(GetParam(me,'maxValidPokeDur')-GetParam(me,'minValidPokeDur'))/(1-exp(-1)))/1000;        
    end   
    VPDSchedule(CountedTrial)=vpd;
    SetParam(me,'VPDSchedule','user',VPDSchedule);
end
SetParam(me,'VPDSchedule','value',vpd*1000);
if vpd < 0.003 % vpd has to be larger than the sampling reate of RPDevice
    vpd=0.003;  % sec
end

ltd=(tnd-vpd);  %leftover tone duration
ltd=ltd*(ltd>0);
if  0 < ltd && ltd < 0.003  % ltd has to be larger than the sampling reate of RPDevice
    ltd=0.003;  % sec
end

if DelaySchedule(CountedTrial) && getparam('rpbox','run')
    dly=DelaySchedule(CountedTrial);
else
    if GetParam(me,'FixedDelay')
        dly=GetParam(me,'ToneDelay')/1000;
    elseif GetParam(me,'RandomDelay')
        dly=(GetParam(me,'minRndDelay')+(exp(-rand)-exp(-1))*(GetParam(me,'maxRndDelay')-GetParam(me,'minRndDelay'))/(1-exp(-1)))/1000;
    end
    DelaySchedule(CountedTrial)=dly;
    SetParam(me,'DelaySchedule','user',DelaySchedule);
end
SetParam(me,'DelaySchedule','value',dly*1000);
if dly < 0.002 % dly has to be larger than the sampling reate of RPDevice and also leaves room for SOA
    dly=0.002;  % sec
end
if dly <= soa % vpd has to be larger than the sampling reate of RPDevice
    soa = dly-0.001;  % sec
end

vpt=GetParam(me,'Tn_for_VP')*(1);
fpn=GetParam(me,'AbortWN_for_FP')*(3);
rsps= 9-7*~(dlt|dlo); %right short poke switch, if delay tone&odor, then doesn't count as short poke
lsps=19-7*~(dlt|dlo); %left short poke switch, if delay tone&odor, then doesn't count as short poke
bsps=29-7*~(dlt|dlo); %both short poke switch, if delay tone&odor, then doesn't count as short poke

if pt_sd+dd==1
    state_transition_mtrx=[ ...                                  %Right Side Water Port #1 & 2
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0     2           iti   0       0;   % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1     3           iti   0       0;   % State  1 "ITI-State w/ center poke already in"
        3    2     2    2     2    2     2    2     2    2     2           600   0       0;   % State  2 "Pre-State"
        3  rsps    3    3     3    3     3    3     3    3     4       dly-soa   dlo   dlt;   % State  3 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
        4   10     4    4     4    4     4    4     4    4     5           soa   odr     0;   % State  4 "Center Poke in, before tone on / Start Odor delivery"
        5   10     5    5     5    5     5    5     5    5     6+(ltd==0)  vpd   odr 1-dlt;   % State  5 "tone on"
        6    6    34    6    30    6    35    6    31    6     7           ltd   odr     0;   % State  6 "pre- Center Poke out"
        8    8    34    7    30    7    35    7    31    7     9           rst   vpo     2;   % State  7 "Valid Poke Signal"
        8    8    34    8    30    8    35    8    31    8    40           wad   0       0;   % State  8 "Reward Avaiable Dur"
        9    9    34    9    R1d   9    35    9    R2d   9    40           wad   0       0;   % State  9 "Reward Avaiable Dur"
       10   10    42   10    41   10    42   10    41   10    512          to1  c1led    3;   % State 10 "ShortPoke => Abort => white noise "
         zeros(19,14);
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==>small reward! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==>Big reward!!! :)"
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==>small reward! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==>Big reward!!! :)"
       34   34    34   34    34   34    34   34    34   34     43          to1  allLED  fpn;  % State 34 "False L/R ,choose small reward => Air puff "
       35   35    35   35    35   35    35   35    35   35     43          to2  allLED  fpn;  % State 35 "False L/R ,choose big reward  => Air puff "
         zeros(4,14);
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          to1  c1led    0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*to1  c1led    0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512         .001  c1led    0;   % State 43 "Time Out "
         zeros(1,14);
       45   45    45   45    45   45    45   45    45   45     46         r1vd  r1w      0;   % State 45 "Valid Poke ==> Water!!! :)"
       46   46    46   46    46   46    46   46    46   46     30         1.00   0       0;   % State 46 "Valid Poke ==> Water!!! :)"
       47   47    47   47    47   47    47   47    47   47     48         r2vd  r2w      0;   % State 47 "Valid Poke ==> Water!!! :)"
       48   48    48   48    48   48    48   48    48   48     31         1.00   0       0;   % State 48 "Valid Poke ==> Water!!! :)"
       49   49    49   49    49   49    49   49    49   49     50         l1vd  l1w      0;   % State 49 "Valid Poke ==> Water!!! :)"
       50   50    50   50    50   50    50   50    50   50     32         1.00   0       0;   % State 50 "Valid Poke ==> Water!!! :)"
       51   51    51   51    51   51    51   51    51   51     52         l2vd  l2w      0;   % State 51 "Valid Poke ==> Water!!! :)"
       52   52    52   52    52   52    52   52    52   52     33         1.00   0       0;]; % State 52 "Valid Poke ==> Water!!! :)"

elseif pt_sd+dd==2
    state_transition_mtrx=[ ...                                  %Left Side Water Port #1 & 2
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0    12           iti   0       0;   % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1    13           iti   0       0;   % State  1 "ITI-State w/ center poke already in"
        zeros(10,14);
       13   12    12   12    12   12    12   12    12   12    12           600   0       0;   % State 12 "Pre-State"
       13  lsps   13   13    13   13    13   13    13   13    14       dly-soa   dlo   dlt;   % State 13 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
       14   20    14   14    14   14    14   14    14   14    15           soa   odr     0;   % State 14 "Center Poke in, before tone on / Start Odor delivery"
       15   20    15   15    15   15    15   15    15   15    16+(ltd==0)  vpd   odr 1-dlt;   % State 15 "tone on"
       16   16    32   16    38   16    33   16    39   16    17           ltd   odr     0;   % State 16 "pre- Center Poke out"
       18   18    32   17    38   17    33   17    39   17    19           rst   vpo     2;   % State 17 "Valid Poke Signal"
       18   18    32   18    38   18    33   18    39   18    40           wad   0       0;   % State 18 "Reward Avaiable Dur"
       19   19    L1d  19    38   19    L2d  19    39   19    40           wad   0       0;   % State 19 "Reward Avaiable Dur"
       20   20    41   20    42   20    42   20    42   20    512          to1  c1led    3;   % State 20 "ShortPoke => Abort => white noise "
         zeros(9,14);
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==>small reward! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==>Big reward!!! :)"
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==>small reward! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==>Big reward!!! :)"
          zeros(4,14);
       38   38    38   38    38   38    38   38    38   38     43          to1  allLED  fpn;  % State 38 "False L/R ,choose small reward => Air puff "
       39   39    39   39    39   39    39   39    39   39     43          to2  allLED  fpn;  % State 39 "False L/R ,choose big reward  => Air puff "
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          to1  c1led    0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*to1  c1led    0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512         .001  c1led    0;   % State 43 "Time Out "
         zeros(1,14);
       45   45    45   45    45   45    45   45    45   45     46         r1vd  r1w      0;   % State 45 "Valid Poke ==> Water!!! :)"
       46   46    46   46    46   46    46   46    46   46     30         1.00   0       0;   % State 46 "Valid Poke ==> Water!!! :)"
       47   47    47   47    47   47    47   47    47   47     48         r2vd  r2w      0;   % State 47 "Valid Poke ==> Water!!! :)"
       48   48    48   48    48   48    48   48    48   48     31         1.00   0       0;   % State 48 "Valid Poke ==> Water!!! :)"
       49   49    49   49    49   49    49   49    49   49     50         l1vd  l1w      0;   % State 49 "Valid Poke ==> Water!!! :)"
       50   50    50   50    50   50    50   50    50   50     32         1.00   0       0;   % State 50 "Valid Poke ==> Water!!! :)"
       51   51    51   51    51   51    51   51    51   51     52         l2vd  l2w      0;   % State 51 "Valid Poke ==> Water!!! :)"
       52   52    52   52    52   52    52   52    52   52     33         1.00   0       0;]; % State 52 "Valid Poke ==> Water!!! :)"

elseif pt_sd+dd==3
    state_transition_mtrx=[ ...                                  % both Left/right Left Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0    22           iti   0       0;   % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1    23           iti   0       0;   % State  1 "ITI-State w/ center poke already in"
        zeros(20,24);
       23   22    22   22    22   22    22   22    22   22    22           600   0       0;   % State 22 "Pre-State"
       23  bsps   23   23    23   23    23   23    23   23    24       dly-soa   dlo   dlt;   % State 23 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
       24   29    24   24    24   24    24   24    24   24    25           soa   odr     0;   % State 24 "Center Poke in, before tone on / Start Odor delivery"
       25   29    25   25    25   25    25   25    25   25    26+(ltd==0)  vpd   odr 1-dlt;   % State 25 "tone on"
       26   26    32   26    30   26    33   26    31   26    27           ltd   odr     0;   % State 26 "pre- Center Poke out"
       28   28    32   27    30   27    33   27    31   27    40           wad   vpo     2;   % State 27 "Valid Poke Signal"
       28   28    32   28    30   28    33   28    31   28    40           wad   0       0;   % State 28 "Reward Avaiable Dur"
       29   29    41   29    42   29    41   29    42   29    512          to1  c1led    3;   % State 29 "ShortPoke => Abort => white noise "

       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==>small reward! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==>Big reward!!! :)"
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==>small reward! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==>Big reward!!! :)"
       zeros(6,24);
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          to1  c1led    0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*to1  c1led    0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          to1  c1led    0;]; % State 43 "Time Out "


elseif pt_sd+dd==4
    state_transition_mtrx=[ ...                                  % Right Side Water Port direct delivery
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0   0     0    0     0   0       1           iti   0       0;   % State 0 "ITI-State"
        2    1     1    1     1   1     1    1     1   1       1           600   0       0;   % State 1 "Pre-State"
        2    7     2    2     2   2     2    2     2   2       3           dly   dlo   dlt;   % State 2 "Center Poke in, before tone on"
        3    7     3    3     3   3     3    3     3   3       4+(ltd==0)  vpd   odr 1-dlt;   % State 3 "tone on"
        4    5     8    0     5   0     8    0     5   0       5           ltd   odr     0;   % State 4 "pre- Center Poke out"
        5    5     5    5     5   5     5    5     5   5       6          r2vd r2w+vpo   2;   % State 5 "Valid Poke ==> Water!!! :)"
        6    6     6    6    10  10     6    6    10  10       9           wad   vpt     0;   % State 6 "rat finds Water!!! :)"
        7    7     7    7     7   7     7    7     7   7       0          .001   0       0;   % State 7 "ShortPoke => Abort"
        8    8     8    8     8   8     8    8     8   8       0          .001   0       0;   % State 8 "FalsePoke, wrong side "
        9    9     9    9     9   9     9    9     9   9       0          .001   0       0;   % State 9 "ValidTonePoke but missed reward"
       10   10    10   10    10  10    10   10    10  10      512         .001   0       0;]; % State 10 "rat finds Water@Right water port!!! :)"

elseif pt_sd+dd==5
    state_transition_mtrx=[ ...                                  % Left Side Water Port 1&2 direct delivery
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0   0     0    0     0   0       1           iti   0       0;   % State 0 "ITI-State"
        2    1     1    1     1   1     1    1     1   1       1           600   0       0;   % State 1 "Pre-State"
        2    7     2    2     2   2     2    2     2   2       3           dly   dlo   dlt;   % State 2 "Center Poke in, before tone on"
        3    7     3    3     3   3     3    3     3   3       4+(ltd==0)  vpd   odr 1-dlt;   % State 3 "tone on"
        4    5     8    0     5   0     8    0     5   0       5           ltd   odr     0;   % State 4 "pre- Center Poke out"
        5    5     5    5     5   5     5    5     5   5       6          l2vd l2w+vpo   2;   % State 5 "Valid Poke ==> Water!!! :)"
        6    6    10   10     6   6    10   10     6   6       9           wad   vpt     0;   % State 6 "rat finds Water!!! :)"
        7    7     7    7     7   7     7    7     7   7       0          .001   0       0;   % State 7 "ShortPoke => Abort"
        8    8     8    8     8   8     8    8     8   8       0          .001   0       0;   % State 8 "FalsePoke, wrong side "
        9    9     9    9     9   9     9    9     9   9       0          .001   0       0;   % State 9 "ValidTonePoke but missed reward"
       10   10    10   10    10  10    10   10    10  10      512         .001   0       0;]; % State 10 "rat finds Water@Right water port!!! :)"

end
out=state_transition_mtrx;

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

BlankSchedule=zeros(1,GetParam(me,'MaxTrial'));
SetParam(me,'Result','value',BlankSchedule);
SetParam(me,'Schedule','value',BlankSchedule);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_event
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
CountedTrial    =GetParam(me,'CountedTrial')+1;
dd=(GetParam(me,'DirectDelivery')>CountedTrial);
Trial_Events    =GetParam(me,'Trial_Events','value');
Result          =GetParam(me,'Result');
TonePokeDur     =GetParam(me,'TonePokeDur');
nTonePoke       =GetParam(me,'nTonePoke');

if dd
    rHit =[10 11];
    lHit =[20 11];
    rAbort =[0 0];
    lAbort =[0 0];
    bAbort =[0 0];
    rFalse =[0 0];
    lFalse =[0 0];
    bFalse =[0 0];
    rMiss =[0 0];
    lMiss =[0 0];
    bMiss =[0 0]; 
else
    rHit =[30 11;31 11];
    lHit =[32 11;33 11];
    r2Hit =[45 11;47 11];
    l2Hit =[49 11;51 11];
    rAbort =[4 2;5 2];
    lAbort =[14 2;15 2];
    bAbort =[24 2;25 2];
    rFalse =[34 11;35 11];
    lFalse =[38 11;39 11];
    bFalse =[44 11];
    rMiss =[9 11;  8 11];
    lMiss =[19 11;18 11];
    bMiss =[27 11;28 11];
end

Event=Getparam('rpbox','event','user'); % [state,chan,event time]
for i=1:size(Event,1)
    if Event(i,2)==1        %tone poke in
        if ismember(Event(i,1),[1 2 11 12 21 22]) && (CountedTrial-1)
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
%     elseif Event(i,2)==3    %Left 1 poke in
%     elseif Event(i,2)==4    %Left 1 poke out
%     elseif Event(i,2)==5    %Left 2 poke in
%     elseif Event(i,2)==6    %Left 2 poke out
%     elseif Event(i,2)==7    %Right 1 poke in
%     elseif Event(i,2)==9    %Right 2 poke in
   
    elseif Event(i,2)==11    % time up
    % hit 
        if sum(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))
            Result(CountedTrial) =1+ 0.1*find(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))+mod(Result(CountedTrial),.1);
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');            
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1+ 0.1*find(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))+mod(Result(CountedTrial),.1);
            message(me,['Left Hit #' num2str(GetParam(me,'LeftHit')+1)],'cyan');
            SetParam(me,'LeftHit',GetParam(me,'LeftHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % hit w/ 2xH2O 
        elseif sum(prod(double(repmat(Event(i,1:2),size(r2Hit,1),1)==r2Hit),2))
            Result(CountedTrial) =1.02;  % Hit
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(l2Hit,1),1)==l2Hit),2))
            Result(CountedTrial) =1.02;  % Hit
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % False    
        elseif sum(prod(double(repmat(Event(i,1:2),size(rFalse,1),1)==rFalse),2))
            Result(CountedTrial) =2+ 0.1*find(prod(double(repmat(Event(i,1:2),size(rFalse,1),1)==rFalse),2));
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'RightFalse')+1)],'red');            
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2));
            % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'LeftFalse')+1)],'red');
            SetParam(me,'LeftFalse',GetParam(me,'LeftFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bFalse,1),1)==bFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(bFalse,1),1)==bFalse),2));
            % FalsePoke, wrong side
            message(me,'Wrong side, FalsePoke ','red');            
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+.5);
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % miss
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
        end
    end
end
SetParam(me,'Result',Result);
SetParam(me,'nTonePoke',nTonePoke);
SetParam(me,'Trial_Events','value',Trial_Events);
SetParam('rpbox','event','user',[]);    %clearing events so it won't get counted twice

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function restore_event(trial_events)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
CountedTrial    =GetParam(me,'CountedTrial')+1;
dd=(GetParam(me,'DirectDelivery')>CountedTrial);
Trial_Events    =GetParam(me,'Trial_Events','value');
Result          =GetParam(me,'Result');
TonePokeDur     =GetParam(me,'TonePokeDur');
nTonePoke       =GetParam(me,'nTonePoke');
Port_Side       =GetParam(me,'Port_Side'); 
if dd
    rHit =[10 11];
    lHit =[20 11];
    rAbort =[0 0];
    lAbort =[0 0];
    bAbort =[0 0];
    rFalse =[0 0];
    lFalse =[0 0];
    bFalse =[0 0];
    rMiss =[0 0];
    lMiss =[0 0];
    bMiss =[0 0]; 
else
    rHit =[30 11;31 11];
    lHit =[32 11;33 11];
    r2Hit =[45 11;47 11];
    l2Hit =[49 11;51 11];
    rAbort =[4 2;5 2];
    lAbort =[14 2;15 2];
    bAbort =[24 2;25 2];
    rFalse =[34 11;35 11];
    lFalse =[38 11;39 11];
    bFalse =[44 11];
    rMiss =[9 11;  8 11];
    lMiss =[19 11;18 11];
    bMiss =[27 11;28 11];
end

Event=trial_events(:,[3 4 2 5]); % [state,chan,event time, new state]
for i=1:size(Event,1)
    if Event(i,2)==1        %tone poke in
        if ismember(Event(i,1),[1 2 11 12 21 22]) && (CountedTrial-1)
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
            CountedTrial=CountedTrial+1;
            message(me,['ShortPoke => RightAbort #' num2str(GetParam(me,'RightAbort')+1)],'green');
            SetParam(me,'RightAbort',GetParam(me,'RightAbort')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lAbort,1),1)==lAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort 
            CountedTrial=CountedTrial+1;
            message(me,['ShortPoke => LeftAbort #' num2str(GetParam(me,'LeftAbort')+1)],'green');
            SetParam(me,'LeftAbort',GetParam(me,'LeftAbort')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bAbort,1),1)==bAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort 
            CountedTrial=CountedTrial+1;
            message(me,['ShortPoke => Abort #' num2str(GetParam(me,'LeftAbort')+GetParam(me,'RightAbort'))],'green');            
            SetParam(me,'RightAbort',GetParam(me,'RightAbort')+.5);
            SetParam(me,'LeftAbort',GetParam(me,'LeftAbort')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
%     elseif Event(i,2)==3    %Left 1 poke in
%     elseif Event(i,2)==4    %Left 1 poke out
%     elseif Event(i,2)==5    %Left 2 poke in
%     elseif Event(i,2)==6    %Left 2 poke out
%     elseif Event(i,2)==7    %Right 1 poke in
%     elseif Event(i,2)==9    %Right 2 poke in
   
    elseif Event(i,2)==11    % time up
    % hit 
        if sum(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))
            Result(CountedTrial) =1+ 0.1*find(prod(double(repmat(Event(i,1:2),size(rHit,1),1)==rHit),2))+mod(Result(CountedTrial),.1);
            Port_Side(CountedTrial)=1;
            CountedTrial=CountedTrial+1;
            message(me,['Right Hit #' num2str(GetParam(me,'RightHit')+1)],'cyan');            
            SetParam(me,'RightHit',GetParam(me,'RightHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))
            Result(CountedTrial) =1+ 0.1*find(prod(double(repmat(Event(i,1:2),size(lHit,1),1)==lHit),2))+mod(Result(CountedTrial),.1);
            Port_Side(CountedTrial)=2;
            CountedTrial=CountedTrial+1;
            message(me,['Left Hit #' num2str(GetParam(me,'LeftHit')+1)],'cyan');
            SetParam(me,'LeftHit',GetParam(me,'LeftHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % hit w/ 2xH2O 
        elseif sum(prod(double(repmat(Event(i,1:2),size(r2Hit,1),1)==r2Hit),2))
            Result(CountedTrial) =1.02;  % Hit
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(l2Hit,1),1)==l2Hit),2))
            Result(CountedTrial) =1.02;  % Hit
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % False    
        elseif sum(prod(double(repmat(Event(i,1:2),size(rFalse,1),1)==rFalse),2))
            Result(CountedTrial) =2+ 0.1*find(prod(double(repmat(Event(i,1:2),size(rFalse,1),1)==rFalse),2));
            Port_Side(CountedTrial)=1;
            CountedTrial=CountedTrial+1;
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'RightFalse')+1)],'red');            
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(lFalse,1),1)==lFalse),2));
            Port_Side(CountedTrial)=2;
            CountedTrial=CountedTrial+1;
            % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'LeftFalse')+1)],'red');
            SetParam(me,'LeftFalse',GetParam(me,'LeftFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bFalse,1),1)==bFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(bFalse,1),1)==bFalse),2));
            Port_Side(CountedTrial)=3;
            CountedTrial=CountedTrial+1;
            % FalsePoke, wrong side
            message(me,'Wrong side, FalsePoke ','red');            
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+.5);
            SetParam(me,'RightFalse',GetParam(me,'RightFalse')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % miss
        elseif sum(prod(double(repmat(Event(i,1:2),size(rMiss,1),1)==rMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            Port_Side(CountedTrial)=1;
            CountedTrial=CountedTrial+1;
            message(me,'Missed reward');
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(lMiss,1),1)==lMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            Port_Side(CountedTrial)=1;
            CountedTrial=CountedTrial+1;
            message(me,'Missed reward');            
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bMiss,1),1)==bMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            Port_Side(CountedTrial)=3;
            CountedTrial=CountedTrial+1;
            message(me,'Missed reward');
            SetParam(me,'RightMiss',GetParam(me,'RightMiss')+.5);
            SetParam(me,'LeftMiss',GetParam(me,'LeftMiss')+.5);            
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
    end
end
SetParam(me,'CountedTrial',CountedTrial-1);
SetParam(me,'Port_Side',Port_Side); 
SetParam(me,'Result',Result);
SetParam(me,'nTonePoke',nTonePoke);
SetParam(me,'Trial_Events','value',Trial_Events);
Setparam('rpbox','event','user',[]);    %clearing events so it won't get counted twice
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function update_plot
global exper

fig = findobj('tag',me,'type','figure');
figure(fig);
h = findobj(fig,'tag','plot_schedule');
if ~isempty(h)
    if length(h)==1
        axes(h);cla; % axis auto;
        set(h,'pos',[0.15 0.35 0.8 0.27]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));cla;% axis auto;
        set(h(1),'pos',[0.15 0.35 0.8 0.27]);
    end
else
    h = axes('tag','plot_schedule','pos',[0.15 0.35 0.8 0.27]);
end
ToneSchedule=GetParam(me,'ToneSchedule');
Schedule=GetParam(me,'Schedule');
Result=GetParam(me,'Result');
CountedTrial = GetParam(me,'CountedTrial');
MaxTrial = GetParam(me,'MaxTrial');
Port_Side=GetParam(me,'Port_Side'); 
plot(CountedTrial+1:MaxTrial,Schedule(CountedTrial+1:MaxTrial),'c.'); hold on

hit_small_reward=find(Result==1.1);
if hit_small_reward
    plot(hit_small_reward,Schedule(hit_small_reward),'b.');
end
hit_small_2xreward=find(Result==1.12);
if hit_small_2xreward
    plot(hit_small_2xreward,Schedule(hit_small_2xreward),'bo');
    plot(hit_small_2xreward,Schedule(hit_small_2xreward),'b.');
end
hit_big_reward=find(Result==1.2);
if hit_big_reward
    plot(hit_big_reward,Schedule(hit_big_reward),'b.');
    plot(hit_big_reward,Schedule(hit_big_reward),'b+');    
end
hit_big_2xreward=find(Result==1.22);
if hit_big_2xreward
    plot(hit_big_2xreward,Schedule(hit_big_2xreward),'bo');
    plot(hit_big_2xreward,Schedule(hit_big_2xreward),'b.');
    plot(hit_big_2xreward,Schedule(hit_big_2xreward),'b+');    
end
right_Hit_trials  =find(Port_Side(1:CountedTrial)==1 & ismember(Result(1:CountedTrial),[1.1 1.2]));
right_2xHit_trials=find(Port_Side(1:CountedTrial)==1 & ismember(Result(1:CountedTrial),[1.12 1.22]));
SetParam(me,'rightH2OReward',length(right_Hit_trials)+length(right_2xHit_trials)*2);
left_Hit_trials  =find(Port_Side(1:CountedTrial)==2 & ismember(Result(1:CountedTrial),[1.1 1.2]));
left_2xHit_trials=find(Port_Side(1:CountedTrial)==2 & ismember(Result(1:CountedTrial),[1.12 1.22]));
SetParam(me,'leftH2OReward',length(left_Hit_trials)+length(left_2xHit_trials)*2);

false_small_reward=find(Result==2.1);
if false_small_reward
    plot(false_small_reward,Schedule(false_small_reward),'r.');
end
false_big_reward=find(Result==2.2);
if false_big_reward
    plot(false_big_reward,Schedule(false_big_reward),'r.');
    plot(false_big_reward,Schedule(false_big_reward),'r+');    
end
miss=find(Result==3);
if miss
    plot(miss,Schedule(miss),'bs');
end
abort=find(Result==4);
if abort
    plot(abort,Schedule(abort),'g.');
end
plot(CountedTrial+1,Schedule(CountedTrial+1),'ro');
Str=GetParam(me,'Stim_Disp','user');
SetParam(me,'Stim_Disp',Str{ToneSchedule(CountedTrial+1)});
ax = axis;
tone_list=GetParam(me,'Tone_List');
tone_list_n=GetParam(me,'Tone_List','user');
cum_tone_list_n=cumsum(tone_list_n);
for i=1:2
    if cum_tone_list_n(i)*(cum_tone_list_n(i+1)-cum_tone_list_n(i))
        devide =cum_tone_list_n(i)+.5;
        plot([0 ax(2)],[devide devide],':k');
    end
end
hold off;
PlotAxes_Back   =GetParam(me,'PlotAxes_Back');
PlotAxes_Forward=GetParam(me,'PlotAxes_Forward');
axis([min(max(ceil((CountedTrial-90-PlotAxes_Back)/50)*50,0),max((MaxTrial-100-PlotAxes_Back),0)) ...
        min(max(ceil((CountedTrial+10+PlotAxes_Forward)/50)*50,100),MaxTrial) ax(3)-.3 max(Schedule)+1]);
xlabel('Counted Trial');
ylabel_str={'Right <==','Both',' ==> Left'};

ylabel([[ylabel_str{find(tone_list_n)}] sprintf('\n') 'Tone/Odor Chan']);
Ratio=GetParam(me,'ToneRatio');
YTickLabel=[];
for i=1:length(tone_list)
    YTickLabel{i}=sprintf('%d(%2.0f%%)',tone_list(i),Ratio(tone_list(i))*100 );
end
set(h,'YTick', [1:length(tone_list)],'YTickLabel',YTickLabel);
set(h,'tag','plot_schedule');

%%%%%%%%%%%%%%%%% plot performance %%%%%%%%%%%%%%%%
h = findobj(fig,'tag','plot_performance');
if ~isempty(h)
    if length(h)==1
        axes(h);
        set(h,'pos',[0.10 0.71 0.4 0.25]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));
        set(h(1),'pos',[0.10 0.71 0.4 0.25]);
    end
else
    h = axes('tag','plot_performance','pos',[0.10 0.71 0.4 0.25]);    
end

Valid_Performance=[];
if CountedTrial
    Performance=zeros(size(tone_list));
    Valid_Performance=Performance;
    Valid_small_reward_Performance=Performance;
    Valid_big_reward_Performance=Performance;
    Miss_Performance=Performance;
    False_Performance=Performance;
    Abort_Performance=Performance;
    n_Hit=Performance;
    n_hit_all_small_reward=Performance;
    n_hit_all_big_reward=Performance;
    n_Fls=Performance;
    n_Mis=Performance;
    n_Abt=Performance;
    n_trial=Performance;
    for i=1:length(tone_list)
        trial_idx=find(Schedule(1:CountedTrial)==i);
        n_trial(i)=length(trial_idx);
        n_Hit(i)=size(find(floor(Result(trial_idx))==1),2);
        n_hit_all_small_reward(i)=size(find(ismember(Result(trial_idx),[1.1 1.12])),2);
        n_hit_all_big_reward(i)  =size(find(ismember(Result(trial_idx),[1.2 1.22])),2);
        n_Fls(i)=size(find(floor(Result(trial_idx))==2),2);
        n_Mis(i)=size(find(Result(trial_idx)==3),2);        
        n_Abt(i)=size(find(Result(trial_idx)==4),2);
        Performance(i)=n_Hit(i)/n_trial(i);
        Valid_Performance(i)=n_Hit(i)/ (n_trial(i)-n_Abt(i));
        Valid_small_reward_Performance(i)=n_hit_all_small_reward(i)/ (n_trial(i)-n_Abt(i));
        Valid_big_reward_Performance(i)=n_hit_all_big_reward(i)/ (n_trial(i)-n_Abt(i));
        False_Performance(i)=n_Fls(i)/ n_trial(i);
        Miss_Performance(i)=n_Mis(i)/ n_trial(i);
        Abort_Performance(i)=n_Abt(i)/ n_trial(i);
    end
    x=1:length(tone_list);
    plot(x,Performance,'b*',x,Valid_Performance,'c.-',x,Valid_small_reward_Performance,'c+',x,Valid_big_reward_Performance,'co',x,Miss_Performance,'bs',x,Abort_Performance,'g.',x,False_Performance,'r.');
end

axis([0.5 sum(tone_list_n)+.5 0 1]);
set(h,'XTick',[1:1:sum(tone_list_n)],'XTickLabel',tone_list);
xlabel([ sprintf('%6.2g',Valid_Performance)  sprintf('\n') 'Tone / Odro Ch.']);
ylabel(['Performance' sprintf('\n') 'Fraction correct']);
set(h,'tag','plot_performance');

% %%%%%%%%%%%%%%%%% plot joint performance %%%%%%%%%%%%%%%%
h = findobj(fig,'tag','plot_jnt_performance');
if ~isempty(h)
    if length(h)==1
        axes(h);
        set(h,'pos',[0.6 0.71 0.35 0.25]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));
        set(h(1),'pos',[0.6 0.71 0.35 0.25]);
    end
else
    h = axes('tag','plot_jnt_performance','pos',[0.6 0.71 0.35 0.25]);
end
plot_performance=[];
if CountedTrial
    JntGrp=Getparam(me,'JntGroup');
    nGrpLst=length(JntGrp);
    for i=1:nGrpLst
        JntPerformance=mean(reshape(Valid_Performance(JntGrp{i}),size(JntGrp{i})),1);
        plot_performance=[plot_performance , JntPerformance];
    end
    plot(plot_performance,'-*');
    axis([0.5 size(plot_performance,2)+.5 0.4 1]);
end


set(h,'XTick',[1:length(plot_performance)],'XTickLabel',GetParam(me,'JntGrpXTitle'));
xlabel([ sprintf('%6.2g',plot_performance)  sprintf('\n') 'Tone / Odro Ch.']);
ylabel(['Performance' sprintf('\n') 'Fraction correct']);
set(h,'tag','plot_jnt_performance');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function change_schedule(varargin)
a=clock;
rand('state', ceil(a(end)));

CountedTrial   = GetParam(me,'CountedTrial')+getparam('rpbox','run');
Schedule       = GetParam(me,'Schedule');
ToneSchedule   = GetParam(me,'ToneSchedule');
Port_Side      = GetParam(me,'Port_Side');
ToneFreq       = GetParam(me,'ToneFreq');
ToneDur        = GetParam(me,'ToneDur');
ToneSPL        = GetParam(me,'ToneSPL');
Freq_List      = GetParam(me,'ToneFreq','user');
Dur_List       = GetParam(me,'ToneDur','user');
SPL_List       = GetParam(me,'ToneSPL','user');
LeftGoSigSource = GetParam(me,'LeftGoSigSource');
RightGoSigSource= GetParam(me,'RightGoSigSource');

Port=GetParam(me,'WaterPort');
Ratio=GetParam(me,'ToneRatio');

MaxTrial = GetParam(me,'MaxTrial');

tone_list=GetParam(me,'Tone_list');
Cum_Ratio   =[0 cumsum(Ratio(tone_list(1:end)))/sum(Ratio)];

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
    Port_Side(i)=Port(tone_list(chan));
    if last_port_side==Port_Side(i)
        same_side_cont=same_side_cont+1;
    else
        same_side_cont=0;
    end
    
    while same_side_cont > same_side_limit
        random_num = rand;
        for j = 1:length(Ratio)
            if Cum_Ratio(j) <= random_num && random_num < Cum_Ratio(j+1) 
                chan=j;
            end
        end
        Port_Side(i)=Port(tone_list(chan));
        if last_port_side==Port_Side(i)
            same_side_cont=same_side_cont+1;
        else
            same_side_cont=0;
        end
        if same_side_cont > MaxTrial
            message(me,'SameSideLimit changed','error');
            SetParam(me,'SameSideLimit',inf);
            same_side_limit=inf;
        end
    end
    Schedule(i)=chan;
    ToneSchedule(i)=tone_list(chan);
    ToneFreq(i)=Freq_List(tone_list(chan));
    ToneDur(i) =Dur_List(tone_list(chan));
    ToneSPL(i) =SPL_List(tone_list(chan));
    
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
        ToneAttenuation_adj_left = ToneAttenuation(tn) - ppval(PP_left, log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_left = ToneAttenuation_adj_left .* (ToneAttenuation_adj_left > 0);
    end
    if isempty(PP_right) | Freq(tn)== -1
        ToneAttenuation_adj_right = ToneAttenuation(tn);        
    else
        ToneAttenuation_adj_right= ToneAttenuation(tn) - ppval(PP_right, log10(Freq(tn)));
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_right = ToneAttenuation_adj_right .* (ToneAttenuation_adj_right > 0);
    end
    vp_sound_left = 1 * MakeBeep(RPFs, ToneAttenuation_adj_left ,Freq(tn), Dur(tn),3);
    vp_sound_right= 1 * MakeBeep(RPFs, ToneAttenuation_adj_right,Freq(tn), Dur(tn),3);    
    vp_sound{tn} = [vp_sound_left;vp_sound_right];
end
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
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];