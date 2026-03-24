function out = Tone_Odor_4AFC_5port(varargin)

global exper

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
        
        D=1;    %Down
        U=2;    %Up
        L=1;
        R=2;
        B=3;    %Both

        
        Blnk = 0;
        ThreeWayV=2^10;
        Ch_A= 2^12;
        Ch_B= 2^14;
        Ch_C= 2^16;
        Ch_D= 2^18;
        FC  =[5000 5612 6300 6674   7071 7278 7492 7712 7937 8170 8410 8655 8909 9170  9439  9716 10000  10595 11225 12599 14142 15874 17818 0 NaN NaN];   % frequency of choice, Hz
%         FC  =[4719 5297 5946 6300   6674 6870 7071 7278 7492 7712 7937 8170 8410 8655  8909  9170  9439  10000 10595 11892 13348 14983 16818 0 NaN NaN];   % frequency of choice, Hz
%               4858 5452 6121 6485   6870 7071 7278 7492 7712 7937 8170 8410 8655 8909  9170  9439  9716  10293 10905 12240 13739 15422 17311 NaN NaN;
%               5000 5612 6300 6674   7071 7278 7492 7712 7937 8170 8410 8655 8909 9170  9439  9716 10000  10595 11225 12599 14142 15874 17818 NaN NaN;
%               5147 5776 6485 6870   7278 7492 7712 7937 8170 8410 8655 8909 9170 9439  9716 10000 10293  10905 11554 12968 14556 16339 18340 NaN NaN;
%               5297 5946 6674 7071   7492 7712 7937 8170 8410 8655 8909 9170 9439 9716 10000 10293 10595  11225 11892 13348 14983 16818 18878 NaN NaN;];   % frequency of choice, Hz
        FL ={'5k','5.6k','6.3k','6.7k','7k','7.3k','7.5k','7.7k','7.9k','8.2k','8.4k','8.7k','8.9k','9.2k','9.4k','9.7k','10k','10.6k','11k','12.6k','14.1k','15.8k','17.8k','silence','Wav file','Wav file'};  % list of frequency of choice
        dc=2;
        uc=22;
        df=FC(dc);
        uf=FC(uc);
        dl=FL{dc};
        ul=FL{uc};
        Port_h=[  B      R     L      L     R      B     B       B     B      B     B      R     L       L     R       B ];
        Port_v=[  D      D     D      D     D      D     D       D     U      U     U      U     U       U     U       U ];
        OdorCh=[Blnk  Ch_C   Ch_D  Ch_C   Ch_D   Ch_B   Ch_B  Ch_B   Ch_A   Ch_A  Ch_A   Ch_D   Ch_C   Ch_D   Ch_C   Blnk];
        HLight=[ 0       0     0      0     0      1     1       1     1      1     1      0      0      0      0      0 ];
        Ratio={[ 0       0     0      0     0     50     0       0     0      0    50      0      0      0      0      0 ],...
               [ 0       0     0      0     0      0     0       0     0      0   100      0      0      0      0      0 ],...
               [ 0       0     0      0     0    100     0       0     0      0     0      0      0      0      0      0 ],...
               [50       0     0      0     0      0     0       0     0      0     0      0      0      0      0     50 ],...
               [ 0       0     0      0     0      0     0       0     0      0     0      0      0      0      0    100 ],...
               [100      0     0      0     0      0     0       0     0      0     0      0      0      0      0      0 ],...
               [20       0     0      0     0     12    13       5     5     13    12      0      0      0      0     20 ],...
               [ 0       0     0      0     0      0    25      25    25     25     0      0      0      0      0      0 ],...
               [ 0       0     0      0     0      0     0       0    50     50     0      0      0      0      0      0 ],...
               [ 0       0     0      0     0      0    50      50     0      0     0      0      0      0      0      0 ],...
               [30       0     0      0     0     20     0       0     0      0    20      0      0      0      0     30 ],...
               [25       0     0      0     0     25     0       0     0      0    25      0      0      0      0     25 ],...
               [ 0      25    25     25    25      0     0       0     0      0     0     25     25     25     25      0 ],...
               [16      10    10      7     7      0     0       0     0      0     0      7      7     10     10     16 ],...
               [20      15    15      0     0      0     0       0     0      0     0      0      0     15     15     20 ],...
               [ 0       0     0      0     0     20    15      15    15     15    20      0      0      0      0      0 ]};
        Freq  =[df      df    df     df    df   2345    uf      df    uf     df  2345     uf     uf     uf     uf     uf ];  %Hz
        Dur   =[400    400   400    400   400    400   400     400   400    400   400    400    400    400    400    400 ];  %msec
        SPL   =[ 60     60    60     60    60   -100    60      60    60     60  -100     60     60     60     60     60 ];  %Max=PPdB SPL
        Str   ={[dl ' 60dB 400ms'],['Odor C<' dl ' 400ms'],['Odor D<' dl ' 400ms' ],['Odor C =' dl ' 400ms'],['Odor D=' dl ' 400ms' ],'Odor B 400ms',['Odor B >' ul ' 400ms'],['Odor B =' dl ' 400ms'],...
            ['Odor A =' ul ' 400ms'],['Odor A >' dl ' 400ms'],'Odor A 400ms',['Odor D=' ul ' 400ms'],['Odor C =' ul ' 400ms'],['Odor D<' ul ' 400ms'],['Odor C<' ul ' 400ms'],[ul ' 60dB 400ms']};
        Ratio_Str ={'Olfactory','Odor A','Odor B','Auditory',[ul 'Hz tone'],[dl 'Hz tone'],'AvBv[ ] w/tone','A or B w/tone','odor A w/tone','odor B w/tone','odor/tone=2:3','odor/tone=1:1','Auditory w/odor','Aud w/(_/C/D)','Aud>(_/C/D)','AvB w/(_/tone)'}; 

