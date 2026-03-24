function out = TuningCurve_5port(varargin)

global exper left1water right1water left2water right2water;
l1vid = left1water;
r1vid = right1water;
l2vid = left2water;
r2vid = right2water;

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
        
        InitParam(me,'minToneSPL','ui','edit','value',0,'range',[0 70],'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'minToneSPL','label','min SPL-dB');
        InitParam(me,'TnSOA','ui','edit','value',.5,'user',.5,'pos',[h+hs*1.4 n*vs hs*.65 vs]);
        SetParamUI(me,'TnSOA','label','tone SOA(s)');
        n=n+1;
        InitParam(me,'maxToneSPL','ui','edit','value',70,'range',[0 70],'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'maxToneSPL','label','max SPL-dB');
        InitParam(me,'ITI','ui','edit','value',4,'user',4,'pos',[h+hs*1.4 n*vs hs*.65 vs]);
        SetParamUI(me,'ITI','label','ITI (s)');
        InitParam(me,'nStereoRepeat','ui','edit','value',10,'pos',[h+hs*2.8 n*vs hs*.65 vs]);
        SetParamUI(me,'nStereoRepeat','label','# LR repeat');        
        n=n+1;
        InitParam(me,'ToneDuration','ui','edit','value',.1,'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'ToneDuration','label','ToneDur(s)');
        InitParam(me,'nLeftRepeat','ui','edit','value',10,'pos',[h+hs*2.8 n*vs hs*.65 vs]);
        SetParamUI(me,'nLeftRepeat','label','# L repeat');

        n=n+1;
        InitParam(me,'nAtten','ui','edit','value',4,'user',4,'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'nAtten','label','# Atten');
        InitParam(me,'SwpSPL','ui','edit','value',60,'pos',[h+hs*1.4 n*vs hs*.65 vs]);
        SetParamUI(me,'SwpSPL','label','swpSPL(dB)');
        InitParam(me,'nRightRepeat','ui','edit','value',20,'pos',[h+hs*2.8 n*vs hs*.65 vs]);
        SetParamUI(me,'nRightRepeat','label','# R repeat');
        InitParam(me,'WaterValveDur','ui','edit','value',0.06,'pos',[h+hs*4.2 n*vs hs*.7 vs]);
        SetParamUI(me,'WaterValveDur','label','WaterValvDur');

        n=n+1;
        InitParam(me,'nFreq','ui','edit','value',16,'user',16,'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'nFreq','label','# Freq');
        InitParam(me,'SwpDuration','ui','edit','value',.8,'pos',[h+hs*1.4 n*vs hs*.65 vs]);
        SetParamUI(me,'SwpDuration','label','Duration (s)');

        n=n+1;
        InitParam(me,'LowFreq','ui','edit','value',2000,'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'LowFreq','label','LowFreq');
        InitParam(me,'SwpStartFreq','ui','edit','value',2000,'pos',[h+hs*1.4 n*vs hs*.65 vs]);
        SetParamUI(me,'SwpStartFreq','label','StartFreq');

        n=n+1;
        InitParam(me,'HiFreq','ui','edit','value',32000,'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'HiFreq','label','HiFreq');
        InitParam(me,'SwpEndFreq','ui','edit','value',32000,'pos',[h+hs*1.4 n*vs hs*.65 vs]);
        SetParamUI(me,'SwpEndFreq','label','SwpEndFreq');
        InitParam(me,'load_presets','ui','popupmenu','list',{'none' '2afc' 'tuning' 'fine tune'},'value',1,'pos',[h+hs*2.8 n*vs hs*.65 vs]);
        SetParamUI(me,'load_presets','label','load setting');
        
        n=n+1;
        InitParam(me,'PureToneTuningCurve','ui','checkbox','value',1,'pref',0,'pos',[h n*vs hs*1.4 vs]);
        SetParamUI(me,'PureToneTuningCurve','label','','string','PureToneTuningCurve');
        InitParam(me,'Sweep','ui','checkbox','value',1,'pref',0,'pos',[h+hs*1.4 n*vs hs*1.4 vs]);
        SetParamUI(me,'Sweep','label','','string','Sweep');
        InitParam(me,'useEarPhone','ui','checkbox','value',1,'pref',0,'pos',[h+hs*2.8 n*vs hs*1.4 vs]);
        SetParamUI(me,'useEarPhone','label','','string','use EarPhone');
        
        InitParam(me,'Trial_Stim','value',[]);
        InitParam(me,'Stim','value',[]);
        InitParam(me,'beep','value',[]);
            
        
        n=n+1.4;
        InitParam(me,'Trials','ui','disp','value',0,'pos',[h n*vs hs*.65 vs]);
        SetParamUI(me,'Trials','label','Trials');
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h+hs*3.6 n*vs hs*2.95 vs]); 
        n = n+1.4;
     
        InitParam(me,'ppfilter_left_file','value','PPfilter_left_earphone.mat');
        InitParam(me,'ppfilter_right_file','value','PPfilter_right_earphone.mat');
        Trial_Stim=update_stimuli;
        beep=UpdateSound(1:length(Trial_Stim{1}.Stim));
        rpbox('InitRPSound');
        % 1:left, 2:right, 3:Both
        Sound_source=Trial_Stim{1}.Stim{1}.Stim_side;
        for i=1:length(Trial_Stim{1}.Stim)
            beep{i}=[beep{i}(1,:)*bitget(Sound_source,1);beep{i}(2,:)*bitget(Sound_source,2)];
        end
        rpbox('LoadRPSound',beep);
        plot_tuningcurve;
        rpbox('send_matrix',state_transition_matrix(1));
        set(fig,'pos',[140 461-n*vs hs*9+8 (n+18)*vs],'visible','on');
        
    case 'trialend'
        
        
        
    case 'useearphone'
        if Getparam(me,'useearphone')
            SetParam(me,'ppfilter_left_file','PPfilter_left_earphone.mat');
            SetParam(me,'ppfilter_right_file','PPfilter_right_earphone.mat');
        else
            SetParam(me,'ppfilter_left_file','PPfilter_left.mat');
            SetParam(me,'ppfilter_right_file','PPfilter_right.mat');
        end
        Trial_Stim=update_stimuli;
        beep=UpdateSound(1:length(Trial_Stim{1}.Stim));
        beep=beep(1:length(Trial_Stim{1}.Stim));
        SetParam(me,'beep',beep);
        Sound_source=Trial_Stim{1}.Stim{1}.Stim_side;
        for i=1:length(Trial_Stim{1}.Stim)
            beep{i}=[beep{i}(1,:)*bitget(Sound_source,1);beep{i}(2,:)*bitget(Sound_source,2)];
        end
        rpbox('LoadRPSound',beep);
        
    case 'load_presets'
        preset_choosed=GetParam(me,'load_presets');
        if preset_choosed==1
        elseif preset_choosed==2 % 2afc
            SetParam(me,'LowFreq',5612);
            SetParam(me,'HiFreq',15874);
            SetParam(me,'minToneSPL',65);
            SetParam(me,'maxToneSPL',65);
            SetParam(me,'ToneDuration',.4);
            SetParam(me,'TnSOA',5.5);
            SetParam(me,'ITI',5.5);
            SetParam(me,'nAtten',1);
            SetParam(me,'nFreq',2);
            SetParam(me,'PureToneTuningCurve',1);
            SetParam(me,'Sweep',0);
            SetParam(me,'nRightRepeat',0);
            SetParam(me,'nLeftRepeat',0);
            SetParam(me,'nStereoRepeat',70);
        elseif preset_choosed==3 % tuning
            SetParam(me,'LowFreq',2000);
            SetParam(me,'HiFreq',32000);
            SetParam(me,'minToneSPL',25);
            SetParam(me,'maxToneSPL',65);
            SetParam(me,'ToneDuration',.1);
            SetParam(me,'TnSOA',.5);
            SetParam(me,'ITI',.2);
            SetParam(me,'nAtten',4);
            SetParam(me,'nFreq',30);
            SetParam(me,'PureToneTuningCurve',1);
            SetParam(me,'Sweep',1);
            SetParam(me,'nRightRepeat',35);
            SetParam(me,'nLeftRepeat',20);
            SetParam(me,'nStereoRepeat',30);
        elseif preset_choosed==4 % fine tuning        
            SetParam(me,'LowFreq',4000);
            SetParam(me,'HiFreq',32000);
            SetParam(me,'minToneSPL',50);
            SetParam(me,'maxToneSPL',70);
            SetParam(me,'ToneDuration',.1);
            SetParam(me,'TnSOA',.3);
            SetParam(me,'ITI',.1);
            SetParam(me,'nAtten',2);
            SetParam(me,'nFreq',60);
            SetParam(me,'PureToneTuningCurve',1);
            SetParam(me,'Sweep',1);
            SetParam(me,'nRightRepeat',20);
            SetParam(me,'nLeftRepeat',10);
            SetParam(me,'nStereoRepeat',20);
        end
        Trial_Stim=update_stimuli;
        beep=UpdateSound(1:length(Trial_Stim{1}.Stim));
        beep=beep(1:length(Trial_Stim{1}.Stim));
        SetParam(me,'beep',beep);        
        Sound_source=Trial_Stim{1}.Stim{1}.Stim_side;
        for i=1:length(Trial_Stim{1}.Stim)
            beep{i}=[beep{i}(1,:)*bitget(Sound_source,1);beep{i}(2,:)*bitget(Sound_source,2)];
        end
        rpbox('LoadRPSound',beep);
        
    case 'reset'
        SetParam(me,'Trials',0);
        Trial_Stim=update_stimuli;
        beep=UpdateSound(1:length(Trial_Stim{1}.Stim));
        beep=beep(1:length(Trial_Stim{1}.Stim));
        SetParam(me,'beep',beep);
        rpbox('send_matrix',state_transition_matrix(1));
        Sound_source=Trial_Stim{1}.Stim{1}.Stim_side;
        for i=1:length(Trial_Stim{1}.Stim)
            beep{i}=[beep{i}(1,:)*bitget(Sound_source,1);beep{i}(2,:)*bitget(Sound_source,2)];
        end
        rpbox('LoadRPSound',beep);
        plot_tuningcurve;

    case 'state512'
        SetParam(me,'Trials',GetParam(me,'Trials')+1);
        beep=GetParam(me,'beep');
        Trial_Stim=GetParam(me,'Trial_Stim');
        Trial=mod(GetParam(me,'Trials'),length(Trial_Stim))+1;
        Sound_source=Trial_Stim{Trial}.Stim{1}.Stim_side;
        for i=1:length(Trial_Stim{Trial}.Stim)
            beep{i}=[beep{i}(1,:)*bitget(Sound_source,1);beep{i}(2,:)*bitget(Sound_source,2)];
        end
        rpbox('LoadRPSound',beep);
        rpbox('send_matrix',state_transition_matrix(Trial));
        %         update_tuningcurve;
        
% % %     case 'update'
% % %         Event=Getparam('rpbox','event','user');
% % %         for i=1:size(Event,1)
% % %             if Event(i,2)==1
% % %                 SetParamUI(me,'CenterPort','BackgroundColor',[0 1 0]);
% % %             elseif Event(i,2)==2
% % %                 SetParamUI(me,'CenterPort','BackgroundColor',[0.8 0.8 0.8]);
% % %             elseif Event(i,2)==3
% % %                 SetParamUI(me,'Left1Port','BackgroundColor',[0 1 0]);
% % %             elseif Event(i,2)==4
% % %                 SetParamUI(me,'Left1Port','BackgroundColor',[0.8 0.8 0.8]);
% % %             elseif Event(i,2)==5
% % %                 SetParamUI(me,'Right1Port','BackgroundColor',[0 1 0]);
% % %             elseif Event(i,2)==6
% % %                 SetParamUI(me,'Right1Port','BackgroundColor',[0.8 0.8 0.8]);
% % %             elseif Event(i,2)==7
% % %                 SetParamUI(me,'Left2Port','BackgroundColor',[0 1 0]);
% % %             elseif Event(i,2)==8
% % %                 SetParamUI(me,'Left2Port','BackgroundColor',[0.8 0.8 0.8]);
% % %             elseif Event(i,2)==9
% % %                 SetParamUI(me,'Right2Port','BackgroundColor',[0 1 0]);
% % %             elseif Event(i,2)==10
% % %                 SetParamUI(me,'Right2Port','BackgroundColor',[0.8 0.8 0.8]);
% % %             else
% % %             end
% % %         end

%         
    case 'left1port'
        if existparam('rpbox', 'RP')
            RP=GetParam('rpbox', 'RP');
            wvd=GetParam(me,'WaterValveDur');
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',l1vid)
            pause(wvd);
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',0);
        end
        message(me,['Left Valve 1 Opened ' num2str(wvd) ' Sec'],'cyan');
        
    case 'right1port'
        if existparam('rpbox', 'RP')
            RP=GetParam('rpbox', 'RP');
            wvd=GetParam(me,'WaterValveDur');
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',r1vid)
            pause(wvd);
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',0);
        end
        message(me,['Right Valve 1 Opened '  num2str(wvd)  ' Sec'],'cyan');

    case 'left2port'
        if existparam('rpbox', 'RP')
            RP=GetParam('rpbox', 'RP');
            wvd=GetParam(me,'WaterValveDur');
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',l2vid)
            pause(wvd);
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',0);
        end
        message(me,['Left Valve 2 Opened ' num2str(wvd) ' Sec'],'cyan');
        
    case 'right2port'
        if existparam('rpbox', 'RP')
            RP=GetParam('rpbox', 'RP');
            wvd=GetParam(me,'WaterValveDur');
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',r2vid)
            pause(wvd);
            invokeWrapper(RP,'SetTagVal','Bits_HighVal',0);
        end
        message(me,['Right Valve 2 Opened '  num2str(wvd)  ' Sec'],'cyan');
        
    case 'close'
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Trial_Stim=update_stimuli
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
nRightRepeat =GetParam(me,'nRightRepeat');
nStereoRepeat=GetParam(me,'nStereoRepeat');
nLeftRepeat  =GetParam(me,'nLeftRepeat');
nRepeat=nRightRepeat+nStereoRepeat+nLeftRepeat;
Stim_side=[ones(1,nRightRepeat)*2 ones(1,nStereoRepeat)*3 ones(1,nLeftRepeat)]; %1:left, 2:right, 3:Both
rand('twister',sum(100*clock));
[x idx]=sort(rand(length(Stim_side),1));
Stim_side=Stim_side(idx);
Trials=GetParam(me,'Trials')+1;
Trial_Stim=[];
Sweep =GetParam(me,'Sweep');
PureToneTuningCurve=GetParam(me,'PureToneTuningCurve');

SwpDuration =GetParam(me,'SwpDuration');
SwpStartFreq=GetParam(me,'SwpStartFreq');
SwpEndFreq  =GetParam(me,'SwpEndFreq');
SwpSPL=GetParam(me,'SwpSPL');

nAtten =GetParam(me,'nAtten');
nFreq  =GetParam(me,'nFreq');
LowFreq=GetParam(me,'LowFreq');
HiFreq =GetParam(me,'HiFreq');
ToneDuration=GetParam(me,'ToneDuration');

freq_list=round(logspace(log10(LowFreq),log10(HiFreq),nFreq));

maxToneSPL=GetParam(me,'maxToneSPL');
minToneSPL=GetParam(me,'minToneSPL');

minAtten=(70-maxToneSPL)*(maxToneSPL<70);
maxAtten=(70-minToneSPL)*(minToneSPL<70);
if nAtten>2
    atten_list=([0 cumsum(linspace(1,2,nAtten-1))])*((maxAtten-minAtten)/sum(linspace(2,1,nAtten-1)))+minAtten;
else
    atten_list=linspace(maxAtten,minAtten,nAtten);
end
Stim=[];

n=1;
if Sweep
    Stim{n}.Type='sweep';
    Stim{n}.SwpDuration=SwpDuration;
    Stim{n}.SwpStartFreq=SwpStartFreq;
    Stim{n}.SwpEndFreq=SwpEndFreq;
    Stim{n}.SwpSPL=SwpSPL;
    n=n+1;
    Stim{n}.Type='sweep';
    Stim{n}.SwpDuration=SwpDuration;
    Stim{n}.SwpStartFreq=SwpEndFreq;
    Stim{n}.SwpEndFreq=SwpStartFreq;
    Stim{n}.SwpSPL=SwpSPL;
    n=n+1;
end
if PureToneTuningCurve
    for j=1:nFreq
        for k=1:nAtten
            Stim{n}.Type='tone';
            Stim{n}.beepID=n;
            Stim{n}.ToneDuration=ToneDuration;
            Stim{n}.ToneFreq=freq_list(j);
            Stim{n}.ToneAtten=atten_list(k);
            n=n+1;
        end
    end
end

for t=Trials:nRepeat
    n=1;
    n_swp=0;
    if Sweep
        Trial_Stim{t}.Stim{n}=Stim{n};
        Trial_Stim{t}.Stim{n}.Stim_side=Stim_side(t);
        n=n+1;
        Trial_Stim{t}.Stim{n}=Stim{n};
        Trial_Stim{t}.Stim{n}.Stim_side=Stim_side(t);
        n_swp=n;
        n=n+1;
    end
    if PureToneTuningCurve
        [a tn_order]=sort(rand(1,nFreq*nAtten));
        for j=1:nFreq
            for k=1:nAtten
                Trial_Stim{t}.Stim{n}=Stim{tn_order(n-n_swp)+n_swp};
                Trial_Stim{t}.Stim{n}.Stim_side=Stim_side(t);
                n=n+1;
            end
        end
    end
end
SetParam(me,'Trial_Stim',Trial_Stim);
SetParam(me,'Stim',Stim);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=UpdateSound(Stim_index)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
RPFs = get_generic('sampling_rate');
beep=GetParam(me,'beep');
Stim=GetParam(me,'Stim');
ppfilter_left_file =GetParam(me,'ppfilter_left_file');
ppfilter_right_file=GetParam(me,'ppfilter_right_file');

left_FilterPath=[GetParam('rpbox','protocol_path') '\' ppfilter_left_file];
right_FilterPath=[GetParam('rpbox','protocol_path') '\' ppfilter_right_file];
if ( size(dir(left_FilterPath),1) == 1 )
    PP_left=load(left_FilterPath);
    PP_left=PP_left.PP;
    message(me,'Left PPfilter found! Generating Calibrated Tones');
else
    PP_left=[];
    message(me,'Generating Non-calibrated left Tones');
end
if ( size(dir(right_FilterPath),1) == 1 )
    PP_right=load(right_FilterPath);
    PP_right=PP_right.PP;
    message(me,'Right PPfilter found! Generating Calibrated Tones');
else
    PP_right=[];
    message(me,'Generating Non-calibrated right Tones');
end

for tn=Stim_index
    switch Stim{tn}.Type
        case 'sweep'
            params{1}.frequency=Stim{tn}.SwpStartFreq;
            params{1}.amplitude=60;
            params{1}.time     =0;
            params{2}.frequency=Stim{tn}.SwpEndFreq;
            params{2}.amplitude=60;
            params{2}.time     =Stim{tn}.SwpDuration*1000;
            beep_left = MakeFMToneStep(params,left_FilterPath, RPFs);
            beep_right = MakeFMToneStep(params,right_FilterPath, RPFs);
            beep{tn} = [beep_left;beep_right];
        case 'tone'
            if isempty(PP_left) || Stim{tn}.ToneFreq== -1
                ToneAttenuation_adj_left = Stim{tn}.ToneAtten;
            else
                if log10(Stim{tn}.ToneFreq)>PP_left.breaks(end) || log10(Stim{tn}.ToneFreq)<PP_left.breaks(1)
                    error('Frequency out of calibration filter range');
                end
                ToneAttenuation_adj_left = Stim{tn}.ToneAtten - interp1(PP_left.breaks',ppval(PP_left,PP_left.breaks)',log10(Stim{tn}.ToneFreq));
                % Remove any negative attenuations and replace with zero attenuation.
                ToneAttenuation_adj_left = ToneAttenuation_adj_left .* (ToneAttenuation_adj_left > 0);
            end
            if isempty(PP_right) || Stim{tn}.ToneFreq== -1
                ToneAttenuation_adj_right = Stim{tn}.ToneAtten;
            else
                ToneAttenuation_adj_right= Stim{tn}.ToneAtten - interp1(PP_right.breaks',ppval(PP_right,PP_right.breaks)',log10(Stim{tn}.ToneFreq));
                % Remove any negative attenuations and replace with zero attenuation.
                ToneAttenuation_adj_right = ToneAttenuation_adj_right .* (ToneAttenuation_adj_right > 0);
            end
            beep_left = 1 * makebeep(RPFs, ToneAttenuation_adj_left ,Stim{tn}.ToneFreq, Stim{tn}.ToneDuration*1000,3);
            beep_right= 1 * makebeep(RPFs, ToneAttenuation_adj_right,Stim{tn}.ToneFreq, Stim{tn}.ToneDuration*1000,3);
            beep{tn} = [beep_left;beep_right];
    end
end

SetParam(me,'beep',beep);
out=beep;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_transition_matrix(Trial)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
TTL1=2^20;
TTL2=2^21;
TTL3=2^22;
ITI    =GetParam(me,'ITI');
TnSOA  =GetParam(me,'TnSOA');
Trial_Stim=GetParam(me,'Trial_Stim');
Stim_index=1:length(Trial_Stim{Trial}.Stim);
state_transition_matrix=zeros(512,14);
for i=1:512
    state_transition_matrix(i,1:10)=i-1;
    state_transition_matrix(i,11)=i;
    state_transition_matrix(i,12)=TnSOA;
end
if Trial==1
    state_transition_matrix(1,12)=9999;
else
    state_transition_matrix(1,12)=ITI;
end

%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
%  [0    0   0    0   0    0    0    0    0    0       1    ITI   0   0];  % State 0 "Pre-State"

for tn=Stim_index
    switch Trial_Stim{Trial}.Stim{tn}.Type
        case 'sweep'
            state_transition_matrix(2*tn,12)=Trial_Stim{Trial}.Stim{tn}.SwpDuration;
            state_transition_matrix(2*tn,13)=TTL2;
            state_transition_matrix(2*tn,14)=tn;
        case 'tone'
            state_transition_matrix(2*tn,12)=Trial_Stim{Trial}.Stim{tn}.ToneDuration;
            state_transition_matrix(2*tn,13)=TTL3;
            state_transition_matrix(2*tn,14)=Trial_Stim{Trial}.Stim{tn}.beepID;
    end
    if tn==Stim_index(end)
        state_transition_matrix(2*tn,11)=512;
    end
end

out=state_transition_matrix(1:2*tn,:);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function plot_tuningcurve
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% prepare axis to plot score
fig=findobj('tag',me);
figure(fig);
ax = findobj(fig,'tag','plot_tuningcurve');
if ~isempty(ax)
    axes(ax);
    set(ax,'pos',[.15 .45 .75 .5]);
else
    ax = axes('tag','plot_tuningcurve','pos',[.15 .45 .75 .5]);    
end
% plot(GetParam(me,'RewardRatio','list'),'.'); hold on
% plot(1,NextRewardRatio,'or');



xlabel('Frequency');
ylabel('Intensity');
set(ax,'tag','plot_tuningcurve');

% --------------------------------------------------------------------
function update_tuningcurve
global exper

Reward = GetParam(me,'Trials');
RewardRatio=GetParam(me,'RewardRatio','list');
fig=findobj('tag',me);
a = findobj(fig,'tag','plot_tuningcurve');
if ~isempty(a)
    axes(a);
    plot(RewardRatio,'.');
    hold on;
    plot(Reward+1,NextRewardRatio,'or');
    hold off;
    xlabel('rewards');
    ylabel('reward ratio');
    set(a,'tag','plot_tuningcurve');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];