%         Freq=fliplr(Freq);
%         Str=fliplr(Str);
%         TmOut=fliplr(TmOut);

        JntGrp={[ 1  6  7  9  5;   % For ploting joint performance in the same column, ie, mean of tone 1 and 16 is ploted in a group. 
                 16 11  8 10 12],...
                [ 1 16 6 11]' };    % Additional group lists can be added in the cell array.
        JntGrpXTitle={'aud' 'olf' 'BwTn' 'AwTn' 'A-dis' 'A/Oavg'};
        ScriptList={'none','sound U<-->D','sound D<-->U','Odor A<-->B','Odor B<-->A','Odor<-->sound','Sound<-->Odor','Aud<->AvB w/tone','MSA symmetric 1','MSA symmetric 2','full MSA symmetric','increase VPD','Dynamic VPD','L<-->R'};
         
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
        InitParam(me,'UpAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'UpAbort','label','Up Abort');
        InitParam(me,'DownAbort','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'DownAbort','label','Down Abort');
        InitParam(me,'manualSPL','ui','edit','value',0,'pref',1,'pos',[h+hs*4.4 n*vs hs*.3 vs]); 
        SetParamUI(me,'manualSPL','label','add. SPL adjust (-dB)');
        set(findobj('user',GetParamUI(me,'manualSPL'),'style','text'),'pos',[h+hs*4.7+10 n*vs hs*1.2 vs])
        InitParam(me,'r2WaterValveDur','ui','edit','value',.12,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'r2WaterValveDur','label','R2_wVDur');
        InitParam(me,'WN_for_Odor','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.17 n*vs hs*1.1 vs]);
        SetParamUI(me,'WN_for_Odor','label','','string','play wn for Odor'); 
        InitParam(me,'AbortWN_for_FP','ui','checkbox','value',1,'pref',0,'pos',[h+hs*8.21 n*vs hs*1.1 vs]);
        SetParamUI(me,'AbortWN_for_FP','label','','string','abrtWN for error');
        InitParam(me,'Tn_for_VP','ui','checkbox','value',0,'pref',0,'pos',[h+hs*9.21 n*vs hs*1.1 vs]);
        SetParamUI(me,'Tn_for_VP','label','','string','play tone for VP');

        n=n+1;
        InitParam(me,'FirstTonePokeDur','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'FirstTonePokeDur','label','TnPokeDur (ms)');
        InitParam(me,'UpFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'UpFalse','label','Up False');
        InitParam(me,'DownFalse','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'DownFalse','label','Down False');
        InitParam(me,'FuzzySPL','ui','popupmenu','list',[0 3 5 7],'value',1,'user',1,'pref',0,'pos',[h+hs*4.4 n*vs hs*.35 vs]);
        SetParamUI(me,'FuzzySPL','label','FuzzySPL (+ - dB)','enable','on');
        set(findobj('user',GetParamUI(me,'FuzzySPL'),'style','text'),'pos',[h+hs*4.75+10 n*vs hs*.9 vs])
        InitParam(me,'l2WaterValveDur','ui','edit','value',.12,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'l2WaterValveDur','label','L2_wVDur');
        InitParam(me,'WN_Level','ui','popupmenu','list',WN_Str,'value',4,'user',4,'pos',[h+hs*7.17 n*vs hs*.75 vs]);
        SetParamUI(me,'WN_Level','label','WhiteNoise_L');
        InitParam(me,'VP_Signal','ui','popupmenu','list',VPS_Str,'value',1,'user',1,'pos',[h+hs*8.81 n*vs hs*.8 vs]);
        SetParamUI(me,'VP_Signal','label','VP_Signal');

        
        n=n+1;
        InitParam(me,'CountedTrial','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'CountedTrial','label','Counted Trial');
        InitParam(me,'UpMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'UpMiss','label','Up Miss');
        InitParam(me,'DownMiss','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'DownMiss','label','Down Miss');

        InitParam(me,'r1WaterValveDur','ui','edit','value',.12,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'r1WaterValveDur','label','R1_wVDur');
        InitParam(me,'Abort_Signal','ui','popupmenu','list',{'silence' '200ms -30dB' '200ms -40dB' },'value',2,'user',[0 200,200 30,200 40;],'pos',[h+hs*7.17 n*vs hs*.75 vs]);
        SetParamUI(me,'Abort_Signal','label','Abort_signl(wn)');
        InitParam(me,'VP_Odor','ui','popupmenu','list',{'no odor' 'odor C/D' },'value',1,'user',[ThreeWayV+Ch_C ThreeWayV+Ch_D],'pos',[h+hs*8.81 n*vs hs*.8 vs]);
        SetParamUI(me,'VP_Odor','label','VP_Odor');
        
        n=n+1; 
        InitParam(me,'TotalScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'TotalScore','label','Total Score');
        InitParam(me,'UpHit','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'UpHit','label','Up Hit');
        InitParam(me,'DownHit','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'DownHit','label','Down Hit');
        InitParam(me,'upH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*4.4 n*vs hs*.3 vs]); 
        SetParamUI(me,'upH2OReward','label','uH2O'); 
        InitParam(me,'downH2OReward','ui','disp','value',0,'pref',0,'pos',[h+hs*5.1 n*vs hs*.3 vs]); 
        SetParamUI(me,'downH2OReward','label','dH2O'); 
        InitParam(me,'l1WaterValveDur','ui','edit','value',.12,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'l1WaterValveDur','label','L1_wVDur');
        InitParam(me,'DelaySchedule','ui','disp','value',0,'pref',0,'user',[],'pos',[h+hs*7.17 n*vs hs*.75 vs]); 
        SetParamUI(me,'DelaySchedule','label','Delay (ms)');
        InitParam(me,'VP_LED','ui','popupmenu','list',{'no LED' 'Correct port' 'Correct side'},'value',1,'user',[0 2^2+2^3 2^2+2^4],'pos',[h+hs*8.81 n*vs hs*.8 vs]);
        SetParamUI(me,'VP_LED','label','VP_LED');

        n=n+1;
        InitParam(me,'ValidScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'ValidScore','label','Valid Score');
        InitParam(me,'UpScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'UpScore','label','Up Score');
        InitParam(me,'DownScore','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'DownScore','label','Down Score');
        InitParam(me,'RecentHistory','ui','edit','value',20,'pos',[h+hs*4.4 n*vs hs*.7 vs]); 
        SetParamUI(me,'RecentHistory','label','Recent History'); 
        InitParam(me,'ITI','ui','edit','value',1,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'ITI','label','ITI (sec)');        
        InitParam(me,'maxRndDelay','ui','edit','value',150,'pos',[h+hs*7.17 n*vs hs*.75 vs]); 
        SetParamUI(me,'maxRndDelay','label','maxRndDelay','enable','on');
        InitParam(me,'PokeOut_LEDStayOn','ui','checkbox','value',0,'pref',0,'pos',[h+hs*8.8 n*vs hs*1.2 vs]);
        SetParamUI(me,'PokeOut_LEDStayOn','label','','string','PkOut LED stay on');
        
        n=n+1;
        InitParam(me,'RecentScore','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.85 vs]); 
        SetParamUI(me,'RecentScore','label','Recent Score =>');
        InitParam(me,'rUpScore','ui','disp','value',0,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]); 
        SetParamUI(me,'rUpScore','label','rUpScore');
        InitParam(me,'rDownScore','ui','disp','value',0,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]); 
        SetParamUI(me,'rDownScore','label','rDownScore');
        InitParam(me,'DirectDelivery','ui','edit','value',0,'pos',[h+hs*4.4 n*vs hs*.7 vs]); 
        SetParamUI(me,'DirectDelivery','label','Direct Delivery');
        InitParam(me,'BlockLength','ui','edit','value',50,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'BlockLength','label','Block Lgth');
        InitParam(me,'minRndDelay','ui','edit','value',50,'pos',[h+hs*7.17 n*vs hs*.75 vs]); 
        SetParamUI(me,'minRndDelay','label','minRndDelay','enable','on');
        InitParam(me,'VPDSchedule','ui','disp','value',100,'pref',0,'user',[],'pos',[h+hs*8.81 n*vs hs*.8 vs]);
        SetParamUI(me,'VPDSchedule','label','VPDur (ms)');
        
        n=n+1;
        InitParam(me,'Script','ui','popupmenu','list',ScriptList,'value',1,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'Script','label','add. Script');
        InitParam(me,'UpGoSigSource','ui','popupmenu','list',{'left','right','either'},'value',3,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'UpGoSigSource','label','VP_go cue');
        InitParam(me,'DownGoSigSource','ui','popupmenu','list',{'left','right','either'},'value',3,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]);
        SetParamUI(me,'DownGoSigSource','label','VP_go cue');
        InitParam(me,'SameSideLimit','ui','edit','value',4,'pos',[h+hs*4.4 n*vs hs*.7 vs]); 
        SetParamUI(me,'SameSideLimit','label','SameSideLimit');
        InitParam(me,'TimeOut','ui','edit','value',6,'range',[.5 inf],'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'TimeOut','label','TimeOut');        
        InitParam(me,'RewardDelayFactor','ui','edit','value',2,'range',[1 inf],'pos',[h+hs*7.17 n*vs hs*.75 vs]);
        SetParamUI(me,'RewardDelayFactor','label','RwrdDlyFactor');
        InitParam(me,'maxValidPokeDur','ui','edit','value',600,'pos',[h+hs*8.81 n*vs hs*.8 vs]);
        SetParamUI(me,'maxValidPokeDur','label','maxVPDur');
        
        n=n+1;
        InitParam(me,'ToneSet','ui','popupmenu','list',Ratio_Str,'value',4,'user',4,'pref',0,'pos',[h n*vs hs*.85 vs]);
        SetParamUI(me,'ToneSet','label','Tn Ratio Setting');
        InitParam(me,'UpToneFreq','ui','popupmenu','list',FL,'value',uc,'user',FC,'pref',0,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'UpToneFreq','label','Up Freq');
        InitParam(me,'DownToneFreq','ui','popupmenu','list',FL,'value',dc,'user',FC,'pref',0,'pos',[h+hs*3 n*vs hs*.65 vs]);
        SetParamUI(me,'DownToneFreq','label','Down Freq');
        InitParam(me,'ShiftToneFreq','ui','popupmenu','list',{'-1/12' '-0.5/12' '0' '0.5/12' '1/12' },'value',3,'user',3,'user_list',[-1 -.5 0 .5 1],'pref',1,'pos',[h+hs*4.4 n*vs hs*.7 vs]);
        SetParamUI(me,'ShiftToneFreq','label','Octv freq shift','enable','on');
        InitParam(me,'WaterAvailDur','ui','edit','value',3,'pos',[h+hs*5.95 n*vs hs*.55 vs]);
        SetParamUI(me,'WaterAvailDur','label','WtrAvailDur');
        InitParam(me,'Odor_Tone_SOA','ui','edit','value',50,'pos',[h+hs*7.17 n*vs hs*.75 vs]);
        SetParamUI(me,'Odor_Tone_SOA','label','Odor_Tn_SOA');
        InitParam(me,'minValidPokeDur','ui','edit','value',100,'pos',[h+hs*8.81 n*vs hs*.8 vs]);
        SetParamUI(me,'minValidPokeDur','label','minVPDur');

        n=n+1;
%         InitParam(me,'GracePokeOutTime','ui','edit','value',0.05,'user',0.05,'pos',[h n*vs hs*.85 vs]);
%         SetParamUI(me,'GracePokeOutTime','label','cPO_allowed (s)');
        InitParam(me,'AudRewardStepTime','ui','edit','value',.2,'pos',[h+hs*1.8 n*vs hs*.55 vs]);
        SetParamUI(me,'AudRewardStepTime','label','Aud_2xH2O');
        InitParam(me,'OlfRewardStepTime','ui','edit','value',.55,'pos',[h+hs*3 n*vs hs*.65 vs]);
        SetParamUI(me,'OlfRewardStepTime','label','Olf_2xH20');
        InitParam(me,'RewardStepTime','ui','edit','value',.2,'pos',[h+hs*4.4 n*vs hs*.7 vs]);
        SetParamUI(me,'RewardStepTime','label','tm4_2xH20');
        InitParam(me,'allow_PO_after_tn','ui','checkbox','value',0,'pref',0,'pos',[h+hs*5.95 n*vs hs*1.2 vs]);
        SetParamUI(me,'allow_PO_after_tn','label','','string','allow PO after tone'); 
        InitParam(me,'DelayTone','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.17 n*vs hs*1 vs]);
        SetParamUI(me,'DelayTone','label','','string','Delay Tone'); 
        InitParam(me,'DelayOdor','ui','checkbox','value',1,'pref',0,'pos',[h+hs*7.9 n*vs hs*1 vs]);
        SetParamUI(me,'DelayOdor','label','','string','Delay Odor');
        InitParam(me,'UseMinVPD','ui','checkbox','value',1,'pref',0,'pos',[h+hs*8.65 n*vs hs*.8 vs]);
        SetParamUI(me,'UseMinVPD','label','','string','Use minVPD');
        InitParam(me,'TimeOutLED','ui','checkbox','value',1,'pref',0,'pos',[h+hs*9.45 n*vs hs*.8 vs]);
        SetParamUI(me,'TimeOutLED','label','','string','TimeOutLED');
        
        n=n+1.1;
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h n*vs hs*2.3 vs]);
        InitParam(me,'Miss_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2.5 n*vs hs*.425 vs]);
        SetParamUI(me,'Miss_Correction','label','','string','miss'); 
        InitParam(me,'False_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*2.925 n*vs hs*.45 vs]);
        SetParamUI(me,'False_Correction','label','','string','false'); 
        InitParam(me,'Abort_Correction','ui','radiobutton','value',1,'pref',0,'pos',[h+hs*3.375 n*vs hs*1.4 vs]);
        SetParamUI(me,'Abort_Correction','label','','string','abort Correction in next'); 
        InitParam(me,'CorrectionTrial','ui','edit','value',2,'pref',0,'range',[1 10],'pos',[h+hs*4.7 n*vs hs*.25 vs]);
        SetParamUI(me,'CorrectionTrial','label','trials');
        InitParam(me,'ChangeSchedule','ui','pushbutton','value',0,'pref',0,'pos',[h+hs*5.4 n*vs hs*.75 vs]);
        SetParamUI(me,'ChangeSchedule','label','','string','New Schedule'); 
        InitParam(me,'AdaptiveTimeOut','ui','checkbox','value',1,'pref',0,'pos',[h+hs*6.6 n*vs hs*1.2 vs]);
        SetParamUI(me,'AdaptiveTimeOut','label','','string','Adaptive TimeOut'); 
        InitParam(me,'useMinRndDelay','ui','checkbox','value',0,'pref',0,'pos',[h+hs*7.9 n*vs hs*1.2 vs]);
        SetParamUI(me,'useMinRndDelay','label','','string','use minRndDelay'); 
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
        InitParam(me,'WaterPort','value',Port_v,'user',Port_h);
        InitParam(me,'OdorChannel','value',OdorCh);
        InitParam(me,'HouseLight','value',0,'list',HLight);
        InitParam(me,'ToneRatio','ui','disp','pref',1,'pos',[h n*vs hs*.5 vs],'value',Ratio{GetParam(me,'ToneSet')}/sum(Ratio{GetParam(me,'ToneSet')}),'user',Ratio);
        tone_list=[];
        tone_list_n=[];
        for i=[1,3,2]   %Down Port==1, Up Port==2, Both ==3
            tone_list     =[tone_list find(Port_v==i)];
            tone_list_n   =[tone_list_n length(find(Port_v==i))];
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
        InitParam(me,'Schedule','value',BlankSchedule);        
        InitParam(me,'ToneSchedule','value',BlankSchedule);
        SetParam(me,'DelaySchedule','user',BlankSchedule);
        SetParam(me,'VPDSchedule','user',BlankSchedule);
        InitParam(me,'Port_vertical','value',BlankSchedule);
        InitParam(me,'Port_horizontal','value',BlankSchedule);        
        InitParam(me,'Result','value',BlankSchedule);
        InitParam(me,'TonePokeDur','value',BlankSchedule);
        InitParam(me,'nTonePoke','value',BlankSchedule);
        InitParam(me,'JntGroup','value',JntGrp);
        InitParam(me,'JntGrpXTitle','value',JntGrpXTitle);
        
        InitParam(me,'Beep','value',[]);
        beep=UpdateTones(1:length(Freq));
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
        Port_horizontal = GetParam(me,'Port_horizontal');
        pt_h       = Port_horizontal(CountedTrial);         % water Port_horizontal 1:left, 2:right, 3:Both
        rpbox('LoadRPSound',{beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),[vp_sound{GetParam(me,'VP_Signal')}(1,:)*bitget(pt_h,1);...
                                                                        vp_sound{GetParam(me,'VP_Signal')}(2,:)*bitget(pt_h,2)],abort_wn});
        rpbox('send_matrix', [0 0  0 0  0 0  0 0  0 0  0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix);
        
        set(fig,'pos',[140 100 hs*10.3 (n+27)*vs],'visible','on');
        update_plot;
        
    case 'trialend'

    case 'load'
        LoadParams(me);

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
        SetParam(me,'Port_vertical','value',BlankSchedule);
%         SetParam(me,'Result','value',BlankSchedule);
%         SetParam(me,'Schedule','value',BlankSchedule);
        SetParam(me,'TonePokeDur','value',BlankSchedule);
        SetParam(me,'nTonePoke','value',BlankSchedule);
        SetParam(me,'DelaySchedule','user',BlankSchedule);
        SetParam(me,'VPDSchedule','user',BlankSchedule);
        change_schedule(GetParam(me,'MaxTrial'));
        update_plot;
        rpbox('InitRPSound');
        rpbox('houselightoff');
        rpbox('send_matrix', [0 0 0 0 0 0 0 180 0 0]);
        rpbox('send_matrix',state_transition_matrix);
        beep=GetParam(me,'beep');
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
        Port_horizontal = GetParam(me,'Port_horizontal');
        pt_h       = Port_horizontal(CountedTrial);         % water Port_horizontal 1:left, 2:right, 3:Both
        rpbox('LoadRPSound',{beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),[vp_sound{GetParam(me,'VP_Signal')}(1,:)*bitget(pt_h,1);...
                                                                        vp_sound{GetParam(me,'VP_Signal')}(2,:)*bitget(pt_h,2)],abort_wn});
        Message('control','');

    case {'l1watervalvedur' 'r1watervalvedur' 'l2watervalvedur' 'r2watervalvedur'}
        rpbox('send_matrix',state_transition_matrix);
        
    case 'toneset'
        setting=GetParam(me,'ToneSet');
        Ratio=GetParam(me,'ToneRatio','user');
        SetParam(me,'ToneRatio','value',Ratio{setting}/sum(Ratio{setting}));
        eval([me '(''changeschedule'');']);
        
    case {'uptonefreq' , 'downtonefreq'}
        RPFs = get_generic('sampling_rate');
        FC  =GetParam(me,'UpToneFreq','user');
        FL  =GetParam(me,'UpToneFreq','list');
        Dur        =GetParam(me,'ToneDur','user');
        Dur_default=GetParam(me,'ToneDur','default');
        SPL        =GetParam(me,'ToneSPL','user');
        SPL_default=GetParam(me,'ToneSPL','default');
        Str        =GetParam(me,'Stim_Disp','user');
        Ratio_Str  =GetParam(me,'ToneSet','list');
        dc=Getparam(me,'DownToneFreq');
        uc=Getparam(me,'upToneFreq');
        df=FC(dc);
        uf=FC(uc);
        Freq  =[df      df    df     df    df   2345    uf      df    uf     df  2345     uf     uf     uf     uf     uf ];  %Hz
        SetParam(me,'ToneFreq','user',Freq);
        switch action
            case 'downtonefreq'
                x=dc;
                x_ind=[1,2,3,4,5,8,10];
                x_odr_str={'','Odor C &','Odor D&','Odor B =','Odor A <','Odor B =','Odor A >'};
                x_ratio_ind=6;
            case 'uptonefreq'
                x=uc;
                x_ind=[7,9,12,13,14,15,16];
                x_odr_str={'Odor B >','Odor A =','Odor B <','Odor A =','Odor C&','Odor D &',''};
                x_ratio_ind=5;                
        end
        if x>=length(FC)-1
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
            
            [nrat,drat]=rat( RPFs / Fs );
            sRPS=resample( s, nrat, drat );
            beep=GetParam(me,'beep');
            Dur(x_ind)=length(sRPS)/RPFs*1000;
            SPL(x_ind)=NaN;
            FL{x}=[filename(1:end-4) ' ' num2str(Dur(x_ind(1))) 'ms'];
            xl=FL{x};
            for i=1:length(x_ind)
                beep{x_ind(i)}=sRPS';
                Str{x_ind(i)} =[ x_odr_str{i} xl];
            end
            SetParam(me,'beep',beep);
            SetParam(me,'ToneDur','user',Dur);
            SetParam(me,'ToneSPL','user',SPL);
            Ratio_Str{x_ratio_ind}=xl;
        elseif x==length(FC)-2	% silence
            Dur(x_ind)=Dur_default(x_ind);
            SPL(x_ind)=-100;
            SetParam(me,'ToneDur','user',Dur);
            SetParam(me,'ToneSPL','user',SPL);
            xl=FL{x};
            Ratio_Str{x_ratio_ind}=xl;
            for i=1:length(x_ind)
                Str{x_ind(i)} =[ x_odr_str{i} xl num2str(Dur(x_ind(i))) 'ms'];
            end
            UpdateTones(x_ind);
        else
            Dur(x_ind)=Dur_default(x_ind);
            SPL(x_ind)=SPL_default(x_ind);
            SetParam(me,'ToneDur','user',Dur);
            SetParam(me,'ToneSPL','user',SPL);
            xl=FL{x};
            Ratio_Str{x_ratio_ind}=[xl ' Hz tone'];
            for i=1:length(x_ind)
                if ismember(x_ind(i),[1 length(Freq)])
                    Str{x_ind(i)} =[ x_odr_str{i} xl ' ' num2str(SPL(x_ind(i))) 'dB ' num2str(Dur(x_ind(i))) 'ms'];
                else
                    Str{x_ind(i)} =[ x_odr_str{i} xl num2str(Dur(x_ind(i))) 'ms'];
                end
            end
            UpdateTones(x_ind);
        end
        SetParam(me,'ToneSet','list',Ratio_Str);
        SetParam(me,'Stim_Disp','user',Str);
        SetParam(me,'UpToneFreq','list',FL,'value',uc);
        SetParam(me,'DownToneFreq','list',FL,'value',dc);
        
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
        if ~getparam('rpbox','run')
            CountedTrial    =GetParam(me,'CountedTrial')+1;
            Port_horizontal = GetParam(me,'Port_horizontal');
            pt_h       = Port_horizontal(CountedTrial);         % water Port_horizontal 1:left, 2:right, 3:Both
            rpbox('LoadRPSound2',{[],[vp_sound{GetParam(me,'VP_Signal')}(1,:)*bitget(pt_h,1);...
                                            vp_sound{GetParam(me,'VP_Signal')}(2,:)*bitget(pt_h,2)]});
        end
                                        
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
        beep=GetParam(me,'beep');
        ToneSchedule=GetParam(me,'ToneSchedule');
        next_tone=ToneSchedule(GetParam(me,'CountedTrial')+1);
        FuzzySPL_list=GetParam(me,'FuzzySPL','list');
        FuzzySPL=FuzzySPL_list(GetParam(me,'FuzzySPL'))*(rand*2-1);
        manualSPL=GetParam(me,'manualSPL');
        SPL_adjust=FuzzySPL-manualSPL;
        rpbox('LoadRPSound',{beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone)});
        
    case {'upgosigsource' 'downgosigsource'}
        eval([me '(''changeschedule'');']);
        
    case {'init_schedule','changeschedule'}
        change_schedule;
        if ~getparam('rpbox','run')
            rpbox('send_matrix',state_transition_matrix);
            beep=GetParam(me,'beep');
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
            Port_horizontal = GetParam(me,'Port_horizontal');
            pt_h       = Port_horizontal(CountedTrial);         % water Port_horizontal 1:left, 2:right, 3:Both
            rpbox('LoadRPSound',{beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),[vp_sound{GetParam(me,'VP_Signal')}(1,:)*bitget(pt_h,1);...
                                                                            vp_sound{GetParam(me,'VP_Signal')}(2,:)*bitget(pt_h,2)]});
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
        
    case 'useminrnddelay'
        SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')]);
        
    case 'update'
        update_event;
    case 'state512'
        update_event;
        CountedTrial    =GetParam(me,'CountedTrial')+1;
        Result          =GetParam(me,'Result');        
        New_Events      =GetParam(me,'Trial_Events','value');
        Trial_Events    =GetParam(me,'Trial_Events','trial');        
        DownHit=GetParam(me,'DownHit');
        UpHit=GetParam(me,'UpHit');
        DownAbort=GetParam(me,'DownAbort');
        UpAbort=GetParam(me,'UpAbort');
        DownMiss=GetParam(me,'DownMiss');
        UpMiss=GetParam(me,'UpMiss');
        DownFalse=GetParam(me,'DownFalse');
        UpFalse=GetParam(me,'UpFalse');
        SetParam(me,'TotalScore',(DownHit+UpHit)/(DownHit+UpHit+DownMiss+UpMiss+DownFalse+UpFalse+DownAbort+UpAbort));
        SetParam(me,'ValidScore',(DownHit+UpHit)/(DownHit+UpHit+DownMiss+UpMiss+DownFalse+UpFalse));
        SetParam(me,'DownScore',DownHit/(DownHit+DownMiss+DownFalse+DownAbort));
        SetParam(me,'UpScore',UpHit/(UpHit+UpMiss+UpFalse+UpAbort));
        SetParam(me,'CountedTrial',CountedTrial);
        SetParam(me,'Trial_Events','trial',[Trial_Events {New_Events} ]);
        SetParam(me,'Trial_Events','value',[]);

        eval([me '(''script'');']);
        Port_vertical       =GetParam(me,'Port_vertical');
        Port_horizontal     =GetParam(me,'Port_horizontal');
        pt_v             =Port_vertical(CountedTrial);         % water Port_vertical 1:Down, 2:Up, 3:Both
        pt_h             =Port_horizontal(CountedTrial);         % water Port_vertical 1:left, 2:Right, 3:Both

        RcntHis=GetParam(me,'RecentHistory');
        rcnt_trial=max(1,CountedTrial-RcntHis):CountedTrial;
        rDownHit   =size(find(floor(Result(rcnt_trial))==1 & Port_vertical(rcnt_trial)==1),2);
        rUpHit    =size(find(floor(Result(rcnt_trial))==1 & Port_vertical(rcnt_trial)==2),2);
        rDownScore =rDownHit/size(find(Port_vertical(rcnt_trial)==1&Result(rcnt_trial)~=4),2);
        rUpScore  =rUpHit/size(find(Port_vertical(rcnt_trial)==2&Result(rcnt_trial)~=4),2);
        SetParam(me,'rDownScore',rDownScore);
        SetParam(me,'rUpScore',rUpScore);
        SetParam(me,'RecentScore',(rDownHit+ rUpHit)/size(find(Result(rcnt_trial)~=4),2));
        SetParam(me,'RecentScore','user',(rDownHit+ rUpHit)/length(rcnt_trial));
        
        ToneSchedule=GetParam(me,'ToneSchedule');
        Schedule=GetParam(me,'Schedule');
        ToneFreq = GetParam(me,'ToneFreq');
        ToneDur  = GetParam(me,'ToneDur');
        ToneSPL  = GetParam(me,'ToneSPL');
        if (ceil((CountedTrial-getparam('rpbox','run'))/GetParam(me,'BlockLength'))*GetParam(me,'BlockLength')-(CountedTrial-1))>=GetParam(me,'CorrectionTrial')
            if (GetParam(me,'False_Correction') && round(Result(CountedTrial))==2)||(GetParam(me,'Miss_Correction') && Result(CountedTrial)==3)
                Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
                Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
                Port_vertical(CountedTrial+Delay_correction)=pt_v;
                Port_horizontal(CountedTrial+Delay_correction)=pt_h;
                ToneFreq(CountedTrial+Delay_correction)=ToneFreq(CountedTrial);
                ToneDur(CountedTrial+Delay_correction) =ToneDur(CountedTrial);
                ToneSPL(CountedTrial+Delay_correction) =ToneSPL(CountedTrial);
                ToneSchedule(CountedTrial+Delay_correction)=ToneSchedule(CountedTrial);
                SetParam(me,'ToneSchedule',ToneSchedule);
                SetParam(me,'Schedule',Schedule);
                SetParam(me,'Port_vertical',Port_vertical);
                SetParam(me,'Port_horizontal',Port_horizontal);
                SetParam(me,'ToneFreq',ToneFreq);
                SetParam(me,'ToneDur',ToneDur);
                SetParam(me,'ToneSPL',ToneSPL);
            elseif (GetParam(me,'Abort_Correction') && Result(CountedTrial)==4)
                DelaySchedule=GetParam(me,'DelaySchedule','user');
                Delay_correction=ceil(rand*GetParam(me,'CorrectionTrial'));
                Schedule(CountedTrial+Delay_correction)=Schedule(CountedTrial);
                Port_vertical(CountedTrial+Delay_correction)=pt_v;
                ToneFreq(CountedTrial+Delay_correction)=ToneFreq(CountedTrial);
                ToneDur(CountedTrial+Delay_correction) =ToneDur(CountedTrial);
                ToneSPL(CountedTrial+Delay_correction) =ToneSPL(CountedTrial);
                ToneSchedule(CountedTrial+Delay_correction)=ToneSchedule(CountedTrial);
                DelaySchedule(CountedTrial+Delay_correction)=DelaySchedule(CountedTrial);
                SetParam(me,'DelaySchedule','user',DelaySchedule);
                SetParam(me,'ToneSchedule',ToneSchedule);
                SetParam(me,'Schedule',Schedule);
                SetParam(me,'Port_vertical',Port_vertical);
                SetParam(me,'ToneFreq',ToneFreq);
                SetParam(me,'ToneDur',ToneDur);
                SetParam(me,'ToneSPL',ToneSPL);
            end
        end
        beep=GetParam(me,'beep');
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
        new_pt_h=Port_horizontal(CountedTrial+1);
        rpbox('LoadRPSound',{beep{next_tone}*10^(SPL_adjust/20)+fresh_wn(next_tone),[vp_sound{GetParam(me,'VP_Signal')}(1,:)*bitget(new_pt_h,1);...
                                                                        vp_sound{GetParam(me,'VP_Signal')}(2,:)*bitget(new_pt_h,2)]});
        update_plot;
        if Getparam(me,'AdaptiveTimeOut') && CountedTrial>20
            performance_index=[-1 .5  .6  .65 .7 .75 .8 .85];
            suggested_timeout=[ 3 3.5  4  4.5  5 5.5  6  7];
            Setparam(me,'TimeOut',suggested_timeout(find(GetParam(me,'ValidScore')>performance_index, 1, 'last' )));
        end
        rpbox('send_matrix',state_transition_matrix);
        
    case 'script'
        CountedTrial = GetParam(me,'CountedTrial')+getparam('rpbox','run')+ (GetParam(me,'CountedTrial')==0)+1;
        block_length=GetParam(me,'BlockLength');
        if GetParam(me,'Script')==2         % sound Up <--> Down
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=5
                SetParam(me,'ToneSet',5);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=6
                SetParam(me,'ToneSet',6);
                eval([me '(''toneset'');']);
            end        
        elseif GetParam(me,'Script')==3     % sound Down <--> Up
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=6
                SetParam(me,'ToneSet',6);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=5
                SetParam(me,'ToneSet',5);
                eval([me '(''toneset'');']);
            end
        elseif GetParam(me,'Script')==4     % Odor A <--> B
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=2
                SetParam(me,'ToneSet',2);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=3
                SetParam(me,'ToneSet',3);
                eval([me '(''toneset'');']);
            end        
        elseif GetParam(me,'Script')==5     % Odor B <--> A
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=3
                SetParam(me,'ToneSet',3);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=2
                SetParam(me,'ToneSet',2);
                eval([me '(''toneset'');']);
            end
        elseif GetParam(me,'Script')==6     % Odor <--> Sound
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=1
                SetParam(me,'ToneSet',1);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                eval([me '(''toneset'');']);
            end
            if  mod(ceil((CountedTrial-getparam('rpbox','run'))/block_length),2) && (GetParam(me,'VP_Odor')~=2 || GetParam(me,'VP_Signal')~=1)
                SetParam(me,'VP_Odor',2);
                SetParam(me,'VP_Signal',1);
                SetParam(me,'RewardStepTime',GetParam(me,'OlfRewardStepTime'));
            elseif ~mod(ceil((CountedTrial-getparam('rpbox','run'))/block_length),2) && (GetParam(me,'VP_Odor')~=1 || GetParam(me,'VP_Signal')~=6)
                SetParam(me,'VP_Odor',1);
                SetParam(me,'VP_Signal',6);
                SetParam(me,'RewardStepTime',GetParam(me,'AudRewardStepTime'));
            end
        elseif GetParam(me,'Script')==7     % Sound <--> Odor
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=1
                SetParam(me,'ToneSet',1);
                eval([me '(''toneset'');']);
            end
            if  mod(ceil((CountedTrial-getparam('rpbox','run'))/block_length),2) && (GetParam(me,'VP_Odor')~=1 || GetParam(me,'VP_Signal')~=6)
                SetParam(me,'VP_Odor',1);
                SetParam(me,'VP_Signal',6);
                SetParam(me,'RewardStepTime',GetParam(me,'AudRewardStepTime'));
            elseif ~mod(ceil((CountedTrial-getparam('rpbox','run'))/block_length),2) && (GetParam(me,'VP_Odor')~=2 || GetParam(me,'VP_Signal')~=1)
                SetParam(me,'VP_Odor',2);
                SetParam(me,'VP_Signal',1);
                SetParam(me,'RewardStepTime',GetParam(me,'OlfRewardStepTime'));
            end
        elseif GetParam(me,'Script')==8 % auditory block <==> olfactory A vs B w/ tone distractor
            if  mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=4
                SetParam(me,'ToneSet',4);
%                 SetParam(me,'useMinRndDelay',1);
                eval([me '(''toneset'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && GetParam(me,'ToneSet')~=8
                SetParam(me,'ToneSet',8);
%                 SetParam(me,'useMinRndDelay',0);
                eval([me '(''toneset'');']);
            end
            if  mod(ceil((CountedTrial-getparam('rpbox','run'))/block_length),2) && (GetParam(me,'VP_Odor')~=1 || GetParam(me,'VP_Signal')~=6)
                SetParam(me,'VP_Odor',1);
                SetParam(me,'VP_Signal',6);
                SetParam(me,'RewardStepTime',GetParam(me,'AudRewardStepTime'));
            elseif ~mod(ceil((CountedTrial-getparam('rpbox','run'))/block_length),2) && (GetParam(me,'VP_Odor')~=2 || GetParam(me,'VP_Signal')~=1)
                SetParam(me,'VP_Odor',2);
                SetParam(me,'VP_Signal',1);
                SetParam(me,'RewardStepTime',GetParam(me,'OlfRewardStepTime'));
            end
        elseif GetParam(me,'Script')==9 % MSA symmetric 1, odor && odor w/ tone <==> auditory && auditory w/ odor
            if  mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=4
                    SetParam(me,'ToneSet',4);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',60);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=14
                    SetParam(me,'ToneSet',14);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',60);
                    eval([me '(''toneset'');']);
                end
            elseif ~mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=1
                    SetParam(me,'ToneSet',1);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=8
                    SetParam(me,'ToneSet',15);
                    SetParam(me,'useMinRndDelay',1);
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
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',80);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=15
                    SetParam(me,'ToneSet',14);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',80);
                    eval([me '(''toneset'');']);
                end
            elseif ~mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=1
                    SetParam(me,'ToneSet',1);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=8
                    SetParam(me,'ToneSet',15);
                    SetParam(me,'useMinRndDelay',1);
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
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',90);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=13
                    SetParam(me,'ToneSet',13);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',90);
                    eval([me '(''toneset'');']);
                end
            elseif ~mod(ceil(CountedTrial/block_length),2)
                if (CountedTrial-(floor((CountedTrial-1)/block_length))*block_length)<11 && GetParam(me,'ToneSet')~=1
                    SetParam(me,'ToneSet',1);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                elseif (CountedTrial-(floor(CountedTrial/block_length))*block_length)>10 && GetParam(me,'ToneSet')~=8
                    SetParam(me,'ToneSet',8);
                    SetParam(me,'useMinRndDelay',1);
                    SetParam(me,'minRndDelay',100);
	%                 SetParam(me,'maxRndDelay',250);
                    SetParam(me,'Odor_Tone_SOA','range',[0,GetParam(me,'minRndDelay')],'value',99);
                    eval([me '(''toneset'');']);
                end
            end
        elseif GetParam(me,'Script')==12 % increase vpd
            if GetParam(me,'RecentScore','user')>0.9
                SetParam(me,'minValidPokeDur',GetParam(me,'minValidPokeDur')+1);
            end
        elseif GetParam(me,'Script')==13 % dynamic vpd
            if GetParam(me,'RecentScore','user')>0.9
                SetParam(me,'minValidPokeDur',GetParam(me,'minValidPokeDur')+1);
            elseif GetParam(me,'RecentScore','user')<0.55
                SetParam(me,'minValidPokeDur',GetParam(me,'minValidPokeDur')-1);
            end
        elseif GetParam(me,'Script')==14 % Left<-->R
            if  mod(ceil(CountedTrial/block_length),2) && ~(GetParam(me,'UpGoSigSource')==1 || GetParam(me,'DownGoSigSource')==1)
                SetParam(me,'UpGoSigSource',1);
                SetParam(me,'DownGoSigSource',1);
                eval([me '(''changeschedule'');']);
            elseif ~mod(ceil(CountedTrial/block_length),2) && ~(GetParam(me,'UpGoSigSource')==2 || GetParam(me,'DownGoSigSource')==2)
                SetParam(me,'UpGoSigSource',2);
                SetParam(me,'DownGoSigSource',2);
                eval([me '(''changeschedule'');']);
            end
        end
        
    case 'restore'
        var=lower(...
            {'LastTonePokeDur'  'UpAbort'  'DownAbort'  'l1WaterValveDur' 'r1WaterValveDur' ...
                'l2WaterValveDur' 'r2WaterValveDur' ...
                'FirstTonePokeDur' 'UpFalse'  'DownFalse'  'minValidPokeDur'	'maxValidPokeDur'...
                'CountedTrial'     'UpMiss'   'DownMiss'   'WaterAvailDur' 'Odor_Tone_SOA'...
                'ValidScore'       'UpHit'    'DownHit'    'DirectDelivery'   'maxRndDelay'...
                'RecentScore'      'rUpScore' 'rDownScore' 'RecentHistory'    'minRndDelay'...
                'TotalScore'       'UpScore'  'DownScore'  'SameSideLimit'    'ToneDelay'});
        for i=1:length(var)
            Setparam(me,var{i},'h',findobj('tag',var{i},'style','edit'));
            Setparam(me,var{i},'value',getparam(me,var{i}));
        end
        
    case 'close'
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=UpdateTones(Tn_index)
RPFs = get_generic('sampling_rate');
beep=GetParam(me,'beep');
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
        % Remove any negative attenuations and replace with zero attenuation.
        ToneAttenuation_adj_right = ToneAttenuation_adj_right .* (ToneAttenuation_adj_right > 0);
    end
    beep_left = 1 * makebeep(RPFs, ToneAttenuation_adj_left ,Freq(tn), Dur(tn),3);
    beep_right= 1 * makebeep(RPFs, ToneAttenuation_adj_right,Freq(tn), Dur(tn),3);    
    beep{tn} = [beep_left;beep_right];
end

SetParam(me,'beep',beep);
out=beep;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=fresh_wn(next_tone)
Dur=GetParam(me,'ToneDur','user');
WN_SPL =GetParam(me,'WN_SPL');
OdorCh =GetParam(me,'OdorChannel');
OdorCh =OdorCh(next_tone);
RPFs = get_generic('sampling_rate');
if OdorCh && ~GetParam(me,'WN_for_Odor')
    wn_mono= 1 * makebeep(RPFs, 400 ,-1, Dur(next_tone),3);
    wn     = [wn_mono;wn_mono];
else
    Attenuation = 70 - WN_SPL(GetParam(me,'wn_level'));
    wn_mono= 1 * makebeep(RPFs, Attenuation ,-1, Dur(next_tone),3);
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
    wn  = 1 * makebeep(RPFs, Atten ,-1, Dur,3);
end
out=wn;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_transition_matrix
% varargin={vpd,wad,pt_v,tnd,tmo}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)

global right1led left1led right1water left1water left2led right2led right2water left2water center1led
TTL1=2^20;
TTL2=2^21;
TTL3=2^22;
r1w=right1water+TTL3;
l1w=left1water+TTL3;
b1w=left1water+right1water+TTL3;
r2w=right2water+TTL3;
l2w=left2water+TTL3;
b2w=left2water+right2water+TTL3;
blLED=left1led+left2led;
brLED=right1led+right2led;
allLED=left1led+left2led+right1led+right2led;
toled=(center1led+allLED)*GetParam(me,'TimeOutLED');

CountedTrial = GetParam(me,'CountedTrial')+1;
dd=(GetParam(me,'DirectDelivery')>CountedTrial)*6;
wad=GetParam(me,'WaterAvailDur');
Port_vertical=GetParam(me,'Port_vertical'); 
pt_v=Port_vertical(CountedTrial);         % water Port_vertical 1:Down, 2:Up, 3:Both
Port_horizontal=GetParam(me,'Port_horizontal'); 
pt_h=Port_horizontal(CountedTrial);         % water Port_horizontal 1:Down, 2:Up, 3:Both
ToneSchedule=GetParam(me,'ToneSchedule');
DelaySchedule=GetParam(me,'DelaySchedule','user');
VPDSchedule=GetParam(me,'VPDSchedule','user');
och=GetParam(me,'OdorChannel');
och=och(ToneSchedule((CountedTrial)));
odr=och + (2^10)*(och~=0);    %2^10 is the 3-way valve
dlo=GetParam(me,'DelayOdor');
dlo=odr*(~dlo);
vpo_ch=GetParam(me,'VP_Odor','user');
lvpo_ch=vpo_ch(1);
rvpo_ch=vpo_ch(2);
vpo=GetParam(me,'VP_Odor')-1;
VP_LED=GetParam(me,'VP_LED');
dlt=GetParam(me,'DelayTone');
tnd=GetParam(me,'ToneDur');
tnd=tnd(CountedTrial)/1000;
iti=GetParam(me,'ITI');
tmo=GetParam(me,'TimeOut');
l1vd=GetParam(me,'l1WaterValveDur');
r1vd=GetParam(me,'r1WaterValveDur');
l2vd=GetParam(me,'l2WaterValveDur');
r2vd=GetParam(me,'r2WaterValveDur');
rst=GetParam(me,'RewardStepTime');
soa=GetParam(me,'Odor_Tone_SOA')/1000;
if soa < 0.003  % soa has to be larger than the sampling reate of RPDevice
    soa=0.003;  % sec
end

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
ovpd=vpd;

ltd=(tnd-vpd);  %leftover tone duration
if  ltd && abs(ltd) < 0.003  % ltd has to be larger than the sampling reate of RPDevice
    ltd=ltd/abs(ltd)*0.003;  % sec
end
vpd=vpd-tnd*(ltd<0);

if DelaySchedule(CountedTrial) && getparam('rpbox','run')
    dly=DelaySchedule(CountedTrial);
else
    if GetParam(me,'useMinRndDelay')
        dly=GetParam(me,'minRndDelay')/1000;
    else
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

RewardDelayFactor=GetParam(me,'RewardDelayFactor');
dly2=max(dly*RewardDelayFactor,0.05); % min reward delay =50ms

vpt=GetParam(me,'Tn_for_VP')*(1);
fpn=GetParam(me,'AbortWN_for_FP')*(3);
dsps=11-9*~((1-dlt)|dlo); %down short poke switch, if delay tone&odor, then doesn't count as short poke
usps=21-9*~((1-dlt)|dlo); %up short poke switch, if delay tone&odor, then doesn't count as short poke
bsps=29-8*~((1-dlt)|dlo); %both short poke switch, if delay tone&odor, then doesn't count as short poke
apo=GetParam(me,'allow_PO_after_tn');
if (pt_v-1)*2+pt_h+dd==1
    vpled=blLED*(VP_LED==3)+left2led*(VP_LED==2);
    vpdio=vpo*lvpo_ch+vpled+TTL2;
    vpled=vpled*GetParam(me,'PokeOut_LEDStayOn');
    apos=[11 6];apos=apos(apo+1);
    tta=(1-dlt)*TTL1;
    ttb=(dlt)*TTL1;
    state_transition_matrix=[ ...                                  % Down Left Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0     2           iti   0       0;      % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1     3           iti   0       0;      % State  1 "ITI-State w/ center poke already in"
        3    2     2    2     2    2     2    2     2    2     2           600   0       0;      % State  2 "Pre-State"
        3  dsps    3    3     3    3     3    3     3    3     4       dly-soa dlo+tta 1-dlt;    % State  3 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
        4   11     4    4     4    4     4    4     4    4    5+(ltd>0)    soa   odr     0;      % State  4 "Center Poke in, before tone on / Start Odor delivery"
        5   11     5    5     5    5     5    5     5    5   6+(ltd==0)*2  tnd odr+ttb  dlt;     % State  5 "tone on (when tnd<vpd)"
        6  apos    6    6     6    6     6    6     6    6    7+(ltd<=0)   vpd [odr dlt]*(ltd>0);% State  6 "tone on (when tnd>vpd)"
        7    7    35    7    36    7    52    7    34    7     8       abs(ltd)  0       0;      % State  7 "pre- Center Poke out"
        9    9    35    8    36    8    52    8    34    8    10           rst vpdio     2;      % State  8 "Valid Poke Signal"
        9    9    35    9    36    9    52    9    34    9    40           wad vpled     0;      % State  9 "Reward Avaiable Dur"
       10   10    35   10    36   10    51   10    34   10    40           wad vpled     0;      % State 10 "Extra H2O! Reward Avaiable Dur"
       44   11    42   11    42   11    41   11    42   11    512          tmo toled     3;      % State 11 "ShortPoke => Abort => white noise "
         zeros(18,14);
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==> Water!!! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==> Water!!! :)"
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==> Water!!! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==> Water!!! :)"
       34   34    34   34    34   34    34   34    34   34     43         .001   0      fpn;  % State 34 "False L/R , correct U/D => Air puff "
       35   35    35   35    35   35    35   35    35   35     43         .001   0      fpn;  % State 35 "False U/D , correct L/R => Air puff "
       36   36    36   36    36   36    36   36    36   36     43         .001   0      fpn;  % State 36 "False L/R , false U/D   => Air puff "
       37   37    37   37    37   37    37   37    37   37     43         .001   0      fpn;  % State 37 "False L/R , correct U/D => Air puff "
       38   38    38   38    38   38    38   38    38   38     43         .001   0      fpn;  % State 38 "False U/D , correct L/R => Air puff "
       39   39    39   39    39   39    39   39    39   39     43         .001   0      fpn;  % State 39 "False L/R , false U/D   => Air puff "
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          tmo toled     0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*tmo toled     0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          tmo toled     0;   % State 43 "Error Time Out "
       11   44    44   44    44   44    44   44    44   44    512          tmo toled     0;   % State 44 "ShortPoke => Abort => center-in prolong timeout"
       45   45    45   45    45   45    45   45    45   45     46         r1vd  r1w      0;   % State 45 "Valid Poke ==> Water!!! :)"
       46   46    46   46    46   46    46   46    46   46     30         dly2   0       0;   % State 46 "Valid Poke ==> Water!!! :)"
       47   47    47   47    47   47    47   47    47   47     48         r2vd  r2w      0;   % State 47 "Valid Poke ==> Water!!! :)"
       48   48    48   48    48   48    48   48    48   48     31         dly2   0       0;   % State 48 "Valid Poke ==> Water!!! :)"
       49   49    49   49    49   49    49   49    49   49     50         l1vd  l1w      0;   % State 49 "Valid Poke ==> Water!!! :)"
       50   50    50   50    50   50    50   50    50   50     32         dly2   0       0;   % State 50 "Valid Poke ==> Water!!! :)"
       51   51    51   51    51   51    51   51    51   51     52         l2vd  l2w      0;   % State 51 "Valid Poke ==> Water!!! :)"
       52   52    52   52    52   52    52   52    52   52     33         dly2   0       0;]; % State 52 "Valid Poke ==> Water!!! :)"
   
elseif (pt_v-1)*2+pt_h+dd==2
    vpled=brLED*(VP_LED==3)+right2led*(VP_LED==2);
    vpdio=vpo*rvpo_ch+vpled+TTL2;
    vpled=vpled*GetParam(me,'PokeOut_LEDStayOn');
    apos=[11 6];apos=apos(apo+1);    
    tta=(1-dlt)*TTL1;
    ttb=(dlt)*TTL1;
    state_transition_matrix=[ ...                                  % Down Right Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0     2           iti   0       0;      % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1     3           iti   0       0;      % State  1 "ITI-State w/ center poke already in"
        3    2     2    2     2    2     2    2     2    2     2           600   0       0;      % State  2 "Pre-State"
        3  dsps    3    3     3    3     3    3     3    3     4       dly-soa dlo+tta 1-dlt;    % State  3 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
        4   11     4    4     4    4     4    4     4    4    5+(ltd>0)    soa   odr     0;      % State  4 "Center Poke in, before tone on / Start Odor delivery"
        5   11     5    5     5    5     5    5     5    5   6+(ltd==0)*2  tnd odr+ttb  dlt;     % State  5 "tone on (when tnd<vpd)"
        6  apos    6    6     6    6     6    6     6    6    7+(ltd<=0)   vpd [odr dlt]*(ltd>0);% State  6 "tone on (when tnd>vpd)"
        7    7    36    7    35    7    34    7    48    7     8       abs(ltd)  0       0;      % State  7 "pre- Center Poke out"
        9    9    36    8    35    8    34    8    48    8    10           rst vpdio     2;      % State  8 "Valid Poke Signal"
        9    9    36    9    35    9    34    9    48    9    40           wad vpled     0;      % State  9 "Reward Avaiable Dur"
       10   10    36   10    35   10    34   10    47   10    40           wad vpled     0;      % State 10 "Extra H2O! Reward Avaiable Dur"
       44   11    42   11    42   11    41   11    42   11    512          tmo toled     3;      % State 11 "ShortPoke => Abort => white noise "
         zeros(18,14);
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==> Water!!! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==> Water!!! :)"       
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==> Water!!! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==> Water!!! :)"
       34   34    34   34    34   34    34   34    34   34     43         .001   0      fpn;  % State 34 "False L/R , correct U/D => Air puff "
       35   35    35   35    35   35    35   35    35   35     43         .001   0      fpn;  % State 35 "False U/D , correct L/R => Air puff "
       36   36    36   36    36   36    36   36    36   36     43         .001   0      fpn;  % State 36 "False L/R , false U/D   => Air puff "
       37   37    37   37    37   37    37   37    37   37     43         .001   0      fpn;  % State 37 "False L/R , correct U/D => Air puff "
       38   38    38   38    38   38    38   38    38   38     43         .001   0      fpn;  % State 38 "False U/D , correct L/R => Air puff "
       39   39    39   39    39   39    39   39    39   39     43         .001   0      fpn;  % State 39 "False L/R , false U/D   => Air puff "
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          tmo toled     0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*tmo toled     0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          tmo toled     0;   % State 43 "Time Out "
       11   44    44   44    44   44    44   44    44   44    512          tmo toled     0;   % State 44 "ShortPoke => Abort => center-in prolong timeout"
       45   45    45   45    45   45    45   45    45   45     46         r1vd  r1w      0;   % State 45 "Valid Poke ==> Water!!! :)"
       46   46    46   46    46   46    46   46    46   46     30         dly2   0       0;   % State 46 "Valid Poke ==> Water!!! :)"
       47   47    47   47    47   47    47   47    47   47     48         r2vd  r2w      0;   % State 47 "Valid Poke ==> Water!!! :)"
       48   48    48   48    48   48    48   48    48   48     31         dly2   0       0;   % State 48 "Valid Poke ==> Water!!! :)"
       49   49    49   49    49   49    49   49    49   49     50         l1vd  l1w      0;   % State 49 "Valid Poke ==> Water!!! :)"
       50   50    50   50    50   50    50   50    50   50     32         dly2   0       0;   % State 50 "Valid Poke ==> Water!!! :)"
       51   51    51   51    51   51    51   51    51   51     52         l2vd  l2w      0;   % State 51 "Valid Poke ==> Water!!! :)"
       52   52    52   52    52   52    52   52    52   52     33         dly2   0       0;]; % State 52 "Valid Poke ==> Water!!! :)"

elseif (pt_v-1)*2+pt_h+dd==3
    vpled=blLED*(VP_LED==3)+left1led*(VP_LED==2);
    vpdio=vpo*lvpo_ch+vpled+TTL2;
    vpled=vpled*GetParam(me,'PokeOut_LEDStayOn');
    apos=[21 16];apos=apos(apo+1);
    tta=(1-dlt)*TTL1;
    ttb=(dlt)*TTL1;
    state_transition_matrix=[ ...                                  % Up Left Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0    12           iti   0       0;      % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1    13           iti   0       0;      % State  1 "ITI-State w/ center poke already in"
        zeros(10,14);
       13   12    12   12    12   12    12   12    12   12    12           600   0       0;      % State 12 "Pre-State"
       13  usps   13   13    13   13    13   13    13   13    14       dly-soa dlo+tta 1-dlt;    % State 13 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
       14   21    14   14    14   14    14   14    14   14   15+(ltd>0)    soa   odr     0;      % State 14 "Center Poke in, before tone on / Start Odor delivery"
       15   21    15   15    15   15    15   15    15   15  16+(ltd==0)*2  tnd odr+ttb dlt;      % State 15 "tone on (when tnd<vpd)"
       16  apos   16   16    16   16    16   16    16   16   17+(ltd<=0)   vpd [odr dlt]*(ltd>0);% State 16 "tone on (when tnd>vpd)"
       17   17    50   17    37   17    38   17    39   17    18       abs(ltd)  0       0;      % State 17 "pre- Center Poke out"
       19   19    50   18    37   18    38   18    39   18    20           rst vpdio     2;      % State 18 "Valid Poke Signal"
       19   19    50   19    37   19    38   19    39   19    40           wad vpled     0;      % State 19 "Reward Avaiable Dur"
       20   20    49   20    37   20    38   20    39   20    40           wad vpled     0;      % State 20 "Extra H2O! Reward Avaiable Dur"
       44   21    41   21    42   21    42   21    42   21    512          tmo toled     3;      % State 21 "ShortPoke => Abort => white noise "
       zeros(8,14);
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==> Water!!! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==> Water!!! :)"       
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==> Water!!! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==> Water!!! :)"
          zeros(3,14);
       37   37    37   37    37   37    37   37    37   37     43         .001   0      fpn;  % State 37 "False L/R , correct U/D => Air puff "
       38   38    38   38    38   38    38   38    38   38     43         .001   0      fpn;  % State 38 "False U/D , correct L/R => Air puff "
       39   39    39   39    39   39    39   39    39   39     43         .001   0      fpn;  % State 39 "False L/R , false U/D   => Air puff "
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          tmo toled     0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*tmo toled     0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          tmo toled     0;   % State 43 "Time Out "
       21   44    44   44    44   44    44   44    44   44    512          tmo toled     0;   % State 44 "ShortPoke => Abort => center-in prolong timeout"
       45   45    45   45    45   45    45   45    45   45     46         r1vd  r1w      0;   % State 45 "Valid Poke ==> Water!!! :)"
       46   46    46   46    46   46    46   46    46   46     30         dly2   0       0;   % State 46 "Valid Poke ==> Water!!! :)"
       47   47    47   47    47   47    47   47    47   47     48         r2vd  r2w      0;   % State 47 "Valid Poke ==> Water!!! :)"
       48   48    48   48    48   48    48   48    48   48     31         dly2   0       0;   % State 48 "Valid Poke ==> Water!!! :)"
       49   49    49   49    49   49    49   49    49   49     50         l1vd  l1w      0;   % State 49 "Valid Poke ==> Water!!! :)"
       50   50    50   50    50   50    50   50    50   50     32         dly2   0       0;   % State 50 "Valid Poke ==> Water!!! :)"
       51   51    51   51    51   51    51   51    51   51     52         l2vd  l2w      0;   % State 51 "Valid Poke ==> Water!!! :)"
       52   52    52   52    52   52    52   52    52   52     33         dly2   0       0;]; % State 52 "Valid Poke ==> Water!!! :)"

elseif (pt_v-1)*2+pt_h+dd==4
    vpled=brLED*(VP_LED==3)+right1led*(VP_LED==2);
    vpdio=vpo*rvpo_ch+vpled;
    vpled=vpled*GetParam(me,'PokeOut_LEDStayOn');
    apos=[21 16];apos=apos(apo+1);
    tta=(1-dlt)*TTL1;
    ttb=(dlt)*TTL1;
    state_transition_matrix=[ ...                                  % Up Right Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0    12           iti   0       0;      % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1    13           iti   0       0;      % State  1 "ITI-State w/ center poke already in"
        zeros(10,14);
       13   12    12   12    12   12    12   12    12   12    12           600   0       0;      % State 12 "Pre-State"
       13  usps   13   13    13   13    13   13    13   13    14       dly-soa dlo+tta 1-dlt;    % State 13 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
       14   21    14   14    14   14    14   14    14   14   15+(ltd>0)    soa   odr     0;      % State 14 "Center Poke in, before tone on / Start Odor delivery"
       15   21    15   15    15   15    15   15    15   15  16+(ltd==0)*2  tnd odr+ttb dlt;      % State 15 "tone on (when tnd<vpd)"
       16  apos   16   16    16   16    16   16    16   16   17+(ltd<=0)   vpd [odr dlt]*(ltd>0);% State 16 "tone on (when tnd>vpd)"
       17   17    37   17    46   17    39   17    38   17    18       abs(ltd)  0       0;      % State 17 "pre- Center Poke out"
       19   19    37   18    46   18    39   18    38   18    20           rst vpdio     2;      % State 18 "Valid Poke Signal"
       19   19    37   19    46   19    39   19    38   19    40           wad vpled     0;      % State 19 "Reward Avaiable Dur"
       20   20    37   20    45   20    39   20    38   20    40           wad vpled     0;      % State 20 "Extra H2O! Reward Avaiable Dur"       
       44   21    42   21    41   21    42   21    42   21    512          tmo toled     3;      % State 21 "ShortPoke => Abort => white noise "
         zeros(8,14);
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==> Water!!! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==> Water!!! :)"       
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==> Water!!! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==> Water!!! :)"
          zeros(3,14);
       37   37    37   37    37   37    37   37    37   37     43         .001   0      fpn;  % State 37 "False L/R , correct U/D => Air puff "
       38   38    38   38    38   38    38   38    38   38     43         .001   0      fpn;  % State 38 "False U/D , correct L/R => Air puff "
       39   39    39   39    39   39    39   39    39   39     43         .001   0      fpn;  % State 39 "False L/R , false U/D   => Air puff "
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          tmo toled     0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*tmo toled     0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          tmo toled     0;   % State 43 "Time Out "
       21   44    44   44    44   44    44   44    44   44    512          tmo toled     0;   % State 44 "ShortPoke => Abort => center-in prolong timeout"
       45   45    45   45    45   45    45   45    45   45     46         r1vd  r1w      0;   % State 45 "Valid Poke ==> Water!!! :)"
       46   46    46   46    46   46    46   46    46   46     30         dly2   0       0;   % State 46 "Valid Poke ==> Water!!! :)"
       47   47    47   47    47   47    47   47    47   47     48         r2vd  r2w      0;   % State 47 "Valid Poke ==> Water!!! :)"
       48   48    48   48    48   48    48   48    48   48     31         dly2   0       0;   % State 48 "Valid Poke ==> Water!!! :)"
       49   49    49   49    49   49    49   49    49   49     50         l1vd  l1w      0;   % State 49 "Valid Poke ==> Water!!! :)"
       50   50    50   50    50   50    50   50    50   50     32         dly2   0       0;   % State 50 "Valid Poke ==> Water!!! :)"
       51   51    51   51    51   51    51   51    51   51     52         l2vd  l2w      0;   % State 51 "Valid Poke ==> Water!!! :)"
       52   52    52   52    52   52    52   52    52   52     33         dly2   0       0;]; % State 52 "Valid Poke ==> Water!!! :)"

elseif (pt_v-1)*2+pt_h+dd==5
    vpled=blLED*(VP_LED==3)+blLED*(VP_LED==2);
    vpdio=vpo*lvpo_ch+vpled;
    vpled=vpled*GetParam(me,'PokeOut_LEDStayOn');
    apos=[29 25];apos=apos(apo+1);
    tta=(1-dlt)*TTL1;
    ttb=(dlt)*TTL1;
    state_transition_matrix=[ ...                                  % both Up/down Left Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0    21           iti   0       0;      % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1    22           iti   0       0;      % State  1 "ITI-State w/ center poke already in"
        zeros(19,14);
       22   21    21   21    21   21    21   21    21   21    21           600   0       0;      % State 21 "Pre-State"
       22  bsps   22   22    22   22    22   22    22   22    23       dly-soa dlo+tta 1-dlt;    % State 22 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
       23   29    23   23    23   23    23   23    23   23   24+(ltd>0)    soa   odr     0;      % State 23 "Center Poke in, before tone on / Start Odor delivery"
       24   29    24   24    24   24    24   24    24   24  25+(ltd==0)*2  tnd odr+ttb  dlt;     % State 24 "tone on (when tnd<vpd)"
       25  apos   25   25    25   25    25   25    25   25   26+(ltd<=0)   vpd [odr dlt]*(ltd>0);% State 25 "tone on (when tnd>vpd)"
       26   26    32   26    53   26    33   26    53   26    27       abs(ltd)  0       0;      % State 26 "pre- Center Poke out"
       28   28    32   27    53   27    33   27    53   27    40           wad vpdio     2;      % State 27 "Valid Poke Signal"
       28   28    32   28    53   28    33   28    53   28    40           wad vpled     0;      % State 28 "Reward Avaiable Dur"
       29   29    41   29    42   29    41   29    42   29    512          tmo toled     3;      % State 29 "ShortPoke => Abort => white noise "

       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;  % State 30 "Valid Poke ==> Water!!! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;  % State 31 "Valid Poke ==> Water!!! :)"       
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;  % State 32 "Valid Poke ==> Water!!! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;  % State 33 "Valid Poke ==> Water!!! :)"
        zeros(6,14);
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          tmo toled     0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*tmo toled     0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          tmo toled     0;   % State 43 "Time Out "
        zeros(9,14);
       53   53    53   53    53   53    53   53    53   53     43         .001   0      fpn]; % State 53 "False L/R , correct U/D => Air puff "

elseif (pt_v-1)*2+pt_h+dd==6
    vpled=brLED*(VP_LED==3)+brLED*(VP_LED==2);
    vpdio=vpo*rvpo_ch+vpled;
    vpled=vpled*GetParam(me,'PokeOut_LEDStayOn');
    apos=[29 25];apos=apos(apo+1);
    tta=(1-dlt)*TTL1;
    ttb=(dlt)*TTL1;
    state_transition_matrix=[ ...                                  % both Up/down Right Side Water Port
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0    0     0    0     0    0    21           iti   0       0;      % State  0 "ITI-State"
        1    0     1    1     1    1     1    1     1    1    22           iti   0       0;      % State  1 "ITI-State w/ center poke already in"
        zeros(19,14);
       22   21    21   21    21   21    21   21    21   21    21           600   0       0;      % State 21 "Pre-State"
       22  bsps   22   22    22   22    22   22    22   22    23       dly-soa dlo+tta 1-dlt;    % State 22 "Center Poke in, before tone on & Odor delivery (if delay tone&odor)"
       23   29    23   23    23   23    23   23    23   23   24+(ltd>0)    soa   odr     0;      % State 23 "Center Poke in, before tone on / Start Odor delivery"
       24   29    24   24    24   24    24   24    24   24  25+(ltd==0)*2  tnd odr+ttb  dlt;     % State 24 "tone on (when tnd<vpd)"
       25  apos   25   25    25   25    25   25    25   25   26+(ltd<=0)   vpd [odr dlt]*(ltd>0);% State 25 "tone on (when tnd>vpd)"
       26   26    53   26    30   26    53   26    31   26    27       abs(ltd)  0       0;      % State 26 "pre- Center Poke out"
       28   28    53   27    30   27    53   27    31   27    40           wad vpdio     2;      % State 27 "Valid Poke Signal"
       28   28    53   28    30   28    53   28    31   28    40           wad vpled     0;      % State 28 "Reward Avaiable Dur"
       29   29    42   29    41   29    42   29    41   29    512          tmo toled     3;      % State 29 "ShortPoke => Abort => white noise "
       30   30    30   30    30   30    30   30    30   30    512         r1vd  r1w     vpt;     % State 30 "Valid Poke ==> Water!!! :)"
       31   31    31   31    31   31    31   31    31   31    512         r2vd  r2w     vpt;     % State 31 "Valid Poke ==> Water!!! :)"       
       32   32    32   32    32   32    32   32    32   32    512         l1vd  l1w     vpt;     % State 32 "Valid Poke ==> Water!!! :)"
       33   33    33   33    33   33    33   33    33   33    512         l2vd  l2w     vpt;     % State 33 "Valid Poke ==> Water!!! :)"
        zeros(6,14);
       40   40    40   40    40   40    40   40    40   40     43         .001   0       0;   % State 40 "Missed reward though did a ValidTonePoke "
       41   41    41   41    41   41    41   41    41   41    512          tmo toled     0;   % State 41 "ShortPoke => Abort => could have been Hit "
       42   42    42   42    42   42    42   42    42   42    512      1.5*tmo toled     0;   % State 42 "ShortPoke => Abort => could have been False "
       43   43    43   43    43   43    43   43    43   43    512          tmo toled     0;   % State 43 "Time Out "
        zeros(9,14);
       53   53    53   53    53   53    53   53    53   53     43         .001   0      fpn]; % State 53 "False L/R , correct U/D => Air puff "

elseif (pt_v-1)*2+pt_h+dd==7
    state_transition_matrix=[ ...                                  % Down Left Side Water Port direct delivery
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0   0     0    0     0   0       1           iti   0       0;   % State 0 "ITI-State"
        2    1     1    1     1   1     1    1     1   1       1           600   0       0;   % State 1 "Pre-State"
        2    7     2    2     2   2     2    2     2   2       3           dly   dlo 1-dlt;   % State 2 "Center Poke in, before tone on"
        3    7     3    3     3   3     3    3     3   3       4+(ltd<=0) ovpd   odr   dlt;   % State 3 "tone on"
        4    5     8    0     5   0     8    0     5   0       5       abs(ltd)  odr     0;   % State 4 "pre- Center Poke out"
        5    5     5    5     5   5     5    5     5   5       6          l2vd l2w+vpo   2;   % State 5 "Valid Poke ==> Water!!! :)"
        6    6    10   10     6   6    10   10     6   6       9           wad   vpt     0;   % State 6 "rat finds Water!!! :)"
        7    7     7    7     7   7     7    7     7   7       0          .001   0       0;   % State 7 "ShortPoke => Abort"
        8    8     8    8     8   8     8    8     8   8       0          .001   0       0;   % State 8 "FalsePoke, wrong side "
        9    9     9    9     9   9     9    9     9   9       0          .001   0       0;   % State 9 "ValidTonePoke but missed reward"
       10   10    10   10    10  10    10   10    10  10      512         .001   0       0;]; % State 10 "rat finds Water@Down water port!!! :)"
elseif (pt_v-1)*2+pt_h+dd==8
    state_transition_matrix=[ ...                                  % Down Right Side Water Port direct delivery
    %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
        0    0     0    0     0   0     0    0     0   0       1           iti   0       0;   % State 0 "ITI-State"
        2    1     1    1     1   1     1    1     1   1       1           600   0       0;   % State 1 "Pre-State"
        2    7     2    2     2   2     2    2     2   2       3           dly   dlo 1-dlt;   % State 2 "Center Poke in, before tone on"
        3    7     3    3     3   3     3    3     3   3       4+(ltd<=0) ovpd   odr   dlt;   % State 3 "tone on"
        4    5     8    0     5   0     8    0     5   0       5       abs(ltd)  odr     0;   % State 4 "pre- Center Poke out"
        5    5     5    5     5   5     5    5     5   5       6          r2vd r2w+vpo   2;   % State 5 "Valid Poke ==> Water!!! :)"
        6    6     6    6    10  10     6    6    10  10       9           wad   vpt     0;   % State 6 "rat finds Water!!! :)"
        7    7     7    7     7   7     7    7     7   7       0          .001   0       0;   % State 7 "ShortPoke => Abort"
        8    8     8    8     8   8     8    8     8   8       0          .001   0       0;   % State 8 "FalsePoke, wrong side "
        9    9     9    9     9   9     9    9     9   9       0          .001   0       0;   % State 9 "ValidTonePoke but missed reward"
       10   10    10   10    10  10    10   10    10  10      512         .001   0       0;]; % State 10 "rat finds Water@Down water port!!! :)"

elseif (pt_v-1)*2+pt_h+dd==9
    state_transition_matrix=[ ...                                  % Up Left Side Water Port
     %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
         0    0     0    0     0    0     0    0     0    0   11           iti   0       0;   % State 0 "ITI-State"
        zeros(10,14);
        12   11    11   11    11   11    11   11    11   11   11           600   0       0;  % State 11 "Pre-State"
        12   17    12   12    12   12    12   12    12   12   13           dly   dlo 1-dlt;  % State 12 "Center Poke in, before tone on"
        13   17    13   13    13   13    13   13    13   13   14+(ltd<=0) ovpd   odr   dlt;  % State 13 "tone on"
        14   15    15    0    18    0    15    0    18    0   15       abs(ltd)  odr     0;  % State 14 "pre- Center Poke out"
        15   15    15   15    15   15    15   15    15   15   16          l1vd l1w+vpo   2;  % State 15 "Valid Poke ==> Water!!! :)"
        16   16    20   20    16   16    20   20    16   16   19           wad   vpt     0;  % State 16 "rat finds Water!!! :)"
        17   17    17   17    17   17    17   17    17   17    0          .001   0       0;  % State 17 "ShortPoke => Abort => House Light "
        18   18    18   18    18   18    18   18    18   18    0          .001   0       0;  % State 18 "FalsePoke, wrong side => House Light "
        19   19    19   19    19   19    19   19    19   19    0          .001   0       0;  % State 19 "ValidTonePoke but missed reward => House Light "
        20   20    20   20    20   20    20   20    20   20   512         .001   0       0;];% State 20 "rat finds Water@Up water port!!! :)"
elseif (pt_v-1)*2+pt_h+dd==10
    state_transition_matrix=[ ...                                  % Up Right Side Water Port
     %  Cin Cout L1in L1out R1in R1out L2in L2out R2in R2out TimeUp        Timer DIO     AO  
         0    0     0    0     0    0     0    0     0    0   11           iti   0       0;   % State 0 "ITI-State"
        zeros(10,14);
        12   11    11   11    11   11    11   11    11   11   11           600   0       0;  % State 11 "Pre-State"
        12   17    12   12    12   12    12   12    12   12   13           dly   dlo 1-dlt;  % State 12 "Center Poke in, before tone on"
        13   17    13   13    13   13    13   13    13   13   14+(ltd<=0) ovpd   odr   dlt;  % State 13 "tone on"
        14   15    15    0    18    0    15    0    18    0   15       abs(ltd)  odr     0;  % State 14 "pre- Center Poke out"
        15   15    15   15    15   15    15   15    15   15   16          r1vd r1w+vpo   2;  % State 15 "Valid Poke ==> Water!!! :)"
        16   16    16   16    20   20    16   16    20   20   19           wad   vpt     0;  % State 16 "rat finds Water!!! :)"
        17   17    17   17    17   17    17   17    17   17    0          .001   0       0;  % State 17 "ShortPoke => Abort => House Light "
        18   18    18   18    18   18    18   18    18   18    0          .001   0       0;  % State 18 "FalsePoke, wrong side => House Light "
        19   19    19   19    19   19    19   19    19   19    0          .001   0       0;  % State 19 "ValidTonePoke but missed reward => House Light "
        20   20    20   20    20   20    20   20    20   20   512         .001   0       0;];% State 20 "rat finds Water@Up water port!!! :)"    
end
out=state_transition_matrix;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function clear_score
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SetParam(me,'CountedTrial',0); 
SetParam(me,'LastTonePokeDur',0); 

SetParam(me,'TotalScore',0); 
SetParam(me,'RecentScore',0); 
SetParam(me,'rUpScore',0); 
SetParam(me,'rDownScore',0); 

SetParam(me,'UpScore',0); 
SetParam(me,'UpHit',0); 
SetParam(me,'UpMiss',0); 
SetParam(me,'UpFalse',0); 
SetParam(me,'UpAbort',0); 

SetParam(me,'DownScore',0); 
SetParam(me,'DownHit',0); 
SetParam(me,'DownMiss',0); 
SetParam(me,'DownFalse',0); 
SetParam(me,'DownAbort',0); 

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
    dHit =[10 11];
    uHit =[20 11];
    dAbort =[0 0];
    uAbort =[0 0];
    bAbort =[0 0];
    dFalse =[0 0];
    uFalse =[0 0];
    bFalse =[0 0];
    dMiss =[0 0];
    uMiss =[0 0];
    bMiss =[0 0]; 
else
    dHit =[31 11;33 11];
    uHit =[30 11;32 11];
    d2Hit =[45 11;49 11];
    u2Hit =[47 11;51 11];
    dAbort =[ 4 2; 5 2; 6 2;];
    uAbort =[14 2;15 2;16 2;];
    bAbort =[23 2;24 2;25 2;];
    dFalse =[34 11;35 11;36 11];
    uFalse =[37 11;38 11;39 11];
    bFalse =[53 11];
    dMiss =[9 11; 10 11];
    uMiss =[19 11;20 11];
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
        if sum(prod(double(repmat(Event(i,1:2),size(dAbort,1),1)==dAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort 
            message(me,['ShortPoke => DownAbort #' num2str(GetParam(me,'DownAbort')+1)],'green');
            SetParam(me,'DownAbort',GetParam(me,'DownAbort')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(uAbort,1),1)==uAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort 
            message(me,['ShortPoke => UpAbort #' num2str(GetParam(me,'UpAbort')+1)],'green');
            SetParam(me,'UpAbort',GetParam(me,'UpAbort')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bAbort,1),1)==bAbort),2))
            Result(CountedTrial) =4;  % ShortPoke => Abort 
            message(me,['ShortPoke => Abort #' num2str(GetParam(me,'UpAbort')+GetParam(me,'DownAbort'))],'green');            
            SetParam(me,'DownAbort',GetParam(me,'DownAbort')+.5);
            SetParam(me,'UpAbort',GetParam(me,'UpAbort')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
%     elseif Event(i,2)==3    %Up 1 poke in
%     elseif Event(i,2)==4    %Up 1 poke out
%     elseif Event(i,2)==5    %Up 2 poke in
%     elseif Event(i,2)==6    %Up 2 poke out
%     elseif Event(i,2)==7    %Down 1 poke in
%     elseif Event(i,2)==9    %Down 2 poke in
   
    elseif Event(i,2)==11    % time up
    % hit 
        if sum(prod(double(repmat(Event(i,1:2),size(dHit,1),1)==dHit),2))
            Result(CountedTrial) =1+mod(Result(CountedTrial),1);  % Hit
            message(me,['Down Hit #' num2str(GetParam(me,'DownHit')+1) ', ' num2str((Result(CountedTrial)>1)+1) 'X'],'cyan');
            SetParam(me,'DownHit',GetParam(me,'DownHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(uHit,1),1)==uHit),2))
            Result(CountedTrial) =1+mod(Result(CountedTrial),1);  % Hit
            message(me,['Up Hit #' num2str(GetParam(me,'UpHit')+1) ', ' num2str((Result(CountedTrial)>1)+1) 'X'],'cyan');
            SetParam(me,'UpHit',GetParam(me,'UpHit')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % hit w/ 2xH2O 
        elseif sum(prod(double(repmat(Event(i,1:2),size(d2Hit,1),1)==d2Hit),2))
            Result(CountedTrial) =1.2;  % Hit
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(u2Hit,1),1)==u2Hit),2))
            Result(CountedTrial) =1.2;  % Hit
            Trial_Events=[Trial_Events;Event(i,1:3)];
	% False    
        elseif sum(prod(double(repmat(Event(i,1:2),size(dFalse,1),1)==dFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(dFalse,1),1)==dFalse),2));
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'DownFalse')+1)],'red');            
            SetParam(me,'DownFalse',GetParam(me,'DownFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(uFalse,1),1)==uFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(uFalse,1),1)==uFalse),2));
            % FalsePoke, wrong side
            message(me,['Wrong side, FalsePoke #' num2str(GetParam(me,'UpFalse')+1)],'red');
            SetParam(me,'UpFalse',GetParam(me,'UpFalse')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bFalse,1),1)==bFalse),2))
            Result(CountedTrial) =2 + 0.1*find(prod(double(repmat(Event(i,1:2),size(bFalse,1),1)==bFalse),2));
            % FalsePoke, wrong side
            message(me,'Wrong side, FalsePoke ','red');            
            SetParam(me,'DownFalse',GetParam(me,'DownFalse')+.5);
            SetParam(me,'DownFalse',GetParam(me,'DownFalse')+.5);
            Trial_Events=[Trial_Events;Event(i,1:3)];
    % miss
        elseif sum(prod(double(repmat(Event(i,1:2),size(dMiss,1),1)==dMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'DownMiss',GetParam(me,'DownMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(uMiss,1),1)==uMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');            
            SetParam(me,'UpMiss',GetParam(me,'UpMiss')+1);
            Trial_Events=[Trial_Events;Event(i,1:3)];
        elseif sum(prod(double(repmat(Event(i,1:2),size(bMiss,1),1)==bMiss),2))
            Result(CountedTrial) =3;  % ValidTonePoke but missed reward
            message(me,'Missed reward');
            SetParam(me,'DownMiss',GetParam(me,'DownMiss')+.5);
            SetParam(me,'UpMiss',GetParam(me,'UpMiss')+.5);            
            Trial_Events=[Trial_Events;Event(i,1:3)];
        end
    end
end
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
        axes(h);cla;axis auto;
        set(h,'pos',[0.15 0.35 0.8 0.26]);
    elseif length(h)>=2
        delete(h(2:length(h)));
        axes(h(1));cla;axis auto;
        set(h(1),'pos',[0.15 0.35 0.8 0.26]);
    end
else
    h = axes('tag','plot_schedule','pos',[0.15 0.35 0.8 0.26]);
end
ToneSchedule=GetParam(me,'ToneSchedule');
Schedule=GetParam(me,'Schedule');
Result=GetParam(me,'Result');
CountedTrial = GetParam(me,'CountedTrial');
MaxTrial = GetParam(me,'MaxTrial');
Port_horizontal= GetParam(me,'Port_horizontal');
Port_vertical= GetParam(me,'Port_vertical');

left_trials=find(Port_horizontal(CountedTrial+1:MaxTrial)==1);
marker_h=plot(CountedTrial+left_trials,Schedule(CountedTrial+left_trials),'c<');hold on;
set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 1 1]);
right_trials=find(Port_horizontal(CountedTrial+1:MaxTrial)==2);
marker_h=plot(CountedTrial+right_trials,Schedule(CountedTrial+right_trials),'c>');
set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 .7 1],'Color',[0 .7 1]);

left_2xHit=find(Port_horizontal==1&Result==1.2);
if left_2xHit
    marker_h=plot(left_2xHit,Schedule(left_2xHit),'bo');
    set(marker_h,'MarkerSize',6,'MarkerFaceColor',[1 1 1]);
end
right_2xHit=find(Port_horizontal==2&Result==1.2);
if right_2xHit
    marker_h=plot(right_2xHit,Schedule(right_2xHit),'bo');
    set(marker_h,'MarkerSize',6,'MarkerFaceColor',[1 1 1]);
end
left_Hit=find(Port_horizontal==1&floor(Result)==1);
if left_Hit
    marker_h=plot(left_Hit,Schedule(left_Hit),'b<');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 0 1]);
end
right_Hit=find(Port_horizontal==2&floor(Result)==1);
if right_Hit
    marker_h=plot(right_Hit,Schedule(right_Hit),'b>');
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[0 0 1]);
end

down_Hit_trials  =find(Port_vertical(1:CountedTrial)==1 & Result(1:CountedTrial)==1);
down_2xHit_trials=find(Port_vertical(1:CountedTrial)==1 & Result(1:CountedTrial)==1.2);
SetParam(me,'downH2OReward',length(down_Hit_trials)+length(down_2xHit_trials)*2);
up_Hit_trials  =find(Port_vertical(1:CountedTrial)==2 & Result(1:CountedTrial)==1);
up_2xHit_trials=find(Port_vertical(1:CountedTrial)==2 & Result(1:CountedTrial)==1.2);
SetParam(me,'upH2OReward',length(up_Hit_trials)+length(up_2xHit_trials)*2);

left_false_trials=find(Port_horizontal(1:CountedTrial)==1 & Result(1:CountedTrial)==2.1);
if left_false_trials
    marker_h=plot(left_false_trials,Schedule(left_false_trials),'r>'); hold on;
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[1 0 0],'Color',[1 0 0])
end
right_false_trials=find(Port_horizontal(1:CountedTrial)==2 & Result(1:CountedTrial)==2.1);
if right_false_trials
    marker_h=plot(right_false_trials,Schedule(right_false_trials),'r<'); hold on;
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[1 0 0],'Color',[1 0 0])
end
Down_false_trials=find(Port_vertical(1:CountedTrial)==1 & Result(1:CountedTrial)==2.2);
if Down_false_trials
    marker_h=plot(Down_false_trials,Schedule(Down_false_trials),'r^'); hold on;
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[1 0 0],'Color',[1 0 0])
end
Up_false_trials=find(Port_vertical(1:CountedTrial)==2 & Result(1:CountedTrial)==2.2);
if Up_false_trials
    marker_h=plot(Up_false_trials,Schedule(Up_false_trials),'rv'); hold on;
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[1 0 0],'Color',[1 0 0])
end
cross_false_trials=find(Result(1:CountedTrial)==2.3);
if cross_false_trials
    marker_h=plot(cross_false_trials,Schedule(cross_false_trials),'rd'); hold on;
    set(marker_h,'MarkerSize',5,'MarkerFaceColor',[1 0 0],'Color',[1 0 0])
end

miss=find(Result==3);
if miss
    plot(miss,Schedule(miss),'bs');
end
abort=find(Result==4);
if abort
    plot(abort,Schedule(abort),'g.');
end

plot(CountedTrial+1,Schedule(CountedTrial+1),'or');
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
        min(max(ceil((CountedTrial+10+PlotAxes_Forward)/50)*50,100),MaxTrial) ax(3)-.3 min(ax(4),length(tone_list))+.8]);
xlabel('Counted Trial');
ylabel_str={'Down <==','Both',' ==> Up'};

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
    Miss_Performance=Performance;
    False_Performance=Performance;
    Abort_Performance=Performance;
    n_Hit=Performance;
    n_Fls=Performance;
    n_Mis=Performance;
    n_Abt=Performance;
    n_trial=Performance;
    for i=1:length(tone_list)
        trial_idx=find(Schedule(1:CountedTrial)==i);
        n_trial(i)=length(trial_idx);
        n_Hit(i)=size(find(floor(Result(trial_idx))==1),2);
        n_Fls(i)=size(find(floor(Result(trial_idx))==2),2);
        n_Mis(i)=size(find(Result(trial_idx)==3),2);        
        n_Abt(i)=size(find(Result(trial_idx)==4),2);
        Performance(i)=n_Hit(i)/n_trial(i);
        Valid_Performance(i)=n_Hit(i)/ (n_trial(i)-n_Abt(i));
        False_Performance(i)=n_Fls(i)/ n_trial(i);
        Miss_Performance(i)=n_Mis(i)/ n_trial(i);
        Abort_Performance(i)=n_Abt(i)/ n_trial(i);
    end
    x=1:length(tone_list);
    plot(x,Performance,'b*',x,Valid_Performance,'c-',x,Miss_Performance,'bs',x,Abort_Performance,'g.',x,False_Performance,'r.');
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
Port_vertical  = GetParam(me,'Port_vertical');
Port_horizontal= GetParam(me,'Port_horizontal');
ToneFreq       = GetParam(me,'ToneFreq');
ToneDur        = GetParam(me,'ToneDur');
ToneSPL        = GetParam(me,'ToneSPL');
Freq_List      = GetParam(me,'ToneFreq','user');
Dur_List       = GetParam(me,'ToneDur','user');
SPL_List       = GetParam(me,'ToneSPL','user');
UpGoSigSource  = GetParam(me,'UpGoSigSource');
DownGoSigSource= GetParam(me,'DownGoSigSource');

Port_v=GetParam(me,'WaterPort');
Port_h=GetParam(me,'WaterPort','user');
Ratio=GetParam(me,'ToneRatio');

MaxTrial = GetParam(me,'MaxTrial');

tone_list=GetParam(me,'Tone_list');
Ratio=reshape(Ratio(tone_list(1:end)),1,length(Ratio));
Cum_Ratio   =[0 cumsum(Ratio(tone_list(1:end)))/sum(Ratio)];

last_port_vertical=0;
same_side_cont=0;
same_side_limit=GetParam(me,'SameSideLimit');
for i = CountedTrial+1 : MaxTrial
    random_num = rand;
    for j = 1:length(Ratio)
        if Cum_Ratio(j) <= random_num && random_num < Cum_Ratio(j+1) 
            chan=j;
        end
    end
    
    Port_vertical(i)=Port_v(tone_list(chan));
    Port_horizontal(i)=Port_h(tone_list(chan));
    if Port_horizontal(i)==3
        if Port_vertical(i)==1  %down
            if DownGoSigSource==3     %either left or right
                Port_horizontal(i)=round(rand)+1;
            else
                Port_horizontal(i)=DownGoSigSource;
            end
        elseif Port_vertical(i)==2      %up
            if UpGoSigSource==3     %either left or right
                Port_horizontal(i)=round(rand)+1;
            else
                Port_horizontal(i)=UpGoSigSource;
            end
        elseif  Port_vertical(i)==3
            if bitor(UpGoSigSource,DownGoSigSource)==3   %either left or right
                Port_horizontal(i)=round(rand)+1;
            else
                Port_horizontal(i)=UpGoSigSource;
            end
        end
    end
    if last_port_vertical==Port_vertical(i)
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
        Port_vertical(i)=Port_v(tone_list(chan));
        Port_horizontal(i)=Port_h(tone_list(chan));
        if Port_horizontal(i)==3
            if Port_vertical(i)==1  %down
                if DownGoSigSource==3     %either left or right
                    Port_horizontal(i)=round(rand)+1;
                else
                    Port_horizontal(i)=DownGoSigSource;
                end
            elseif Port_vertical(i)==2      %up
                if UpGoSigSource==3     %either left or right
                    Port_horizontal(i)=round(rand)+1;
                else
                    Port_horizontal(i)=UpGoSigSource;
                end
            elseif  Port_vertical(i)==3
                if bitor(UpGoSigSource,DownGoSigSource)==3   %either left or right
                    Port_horizontal(i)=round(rand)+1;
                else
                    Port_horizontal(i)=UpGoSigSource;
                end
            end
        end
        if last_port_vertical==Port_vertical(i)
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
    
    last_port_vertical=Port_vertical(i);
end

SetParam(me,'Schedule','value',Schedule);
SetParam(me,'Port_vertical','value',Port_vertical);
SetParam(me,'Port_horizontal','value',Port_horizontal);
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