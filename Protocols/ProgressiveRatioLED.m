function out = ProgressiveRatioLED(varargin)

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

        InitParam(me,'LeftWaterValveDur','ui','edit','value',0.02,'user',0.2,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'LeftWaterValveDur','label','L-ValvDur');
        n=n+1;
        InitParam(me,'RightWaterValveDur','ui','edit','value',0.02,'user',0.2,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'RightWaterValveDur','label','R-ValvDur');
        InitParam(me,'LeftReward','ui','disp','value',0,'user',0,'pos',[h+hs*1.6 n*vs hs*.5 vs]);
        SetParamUI(me,'LeftReward','label','L-Reward','pref',0);
        InitParam(me,'RightReward','ui','disp','value',0,'user',0,'pos',[h+hs*2.8 n*vs hs*.5 vs]);
        SetParamUI(me,'RightReward','label','R-Reward','pref',0);
        n=n+1;
        InitParam(me,'ValidPokeDur','ui','edit','value',0.1,'user',0.1,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'ValidPokeDur','label','ValidPokeDur');
        InitParam(me,'LeftPort','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*1.6 n*vs hs*.65 vs]);
        SetParamUI(me,'LeftPort','String','Left Port','label','');
        InitParam(me,'CenterPort','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.25 n*vs hs*.65 vs]);
        SetParamUI(me,'CenterPort','String','Center Port','label','');    
        InitParam(me,'RightPort','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.9 n*vs hs*.65 vs]);
        SetParamUI(me,'RightPort','String','Right Port','label',''); n=n+1.4;
        InitParam(me,'CountedTrial','ui','disp','value',0,'pref',0,'pos',[h n*vs hs*.38 vs]);
        SetParamUI(me,'CountedTrial','label','Counted Trial','labelpos',[-5 0 hs*.48 0]);
        InitParam(me,'Rewards','ui','disp','value',0,'pos',[h n*vs hs*.7 vs]); 
        SetParamUI(me,'Rewards','label','Rewards');
       
        
        
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h+hs*1.6 n*vs hs*1.95 vs]); n = n+1.4;
        
        TotalReward=86;
        InitParam(me,'TotalReward','value',TotalReward);
        
        % reward schedule (determines ratio that rat can get reward for water pokes)
        ratio = [1 1 1 1 2 2 2 2]; % 'progressive fixed ratio'
        for i = 9: TotalReward 
            ratio(i) = ratio(i-1)+1;						
        end
        
        trial = rem((GetParam('RPBox','trial')-20),60)+21;
        next_ratio=ratio(trial);
        InitParam(me,'RewardRatio','value',next_ratio,'list',ratio);
        plot_ratio;
        rpbox('send_matrix',state_transition_matrix(next_ratio));
        set(fig,'pos',[140 461-n*vs hs*4+8 (n+10)*vs],'visible','on');
        
    case 'trialend'
      
    case 'reset'
        next_ratio=NextRewardRatio;
        rpbox('send_matrix',state_transition_matrix(next_ratio));
        SetParam(me,'Rewards',0);
        SetParam(me,'LeftReward','value',0,'user',0);
        SetParam(me,'RightReward','value',0,'user',0);
        SetParam(me,'VP_LED','value',0);
        plot_ratio;
        update_ratio_plot;
        
    case 'update'
        Event=GetParam('rpbox','event','user');
        for i=1:size(Event,1)
            if Event(i,2)==1
                SetParamUI(me,'CenterPort','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==2
                SetParamUI(me,'CenterPort','BackgroundColor',[0.8 0.8 0.8]);
            elseif Event(i,2)==3
                SetParamUI(me,'LeftPort','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==4
                SetParamUI(me,'LeftPort','BackgroundColor',[0.8 0.8 0.8]);
            elseif Event(i,2)==5
                SetParamUI(me,'RightPort','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==6
                SetParamUI(me,'RightPort','BackgroundColor',[0.8 0.8 0.8]);
            else
            end
            
            if Event(i,4)==512 
                if ismember(Event(i,1),[3:3:240])
                    SetParam(me,'LeftReward',GetParam(me,'LeftReward','user')+1);
                elseif ismember(Event(i,1),[3:3:240]+1)
                    SetParam(me,'RightReward',GetParam(me,'RightReward','user')+1);
                end
            end
        end
        
    case 'state512'
        SetParam(me,'Rewards',GetParam(me,'Rewards')+1);
        SetParam(me,'LeftReward','user',GetParam(me,'LeftReward'));
        SetParam(me,'RightReward','user',GetParam(me,'RightReward'));
        update_ratio_plot;
        next_ratio=NextRewardRatio;
        rpbox('send_matrix',state_transition_matrix(next_ratio));
        update_ratio_plot;
        
    case 'leftport'
        wvd=GetParam(me,'LeftWaterValveDur');
        rpbox('bit',log2(l1vid),1);
        pause(wvd);
        rpbox('bit',log2(l1vid),0);
        SetParam(me,'LeftReward',GetParam(me,'LeftReward')+1);
        message(me,['Left Valve Opened ' num2str(wvd) ' Sec'],'cyan');

    case 'rightport'
        wvd=GetParam(me,'RightWaterValveDur');
        rpbox('bit',log2(r1vid),1);
        pause(wvd);
        rpbox('bit',log2(r1vid),0);
        SetParam(me,'RightReward',GetParam(me,'RightReward')+1);
        message(me,['Right Valve Opened '  num2str(wvd)  ' Sec'],'cyan');
        
    case 'close'
        SetParam('rpbox','protocols',1);
    otherwise
        out=0;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=NextRewardRatio
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
Reward = GetParam(me,'Rewards');
TotalReward=GetParam(me,'TotalReward');
ratio = GetParam(me,'RewardRatio','list');

if Reward >= TotalReward
    next_ratio=ratio(rem((Reward-20),60)+20);
else
    next_ratio=ratio(Reward+1);
end

out=next_ratio;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
function out=state_transition_matrix(RewardRatio)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% the columns of the transition matrix represent inputs
% Cin,Cout,Lin,Lout,Rin, Rout, Times-up
% The rows are the states (from State 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
vpd=GetParam(me,'ValidPokeDur');
lvd=GetParam(me,'LeftWaterValveDur');
rvd=GetParam(me,'RightWaterValveDur');

% these globals are defined in mystartup.m
global left1water;
global right1water;
l1vid = left1water;
r1vid = right1water;


global center1led right1led left1led right2led left2led

vpl=right1led+left1led;


state_transition_matrix{1}=[ ...
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO  
    0    0   1    0   2    0    0     180   0   0;  % State 0 "Pre-State"
    1    0   1    0   2    0    3     vpd  vpl   0;  % State 1 "Left Poke in"
    2    0   1    0   2    0    4     vpd  vpl   0;  % State 2 "Right Poke in"    
    3    3   3    3   3    3  512     lvd vpl+l1vid  0;  % State 3 "Valid Poke ==> Water!!! :)"
    4    4   4    4   4    4  512     rvd vpl+r1vid  0;];% State 4 "Valid Poke ==> Water!!! :)"

state_transition_matrix{2}=[ ...
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO  
    1    0   1    0   1    0    0     180   0   0;  % State 0 "Pre-State"
    1    0   1    0   1    0    2     vpd  vpl   0;  % State 1 "1st Poke in"
    2    3   2    3   2    3    2     180   0   0;  % State 2 "pre 1st Poke out"

    3    3   4    3   5    3    3     180   0   0;  % State 3 "pre 2nd Poke in"
    4    3   4    3   5    3    6     vpd  vpl   0;  % State 4 "Left 2nd Poke in"
    5    3   4    3   5    3    7     vpd  vpl   0;  % State 5 "Right 2nd Poke in"
    6    6   6    6   6    6  512     lvd vpl+l1vid  0;  % State 6 "Valid Poke ==> Water!!! :)"
    7    7   7    7   7    7  512     rvd vpl+r1vid  0;];% State 7 "Valid Poke ==> Water!!! :)"

state_transition_matrix{3}=[ ...
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO  
    1    0   1    0   1    0    0     180   0   0;  % State 0
    1    0   1    0   1    0    2     vpd  vpl   0;  % State 1
    2    3   2    3   2    3    2     180   0   0;  % State 2
    4    3   4    3   4    3    3     180   0   0;  % State 3
    4    3   4    3   4    3    5     vpd  vpl   0;  % State 4
    5    6   5    6   5    6    5     180   0   0;  % State 5
    
    6    6   7    6   8    6    6     180   0   0;  % State 6
    7    6   7    6   8    6    9     vpd  vpl   0;  % State 7
    8    6   7    6   8    6   10     vpd  vpl   0;  % State 8    
    9    9   9    9   9    9  512     lvd vpl+l1vid  0;  % State 9    
   10   10  10   10  10   10  512     rvd vpl+r1vid  0;];% State 10

state_transition_matrix{4}=[ ...
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO  
    1    0   1    0   1    0    0     180   0   0;  % State 0
    1    0   1    0   1    0    2     vpd  vpl   0;  % State 1
    2    3   2    3   2    3    2     180   0   0;  % State 2   
    4    3   4    3   4    3    3     180   0   0;  % State 3
    4    3   4    3   4    3    5     vpd  vpl   0;  % State 4
    5    6   5    6   5    6    5     180   0   0;  % State 5
    7    6   7    6   7    6    6     180   0   0;  % State 6   
    7    6   7    6   7    6    8     vpd  vpl   0;  % State 7
    8    9   8    9   8    9    8     180   0   0;  % State 8

    9    9  10    9  11    9    9     180   0   0;  % State 9
   10    9  10    9  11    9   12     vpd  vpl   0;  % State 10
   11    9  10    9  11    9   13     vpd  vpl   0;  % State 11   
   12   12  12   12  12   12  512     lvd vpl+l1vid  0;  % State 12   
   13   13  13   13  13   13  512     rvd vpl+r1vid  0;];% State 13

state_transition_matrix{5}=[ ...
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO  
    1    0   1    0   1    0    0     180   0   0;  % State 0
    1    0   1    0   1    0    2     vpd  vpl   0;  % State 1
    2    3   2    3   2    3    2     180   0   0;  % State 2   
    4    3   4    3   4    3    3     180   0   0;  % State 3
    4    3   4    3   4    3    5     vpd  vpl   0;  % State 4
    5    6   5    6   5    6    5     180   0   0;  % State 5
    7    6   7    6   7    6    6     180   0   0;  % State 6   
    7    6   7    6   7    6    8     vpd  vpl   0;  % State 7
    8    9   8    9   8    9    8     180   0   0;  % State 8
   10    9   10   9   10   9    9     180   0   0;  % State 9   
   10    9   10   9   10   9   11     vpd  vpl   0;  % State 10
   11   12   11   12  11   12  11     180   0   0;  % State 11

   12   12   13   12  14   12  12     180   0   0;  % State 12
   13   12   13   12  14   12  15     vpd  vpl   0;  % State 13
   14   12   13   12  14   12  16     vpd  vpl   0;  % State 14   
   15   15   15   15  15   15 512     lvd vpl+l1vid  0;  % State 15   
   16   16   16   16  16   16 512     rvd vpl+r1vid  0;];% State 16
   
state_transition_matrix{6}=[ ...
%  Cin Cout Lin Lout Rin Rout TimeUp Timer DIO AO  
    1    0   1    0   1    0    0     180   0   0;  % State 0
    1    0   1    0   1    0    2     vpd  vpl   0;  % State 1
    2    3   2    3   2    3    2     180   0   0;  % State 2   
    4    3   4    3   4    3    3     180   0   0;  % State 3
    4    3   4    3   4    3    5     vpd  vpl   0;  % State 4
    5    6   5    6   5    6    5     180   0   0;  % State 5
    7    6   7    6   7    6    6     180   0   0;  % State 6   
    7    6   7    6   7    6    8     vpd  vpl   0;  % State 7
    8    9   8    9   8    9    8     180   0   0;  % State 8
   10    9   10   9   10   9    9     180   0   0;  % State 9   
   10    9   10   9   10   9   11     vpd  vpl   0;  % State 10
   11   12   11   12  11   12  11     180   0   0;  % State 11
   13   12   13   12  13   12  12     180   0   0;  % State 12   
   13   12   13   12  13   12  14     vpd  vpl   0;  % State 13
   14   15   14   15  14   15  14     180   0   0;  % State 14

   15   15   16   15  17   15  15     180   0   0;  % State 15
   16   15   16   15  17   15  18     vpd  vpl   0;  % State 16
   17   15   16   15  17   15  19     vpd  vpl   0;  % State 17   
   18   18   18   18  18   18 512     lvd vpl+l1vid  0;  % State 18   
   19   19   19   19  19   19 512     rvd vpl+r1vid  0;];% State 19

state_transition_matrix{7}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   18   18   19   18   20   18   18     180  0   0;  %State 18 Is Poke 7 Left or Right?
   19   18   19   18   20   18   21     vpd  0   0;  %State 19 Check if Left Poke 7 Valid
   20   18   19   18   20   18   22     vpd  0   0;  %State 20 Check if Right Poke 7 Valid
   21   21   21   21   21   21   512    lvd l1vid 0; %State 21 Give Left Reward
   22   22   22   22   22   22   512    rvd r1vid 0;]%State 22 Give Right Reward
%End Poke 7

   state_transition_matrix{8}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   21   21   22   21   23   21   21     180  0   0;  %State 21 Is Poke 8 Left or Right?
   22   21   22   21   23   21   24     vpd  0   0;  %State 22 Check if Left Poke 8 Valid
   23   21   22   21   23   21   25     vpd  0   0;  %State 23 Check if Right Poke 8 Valid
   24   24   24   24   24   24   512    lvd l1vid 0; %State 24 Give Left Reward
   25   25   25   25   25   25   512    rvd r1vid 0;]%State 25 Give Right Reward
%End Poke 8

   state_transition_matrix{9}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   24   24   25   24   26   24   24     180  0   0;  %State 24 Is Poke 9 Left or Right?
   25   24   25   24   26   24   27     vpd  0   0;  %State 25 Check if Left Poke 9 Valid
   26   24   25   24   26   24   28     vpd  0   0;  %State 26 Check if Right Poke 9 Valid
   27   27   27   27   27   27   512    lvd l1vid 0; %State 27 Give Left Reward
   28   28   28   28   28   28   512    rvd r1vid 0;]%State 28 Right Right Reward
%End Poke 9


   state_transition_matrix{10}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   27   27   28   27   29   27   27     180  0   0;  %State 27 Is Poke 10 Left or Right?
   28   27   28   27   29   27   30     vpd  0   0;  %State 28 Check if Left Poke 10 Valid
   29   27   28   27   29   27   31     vpd  0   0;  %State 29 Check if Right Poke 10 Valid
   30   30   30   30   30   30   512    lvd l1vid 0; %State 30 Give Left Reward
   31   31   31   31   31   13   512    rvd r1vid 0;]%State 31 Give Right Reward
%End Poke 10

   state_transition_matrix{11}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   30   30   31   30   32   30   30     180  0   0;  %State 30 Is Poke 11 Left or Right?
   31   30   31   30   32   30   33     vpd  0   0;  %State 31 Check if Left Poke 11 Valid
   32   30   31   30   32   30   34     vpd  0   0;  %State 32 Check if Right Poke 11 Valid
   33   33   33   33   33   33   512    lvd l1vid 0; %State 33 Give Left Reward
   34   34   34   34   34   34   512    rvd r1vid 0;]%State 34 Gibe Right Reward
%End Poke 11

   state_transition_matrix{12}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   33   33   34   33   35   33   33     180  0   0;  %State 33 Is Poke 12 Left or Right?
   34   33   34   33   35   33   36     vpd  0   0;  %State 34 Check if Left Poke 12 Valid
   35   33   34   33   35   33   37     vpd  0   0;  %State 35 Check if Right Poke 12 Valid
   36   36   36   36   36   36   512    lvd l1vid 0; %State 36 Give Left Reward
   37   37   37   37   37   37   512    rvd r1vid 0;]%State 37 Give Right Reward
%End Poke 12

   state_transition_matrix{13}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   36   36   37   36   38   36   36     180  0   0;  %State 36 Is Poke 13 Left or Right?
   37   36   37   36   38   36   39     vpd  0   0;  %State 37 Check if Left Poke 13 Valid
   38   36   37   36   38   36   40     vpd  0   0;  %State 38 Check if Right Poke 13 Valid
   39   39   39   39   39   39   512    lvd l1vid 0; %State 39 Give Left Reward
   40   40   40   40   40   40   512    rvd r1vid 0;]%State 40 Give Right Reward
%End Poke 13

   state_transition_matrix{14}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   39   39   40   39   41   39   39     180  0   0;  %State 39 Is Poke 14 Left or Right?
   40   39   40   39   41   39   42     vpd  0   0;  %State 40 Check if Left Poke 14 Valid
   41   39   40   39   41   39   43     vpd  0   0;  %State 41 Check if Right Poke 14 Valid
   42   42   42   42   42   42   512    lvd l1vid 0; %State 42 Give Left Reward
   43   43   43   43   43   43   512    rvd r1vid 0;]%State 43 Give Right Reward
%End Poke 14

   state_transition_matrix{15}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   42   42   43   42   44   42   42     180  0   0;  %State 42 Is Poke 15 Left or Right?
   43   42   43   42   44   42   45     vpd  0   0;  %State 43 Check if Left Poke 15 Valid
   44   42   43   42   44   42   46     vpd  0   0;  %State 44 Check if Right Poke 15 Valid
   45   45   45   45   45   45   512    lvd l1vid 0; %State 45 Give Left Reward
   46   46   46   46   46   46   512    rvd r1vid 0;]%State 46 Give Right Reward
%End Poke 15

   state_transition_matrix{16}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   45   45   46   45   47   45   45     180  0   0;  %State 45 Is Poke 16 Left or Right?
   46   45   46   45   47   45   48     vpd  0   0;  %State 46 Check if Left Poke 16 Valid
   47   45   46   45   47   45   49     vpd  0   0;  %State 47 Check if Right Poke 16 Valid
   48   48   48   48   48   48   512    lvd l1vid 0; %State 48 Give Left Reward
   49   49   49   49   49   49   512    rvd r1vid 0;]%State 49 Give Right Reward
%End Poke 16

   state_transition_matrix{17}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   48   48   49   48   50   48   48     180  0   0;  %State 48 Is Poke 17 Left or Right?
   49   48   49   48   50   48   51     vpd  0   0;  %State 49 Check if Left Poke 17 Valid
   50   48   49   48   50   48   52     vpd  0   0;  %State 50 Check if Right Poke 17 Valid
   51   51   51   51   51   51   512    lvd l1vid 0; %State 51 Give Left Reward
   52   52   52   52   52   52   512    rvd r1vid 0;] %State 52 Give Right Reward
%End Poke 17

   state_transition_matrix{18}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   51   51   52   51   53   51   51     180  0   0;  %State 51 Is Poke 18 Left or Right?
   52   51   52   51   53   51   54     vpd  0   0;  %State 52 Check if Left Poke 18 Valid
   53   51   52   51   53   51   55     vpd  0   0;  %State 53 Check if Right Poke 18 Valid
   54   54   54   54   54   54   512    lvd l1vid 0; %State 54 Give Left Reward
   55   55   55   55   55   55   512    rvd r1vid 0;]%State 55 Give Right Reward
%End Poke 18

   state_transition_matrix{19}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   54   54   55   54   56   54   54     180  0   0;  %State 54 Is Poke 19 Left or Right?
   55   54   55   54   56   54   57     vpd  0   0;  %State 55 Check if Left Poke 19 Valid
   56   54   55   54   56   54   58     vpd  0   0;  %State 56 Check if Right Poke 19 Valid
   57   57   57   57   57   57   512    lvd l1vid 0; %State 57 Give Left Reward
   58   58   58   58   58   58   512    rvd r1vid 0;]%State 58 Give Right Reward
%End Poke 19 

   state_transition_matrix{20}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   57   57   58   57   59   57   57     180  0   0;  %State 57 Is Poke 20 Left or Right?
   58   57   58   57   59   57   60     vpd  0   0;  %State 58 Check if Left Poke 20 Valid
   59   57   58   57   59   57   61     vpd  0   0;  %State 59 Check if Right Poke 20 Valid
   60   60   60   60   60   60   512    lvd l1vid 0; %State 60 Give Left Reward
   61   61   61   61   61   61   512    rvd r1vid 0;]%State 61 Give Right Reward
%End Poke 20

   state_transition_matrix{21}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   60   60   61   60   62   60   60     180  0   0;  %State 60 Is Poke 21 Left or Right?
   61   60   61   60   62   60   63     vpd  0   0;  %State 61 Check if Left Poke 21 Valid
   62   60   61   60   62   60   64     vpd  0   0;  %State 62 Check if Right Poke 21 Valid
   63   63   63   63   63   63   512    lvd l1vid 0; %State 63 Give Left Reward
   64   64   64   64   64   64   512    rvd r1vid 0;]%State 64 Give Right Reward
%End Poke 21

   state_transition_matrix{22}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   63   63   64   63   64   63   63     180  0   0;  %State 63 Is Poke 22 Left or Right?
   64   63   64   63   64   63   66     vpd  0   0;  %State 64 Check if Left Poke 22 Valid
   65   63   64   63   64   63   67     vpd  0   0;  %State 65 Check if Right Poke 22 Valid
   66   66   66   66   66   66   512    lvd l1vid 0; %State 66 Give Left Reward
   67   67   67   67   67   67   512    rvd r1vid 0;]%State 67 Give Right Reward
%End Poke 22

   state_transition_matrix{23}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   66   66   67   66   68   66   66     180  0   0;  %State 66 Is Poke 23 Left or Right?
   67   66   67   66   68   66   69     vpd  0   0;  %State 67 Check if Left Poke 23 Valid
   68   66   67   66   68   66   70     vpd  0   0;  %State 68 Check if Right Poke 23 Valid
   69   69   69   69   69   69   512    lvd l1vid 0; %State 69 Give Left Reward
   70   70   70   70   70   70   512    rvd r1vid 0;]%State 70 Give Right Reward
%End Poke 23 

   state_transition_matrix{24}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   69   69   70   69   71   69   69     180  0   0;  %State 69 Is Poke 24 Left or Right?
   70   69   70   69   71   69   72     vpd  0   0;  %State 70 Check if Left Poke 24 Valid
   71   69   70   69   71   69   73     vpd  0   0;  %State 71 Check if Right Poke 24 Valid
   72   72   72   72   72   72   512    lvd l1vid 0; %State 72 Give Left Reward
   73   73   73   73   73   73   512    rvd r1vid 0;]%State 73 Give Right Reward
%End Poke 24

   state_transition_matrix{25}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   72   72   73   72   74   72   72     180  0   0;  %State 72 Is Poke 25 Left or Right?
   73   72   73   72   74   73   75     vpd  0   0;  %State 73 Check if Left Poke 25 Valid
   74   72   73   72   74   73   76     vpd  0   0;  %State 74 Check if Right Poke 25 Valid
   75   75   75   75   75   75   512    lvd l1vid 0; %State 75 Give Left Reward
   76   76   76   76   76   76   512    rvd r1vid 0;]%State 76 Give Right Reward
%End Poke 25

   state_transition_matrix{26}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   75   75   76   75   77   75   75     180  0   0;  %State 75 Is Poke 26 Left or Right?
   76   75   76   75   77   75   78     vpd  0   0;  %State 76 Check if Left Poke 26 Valid
   77   75   76   75   77   75   79     vpd  0   0;  %State 77 Check if Right Poke 26 Valid
   78   78   78   78   78   78   512    lvd l1vid 0; %State 78 Give Left Reward
   79   79   79   79   79   79   512    rvd r1vid 0;]%State 79 Give Right Reward
%End Poke 26

   state_transition_matrix{27}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   78   78   79   78   80   78   78     180  0   0;  %State 78 Is Poke 27 Left or Right?
   79   78   79   78   80   78   81     vpd  0   0;  %State 79 Check if Left Poke 27 Valid
   80   78   79   78   80   78   82     vpd  0   0;  %State 80 Check if Right Poke 27 Valid
   81   81   81   81   81   81   512    lvd l1vid 0; %State 81 Give Left Reward
   82   82   82   82   82   82   512    rvd r1vid 0;]%State 82 Give Right Reward
%End Poke 27

   state_transition_matrix{28}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   81   81   82   81   83   81   81     180  0   0;  %State 81 Is Poke 28 Left or Right?
   82   81   82   81   83   81   84     vpd  0   0;  %State 82 Check if Left Poke 28 Valid
   83   81   82   81   83   81   85     vpd  0   0;  %State 83 Check if Right Poke 28 Valid
   84   84   84   84   84   84   512    lvd l1vid 0; %State 84 Give Left Reward
   85   85   85   85   85   85   512    rvd r1vid 0;]%State 85 Give Right Reward
%End Poke 28

   state_transition_matrix{29}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   84   84   85   84   86   84   84     180  0   0;  %State 84 Is Poke 29 Left or Right?
   85   84   85   84   86   84   87     vpd  0   0;  %State 85 Check if Left Poke 29 Valid
   86   85   86   85   86   84   88     vpd  0   0;  %State 86 Check if Right Poke 29 Valid
   87   87   87   87   87   87   512    lvd l1vid 0; %State 87 Give Left Reward
   88   88   88   88   88   88   512    rvd r1vid 0;]%State 88 Give Right Reward
%End Poke 29

   state_transition_matrix{30}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   87   87   88   87   89   87   87     180  0   0;  %State 87 Is Poke 30 Left or Right?
   88   87   88   87   89   87   90     vpd  0   0;  %State 88 Check if Left Poke 30 Valid
   89   87   88   87   89   87   91     vpd  0   0;  %State 89 Check if Right Poke 31 Valid
   90   90   90   90   90   90   512    lvd l1vid 0; %State 90 Give Left Reward
   91   91   91   91   91   91   512    rvd r1vid 0;]%State 91 Give Right Reward
%End Poke 30

   state_transition_matrix{31}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   90   90   91   90   92   90   90     180  0   0;  %State 90 Is Poke 31 Left or Right?
   91   90   91   90   92   90   93     vpd  0   0;  %State 91 Check if Left Poke 31 Valid
   92   90   91   90   92   90   94     vpd  0   0;  %State 92 Check if Right Poke 31 Valid
   93   93   93   93   93   93   512    lvd l1vid 0; %State 93 Give Left Reward
   94   94   94   94   94   94   512    rvd r1vid 0;]%State 94 Give Left Reward
%End Poke 31

   state_transition_matrix{32}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   93   93   94   93   95   93   93     180  0   0;  %State 93 Is Poke 32 Left or Right?
   94   93   94   93   95   93   96     vpd  0   0;  %State 94 Check if Left Poke 32 Valid
   95   93   94   93   95   93   97     vpd  0   0;  %State 95 Check if Right Poke 35 Valid
   96   96   96   96   96   96   512    lvd l1vid 0; %State 96 Give Left Reward
   97   97   97   97   97   97   512    rvd r1vid 0;]%State 97 Give Left Reward
%End Poke 32

   state_transition_matrix{33}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   96   96   97   96   98   96   96     180  0   0;  %State 96 Is Poke 33 Left or Right?
   97   96   97   96   98   96   99     vpd  0   0;  %State 97 Check if Left Poke 33 Valid
   98   96   97   96   98   96  100     vpd  0   0;  %State 98 Check if Right Poke 33 Valid
   99   99   99   99   99   99  512     lvd l1vid 0; %State 99 Give Left Reward
   100 100  100  100  100  100  512     rvd r1vid 0;]%State 100 Give Right Reward
%End Poke 33

   state_transition_matrix{34}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   99   99  100   99  101   99   99     180  0   0;  %State 99 Is Poke 34 Left or Right?
   100  99  100   99  101   99  102     vpd  0   0;  %State 100 Check if Left Poke 34 Valid
   101  99  100   99  101   99  103     vpd  0   0;  %State 101 Check if Right Poke 34 Valid
   102 102  102  102  102  102  512     lvd l1vid 0; %State 102 Give Left Reward
   103 103  103  103  103  103  512     rvd r1vid 0;]%State 103 Give Right Reward
%End Poke 34


   state_transition_matrix{35}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   102 102  103  102  104  102  102     180  0   0;  %State 102 Is Poke 35 Left or Right?
   103 102  103  102  104  102  105     vpd  0   0;  %State 103 Check if Left Poke 35 Valid
   104 102  103  102  104  102  106     vpd  0   0;  %State 104 Check if Right Poke 35 Valid
   105 105  105  105  105  105  512     lvd l1vid 0; %State 105 Give Left Reward
   106 106  106  106  106  106  512     rvd r1vid 0;]%State 106 Give Right Reward
%End Poke 35




   state_transition_matrix{36}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   105 105  106  105  107  105  105     180  0   0;  %State 105 Is Poke 36 Left or Right?
   106 105  106  105  107  105  108     vpd  0   0;  %State 106 Check if Left Poke 36 Valid
   107 105  106  105  107  105  109     vpd  0   0;  %State 107 Check if Right Poke 36 Valid
   108 108  108  108  108  108  512     lvd l1vid 0; %State 108 Give Left Reward
   109 109  109  109  109  109  512     rvd r1vid 0;]%State 109 Give Right Reward
%End Poke 36

   state_transition_matrix{37}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   108 108  109  108  110  108  108     180  0   0;  %State 108 Is Poke 37 Left or Right?
   109 108  109  108  110  108  111     vpd  0   0;  %State 109 Check if Left Poke 37 Valid
   110 108  109  108  110  108  112     vpd  0   0;  %State 110 Check if Right Poke 37 Valid
   111 111  111  111  111  111  512     lvd l1vid 0; %State 111 Give Left Reward
   112 112  112  112  112  112  512     rvd r1vid 0;]%State 112 Give Right Reward
%End Poke 37

   state_transition_matrix{38}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   111 111  112  111  113  111  111     180  0   0;  %State 111 Is Poke 38 Left or Right?
   112 111  112  111  113  111  114     vpd  0   0;  %State 112 Check if Left Poke 38 Valid
   113 111  112  111  113  111  115     vpd  0   0;  %State 113 Check if Right Poke 38 Valid
   114 114  114  114  114  114  512     lvd l1vid 0; %State 114 Give Left Reward
   115 115  115  115  115  115  512     rvd r1vid 0;]%State 115 Give Right Reward
%End Poke 38

   state_transition_matrix{39}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   114 114  115  114  116  114  114     180  0   0;  %State 114 Is Poke 39 Left or Right?
   115 114  115  114  116  114  117     vpd  0   0;  %State 115 Check if Left Poke 39 Valid
   116 114  115  114  116  114  118     vpd  0   0;  %State 116 Check if Right Poke 39 Valid
   117 117  117  117  117  117  512     lvd l1vid 0; %State 117 Give Left Reward
   118 118  118  118  118  118  512     rvd r1vid 0;]%State 118 Give Right Reward
%End Poke 39

   state_transition_matrix{40}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   117 117  118  117  119  117  117     180  0   0;  %State 117 Is Poke 40 Left or Right?
   118 117  118  117  119  117  120     vpd  0   0;  %State 118 Check if Left Poke 40 Valid
   119 117  118  117  119  117  121     vpd  0   0;  %State 119 Check if Right Poke 40 Valid
   120 120  120  120  120  120  512     lvd l1vid 0; %State 120 Give Left Reward
   121 121  121  121  121  121  512     rvd r1vid 0;]%State 121 Give Right Reward
%End Poke 40

   state_transition_matrix{41}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   120 120  121  120  122  120  120     180  0   0;  %State 120 Is Poke 41 Left or Right?
   121 120  121  120  122  120  123     vpd  0   0;  %State 121 Check if Left Poke 41 Valid
   122 120  121  120  122  120  124     vpd  0   0;  %State 122 Check if Right Poke 41 Valid
   123 123  123  123  123  123  512     lvd l1vid 0; %State 123 Give Left Reward
   124 124  124  124  124  124  512     rvd r1vid 0;]%State 124 Give Right Reward
%End Poke 41

   state_transition_matrix{42}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   123 123  124  123  125  123  123     180  0   0;  %State 123 Is Poke 42 Left or Right?
   124 123  124  123  125  123  126     vpd  0   0;  %State 124 Check if Left Poke 42 Valid
   125 123  124  123  125  123  127     vpd  0   0;  %State 125 Check if Right Poke 42 Valid
   126 126  126  126  126  126  512     lvd l1vid 0; %State 126 Give Left Reward
   127 127  127  127  127  127  512     rvd r1vid 0;]%State 127 Give Right Reward
%End Poke 42

   state_transition_matrix{43}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   126 126  127  126  128  126  126     180  0   0;  %State 126 Is Poke 43 Left or Right?
   127 126  127  126  128  126  129     vpd  0   0;  %State 127 Check if Left Poke 43 Valid
   128 126  127  126  128  126  130     vpd  0   0;  %State 128 Check if Right Poke 43 Valid
   129 129  129  129  129  129  512     lvd l1vid 0; %State 129 Give Left Reward
   130 130  130  130  130  130  512     rvd r1vid 0;]%State 130 Give Right Reward
%End Poke 43

   state_transition_matrix{44}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   129 129  130  129  131  129  129     180  0   0;  %State 129 Is Poke 44 Left or Right?
   130 129  130  129  131  129  132     vpd  0   0;  %State 130 Check if Left Poke 44 Valid
   131 129  130  129  131  129  133     vpd  0   0;  %State 131 Check if Right Poke 44 Valid
   132 132  132  132  132  132  512     lvd l1vid 0; %State 132 Give Left Reward
   133 133  133  133  133  133  512     rvd r1vid 0;] %State 133 Give Right Reward
%End Poke 44

   state_transition_matrix{45}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   132 132  133  132  134  132  132     180  0   0;  %State 132 Is Poke 45 Left or Right?
   133 132  133  132  134  132  135     vpd  0   0;  %State 133 Check if Left Poke 45 Valid
   134 132  133  132  134  132  136     vpd  0   0;  %State 134 Check if Right Poke 45 Valid
   135 135  135  135  135  135  512     lvd l1vid 0; %State 135 Give Left Reward
   136 136  136  136  136  136  512     rvd r1vid 0;]%State 136 Give Right Reward
%End Poke 45

   state_transition_matrix{46}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   135 135  136  135  137  135  135     180  0   0;  %State 135 Is Poke 46 Left of Right?
   136 135  136  135  137  135  138     vpd  0   0;  %State 136 Check if Left Poke 46 Valid
   137 135  136  135  137  135  139     vpd  0   0;  %State 137 Check if Right Poke 46 Valid
   138 138  138  138  138  138  512     lvd l1vid 0; %State 138 Give Left Reward
   139 139  139  139  139  139  512     rvd r1vid 0;]%State 139 Give Right Reward
%End Poke 46

   state_transition_matrix{47}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   138 138  139  138  140  138  138     180  0   0;  %State 138 Is Poke 47 Left or Right?
   139 138  139  138  140  138  141     vpd  0   0;  %State 139 Check if Left Poke 47 Valid
   140 138  139  138  140  138  142     vpd  0   0;  %State 140 Check if Right Poke 47 Valid
   141 141  141  141  141  141  512     lvd l1vid 0; %State 141 Give Left Reward
   142 142  142  142  142  142  512     rvd r1vid 0;]%State 142 Give Right Reward
%End Poke 47

   state_transition_matrix{48}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   141 141  142  141  143  141  141     180  0   0;  %State 141 Is Poke 48 Left or Right?
   142 141  142  141  143  141  144     vpd  0   0;  %State 142 Check if Left Poke 48 Valid
   143 141  142  141  143  141  145     vpd  0   0;  %State 143 Check if Right Poke 48 Valid
   144 144  144  144  144  144  512     lvd l1vid 0; %State 144 Give Left Reward
   145 145  145  145  145  145  512     rvd r1vid 0;]%State 145 Give Right Reward
%End Poke 48

   state_transition_matrix{49}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   144 144  145  144  146  144  144     180  0   0;  %State 144 Is Poke 49 Left or Right?
   145 144  145  144  146  144  147     vpd  0   0;  %State 145 Check if Left Poke 49 Valid
   146 144  145  144  146  144  148     vpd  0   0;  %State 146 Check if Left Poke 49 Valid
   147 147  147  147  147  147  512     lvd l1vid 0; %State 147 Give Left Reward
   148 148  148  148  148  148  512     rvd r1vid 0;]%State 148 Give Right Reward
%End Poke 49


   state_transition_matrix{50}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   147 147  148  147  149  147  147     180  0   0;  %State 147 Is Poke 50 Left or Right?
   148 147  148  147  149  147  150     vpd  0   0;  %State 148 Check if Left Poke 50 Valid
   149 147  148  147  149  147  151     vpd  0   0;  %State 149 Check if Right Poke 50 Valid
   150 150  150  150  150  150  512     lvd l1vid 0; %State 150 Give Left Reward
   151 151  151  151  151  151  512     rvd r1vid 0;]%State 151 Give Right Reward
%End Poke 50

   state_transition_matrix{51}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   150 150  151  150  152  150  150     180  0   0;  %State 150 Is Poke 51 Left or Right?
   151 150  151  150  152  150  153     vpd  0   0;  %State 151 Check if Left Poke 51 Valid
   152 150  151  150  152  150  154     vpd  0   0;  %State 152 Check if Right Poke 51 Valid
   153 153  153  153  153  153  512     lvd l1vid 0; %State 153 Give Left Reward
   154 154  154  154  154  154  512     rvd r1vid 0;]%state 154 Give Right Reward
%End Poke 51

   state_transition_matrix{52}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   153 153  154  153  155  153  153     180  0   0;  %State 153 Is Poke 52 Left or Right?
   154 153  154  153  155  153  156     vpd  0   0;  %State 154 Check if Left Poke 52 Valid
   155 153  154  153  155  153  157     vpd  0   0;  %State 155 Check if Right Poke 52 Valid
   156 156  156  156  156  156  512     lvd l1vid 0; %State 156 Give Left Reward
   157 157  157  157  157  157  512     rvd r1vid 0;]%State 157 Give Right Reward
%End Poke 52

   state_transition_matrix{53}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   156 156  157  156  158  156  156     180  0   0;  %State 156 Is Poke 53 Left or Right?
   157 156  157  156  158  156  159     vpd  0   0;  %State 157 Check if Left Poke 53 Valid
   158 156  157  156  158  156  160     vpd  0   0;  %State 158 Check if Right Poke 53 Valid
   159 159  159  159  159  159  512     lvd l1vid 0; %State 159 Give Left Reward
   160 160  160  160  160  160  512     rvd r1vid 0;]%State 160 Give Right Reward
%End Poke 53

   state_transition_matrix{54}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   159 159  160  159  161  159  159     180  0   0;  %State 159 Is Poke 54 Left or Right?
   160 159  160  159  161  159  162     vpd  0   0;  %State 160 Check if Left Poke 54 Valid
   161 159  160  159  161  159  163     vpd  0   0;  %State 161 Check if Right Poke 54 Valid
   162 162  162  162  162  162  512     lvd l1vid 0; %State 162 Give Left Reward
   163 163  163  163  163  163  512     rvd r1vid 0;]%State 163 Give Right Reward
%End Poke 54

   state_transition_matrix{55}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   162 162  163  162  164  162  162     180  0   0;  %State 162 Is Poke 55 Left or Right?
   163 162  163  162  164  162  165     vpd  0   0;  %State 163 Check if Left Poke 55 Valid
   164 162  163  162  164  162  166     vpd  0   0;  %State 164 Check if Right Poke 55 Valid
   165 165  165  165  165  165  512     lvd l1vid 0; %State 165 Give Left Reward
   166 166  166  166  166  166  512     rvd r1vid 0;]%State 166 Give Right Reward
%End Poke 55

   state_transition_matrix{56}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   165 165  166  165  167  165  165     180  0   0;  %State 165 Is Poke 56 Left or Right?
   166 165  166  165  167  165  168     vpd  0   0;  %State 166 Check if Left Poke 56 Valid
   167 165  166  165  167  165  169     vpd  0   0;  %State 167 Check if Right Poke 56 Valid
   168 168  168  168  168  168  512     lvd l1vid 0; %State 168 Give Left Reward
   169 169  169  169  169  169  512     rvd r1vid 0;]%State 169 Give Right Reward
%End Poke 56

   state_transition_matrix{57}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   168 168  169  168  170  168  168     180  0   0;  %State 168 Is Poke 57 Left or Right?
   169 168  169  168  170  168  171     vpd  0   0;  %State 169 Check if Left Poke 57 Valid
   170 168  169  168  170  168  172     vpd  0   0;  %State 170 Check if Right Poke 57 Valid
   171 171  171  171  171  171  512     lvd l1vid 0; %State 171 Give Left Reward
   172 172  172  172  172  172  512     rvd r1vid 0;]%State 172 Give Right Reward
%End Poke 57 

   state_transition_matrix{58}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   171 171  172  171  173  171  171     180  0   0;  %State 171 Is Poke 58 Left or Right?
   172 171  172  171  173  171  174     vpd  0   0;  %State 172 Check if Left Poke 58 Valid
   173 171  172  171  173  171  175     vpd  0   0;  %State 173 Check if Right Poke 58 Valid
   174 174  174  174  174  174  512     lvd l1vid 0; %State 174 Give Left Reward
   175 175  175  175  175  175  512     rvd r1vid 0;]%State 175 Give Right Reward
%End Poke 58

   state_transition_matrix{59}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   174 174  175  174  176  174  174     180  0   0;  %State 174 Is Poke 59 Left or Right?
   175 174  175  174  176  174  177     vpd  0   0;  %State 175 Check if Left Poke 59 Valid
   176 174  175  174  176  174  178     vpd  0   0;  %State 176 Check if Right Poke 59 Valid
   177 177  177  177  177  177  512     lvd l1vid 0; %State 177 Give Left Reward
   178 178  178  178  178  178  512     rvd r1vid 0;]%State 178 Give Right Reward
%End Poke 59

   state_transition_matrix{60}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for release of Poke 59
%End Poke 59
   177 177  178  177  179  177  177     180  0   0;  %State 177 Is Poke 60 Left or Right?
   178 177  178  177  179  177  180     vpd  0   0;  %State 178 Check if Left Poke 60 Valid
   179 177  178  177  179  177  181     vpd  0   0;  %State 179 Check if Right Poke 60 Valid
   180 180  180  180  180  180  512     lvd l1vid 0; %State 180 Give Left Reward
   181 181  181  181  181  181  512     rvd r1vid 0;]%State 181 Give Right Reward
%End Poke 60

   state_transition_matrix{61}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   180 180  181  180  182  180  180     180  0   0;  %State 180 Is Poke 61 Left or Right?
   181 180  181  180  182  180  183     vpd  0   0;  %State 181 Check if Left Poke 61 Valid
   182 180  181  180  182  180  184     vpd  0   0;  %State 182 Check if Right Poke 61 Valid
   183 183  183  183  183  183  512     lvd l1vid 0; %State 183 Give Left Reward
   184 184  184  184  184  184  512     rvd r1vid 0;]%State 184 Give Right Reward
%End Poke 61

   state_transition_matrix{62}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   183 183  184  183  185  183  183     180  0   0;  %State 183 Is Poke 62 Left or Right?
   184 183  184  183  185  183  186     vpd  0   0;  %State 184 Check if Left Poke 62 Valid
   185 183  184  183  185  183  187     vpd  0   0;  %State 185 Check if Right Poke 62 Valid
   186 186  186  186  186  186  512     lvd l1vid 0; %State 186 Give Left Reward
   187 187  187  187  187  187  512     rvd r1vid 0;]%State 187 Give Right Reward
%End Poke 62

   state_transition_matrix{63}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   186 186  187  186  188  186  186     180  0   0;  %State 186 Is Poke 63 Left or Right?
   187 186  187  186  188  186  189     vpd  0   0;  %State 187 Check if Left Poke 63 Valid
   188 186  187  186  188  186  190     vpd  0   0;  %State 188 Check if Right Poke 63 Valid
   189 189  189  189  189  189  512     lvd l1vid 0; %State 189 Give Left Reward
   190 190  190  190  190  190  512     rvd r1vid 0;]%State 190 Give Right Reward
%End Poke 63

   state_transition_matrix{64}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   189 189  190  189  191  189  189     180  0   0;  %State 189 Is Poke 64 Left or Right?
   190 189  190  189  191  189  192     vpd  0   0;  %State 190 Check if Left Poke 64 Valid
   191 189  190  189  191  189  193     vpd  0   0;  %State 191 Check if Right Poke 64 Valid
   192 192  192  192  192  192  512     lvd l1vid 0; %State 192 Give Left Reward
   193 193  193  193  193  193  512     rvd r1vid 0;]%State 193 Give Right Reward
%End Poke 64

   state_transition_matrix{65}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   192 192  193  192  194  192  192     180  0   0;  %State 192 Is Poke 65 Left or Right?
   193 192  193  192  194  192  195     vpd  0   0;  %State 193 Check If Left Poke 65 Valid
   194 192  193  192  194  192  196     vpd  0   0;  %State 194 Check if Right Poke 65 Valid
   195 195  195  195  195  195  512     lvd l1vid 0; %State 195 Give Left Reward
   196 196  196  196  196  196  512     rvd r1vid 0;]%State 196 Give Right Reward
%End Poke 65

    state_transition_matrix{66}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   195 195  196  195  197  195  195     180  0   0;  %State 195 Is Poke 66 Left or Right?
   196 195  196  195  197  195  198     vpd  0   0;  %State 196 Check If left Poke 66 Valid
   197 195  196  195  197  195  199     vpd  0   0;  %State 197 Check if Right Poke 66 Valid
   198 198  198  198  198  198  512     lvd l1vid 0; %State 198 Give Left Reward
   199 199  199  199  199  199  512     rvd r1vid 0;]%State 199 Give Right Reward
%End Poke 66

    state_transition_matrix{67}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   198 198  199  198  200  198  198     180  0   0;  %State 198 Is Poke 67 Left or Right?
   199 198  199  198  200  198  201     vpd  0   0;  %State 199 Check if Left Poke 67 Valid
   200 198  199  198  200  198  202     vpd  0   0;  %State 200 Check if Right Poke 67 Valid
   201 201  201  201  201  201  512     lvd l1vid 0; %State 201 Give Left Reward
   202 202  202  202  202  202  512     rvd r1vid 0;]%State 202 Give Right Reward
%End Poke 67

    state_transition_matrix{68}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   201 201  202  201  203  201  201     180  0   0;  %State 201 Is Poke 68 Left or Right?
   202 201  202  201  203  201  204     vpd  0   0;  %State 202 Check if Left Poke 68 Valid
   203 201  202  201  203  201  205     vpd  0   0;  %State 203 Check if Right Poke 68 Valid
   204 204  204  204  204  204  512     lvd l1vid 0; %State 204 Give Left Reward
   205 205  205  205  205  205  512     rvd r1vid 0;]%State 205 Give Right Reward
%End Poke 68

    state_transition_matrix{69}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   204 204  205  204  206  204  204     180  0   0;  %State 204 Is Poke 69 Left or Right?
   205 204  205  204  206  204  207     vpd  0   0;  %State 205 Check if Left Poke 69 Valid
   206 204  205  204  206  204  208     vpd  0   0;  %State 206 Check if Right Poke 69 Valid
   207 207  207  207  207  207  512     lvd l1vid 0; %State 207 Give Left Reward
   208 208  208  208  208  208  512     rvd r1vid 0;]%State 208 Give Right Reward
%End Poke 69

    state_transition_matrix{70}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   207 207  208  207  209  207  207     180  0   0;  %State 207 Is Poke 70 Left or Right?
   208 207  208  207  209  207  210     vpd  0   0;  %State 208 Check if Left Poke 70 Valid
   209 207  208  207  209  207  211     vpd  0   0;  %Staet 209 Check if Right Poke 70 Valid
   210 210  210  210  210  210  512     lvd l1vid 0; %State 210 Give Left Reward
   211 211  211  211  211  211  512     rvd r1vid 0;]%State 211 Give Right Reward
%End Poke 70

    state_transition_matrix{71}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Waif for Release of Poke 70 
%End Poke 70
   210 210  211  210  212  210  210     180  0   0;  %State 210 Is Poke 71 Left or Right?
   211 210  211  210  212  210  213     vpd  0   0;  %State 211 Check if Left Poke 71 Valid
   212 210  211  210  212  210  214     vpd  0   0;  %State 212 Check if Right Poke 71 Valid
   213 213  213  213  213  213  512     lvd l1vid 0; %State 213 Give Left Reward
   214 214  214  214  214  214  512     lvd r1vid 0;]%State 214 Give Right Reward
%End Poke 71

    state_transition_matrix{72}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   213 213  214  213  215  213  213     180  0   0;  %State 213 Is Poke 72 Left or Right?
   214 213  214  213  215  213  216     vpd  0   0;  %State 214 Check if Left Poke 72 Valid
   215 213  214  213  215  213  217     vpd  0   0;  %State 215 Check if Right Poke 72 Valid 
   216 216  216  216  216  216  512     lvd l1vid 0; %State 216 Give Left Reward 
   217 217  217  217  217  217  512     rvd r1vid 0;]%State 217 Give Right Reward 
%End Poke 72

    state_transition_matrix{73}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   216 216  217  216  218  216  216     180  0   0;  %Staet 216 Is Poke 73 Left or Right?
   217 216  217  216  218  216  219     vpd  0   0;  %State 217 Check if Left Poke 73 Valid
   218 216  217  216  218  216  220     vpd  0   0;  %State 218 Check if Right Poke 73 Valid
   219 219  219  219  219  219  512     lvd l1vid 0; %State 219 Give Left Reward
   220 220  220  220  220  220  512     rvd r1vid 0;]%State 220 Give Right Reward
%End Poke 73

    state_transition_matrix{74}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   219 219  220  219  221  219  219     180  0   0;  %State 219 Is Poke 74 Left or Right?
   220 219  220  219  221  219  222     vpd  0   0;  %State 220 Check if Left Poke 74 Valid
   221 219  220  219  221  219  223     vpd  0   0;  %State 221 Check if Right Poke 74 Valid
   222 222  222  222  222  222  512     lvd l1vid 0; %State 222 Give Left Reward
   223 223  223  223  223  223  512     rvd r1vid 0;]%State 223 Give Right Reward
%End Poke 74 

    state_transition_matrix{75}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   220 219  220  219  220  219  219     180  0   0;  %State 219 Pre-Poke 74
   220 219  220  219  220  219  221     vpd  0   0;  %State 220 Check if Poke 74 Valid
   221 222  221  222  221  222  221     180  0   0;  %State 221 Wait for Release of Poke 74
%End Poke 74 
   222 222  223  222  224  222  222     180  0   0;  %State 222 Is Poke 75 Left or Right?
   223 222  223  222  224  222  225     vpd  0   0;  %State 223 Check if Left Poke 75 Valid
   224 222  223  222  224  222  226     vpd  0   0;  %State 224 Check if Right Poke 75 Valid
   225 225  225  225  225  225  512     lvd l1vid 0; %State 225 Give Left Reward
   226 226  226  226  226  226  512     rvd r1vid 0;]%State 226 Give Right Reward
%End Poke 75 

    state_transition_matrix{76}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   220 219  220  219  220  219  219     180  0   0;  %State 219 Pre-Poke 74
   220 219  220  219  220  219  221     vpd  0   0;  %State 220 Check if Poke 74 Valid
   221 222  221  222  221  222  221     180  0   0;  %State 221 Wait for Release of Poke 74
%End Poke 74 
   223 222  223  222  223  222  222     180  0   0;  %State 222 Pre-Poke 75
   223 222  223  222  223  222  224     vpd  0   0;  %State 223 Check if Poke 75 Valid
   224 225  224  225  224  225  224     180  0   0;  %State 224 Wait for Release of Poke 75 
%End Poke 75 
   225 225  226  225  227  225  225     180  0   0;  %State 225 Is Poke 76 Left or Right?
   226 225  226  225  227  225  228     vpd  0   0;  %State 226 Check if Left Poke 76 Valid
   227 225  226  225  227  225  229     vpd  0   0;  %State 227 Check if Right Poke 76 Valid
   228 228  228  228  228  228  512     lvd l1vid 0; %State 228 Give Left Reward
   229 229  229  229  229  229  512     rvd r1vid 0;]%State 229 Give Right Reward
%End Poke 76 

    state_transition_matrix{77}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   220 219  220  219  220  219  219     180  0   0;  %State 219 Pre-Poke 74
   220 219  220  219  220  219  221     vpd  0   0;  %State 220 Check if Poke 74 Valid
   221 222  221  222  221  222  221     180  0   0;  %State 221 Wait for Release of Poke 74
%End Poke 74 
   223 222  223  222  223  222  222     180  0   0;  %State 222 Pre-Poke 75
   223 222  223  222  223  222  224     vpd  0   0;  %State 223 Check if Poke 75 Valid
   224 225  224  225  224  225  224     180  0   0;  %State 224 Wait for Release of Poke 75 
%End Poke 75 
   226 225  226  225  226  225  225     180  0   0;  %State 225 Pre-Poke 76 
   226 225  226  225  226  225  227     vpd  0   0;  %State 226 Check if Poke 76 Valid
   227 228  227  228  227  228  277     180  0   0;  %State 227 Wait for Release of Poke 76
%End Poke 76 
   228 228  229  228  230  228  228     180  0   0;  %Staet 228 Is Poke 77 Left or Right?
   229 228  229  228  230  228  231     vpd  0   0;  %State 229 Check if Left Poke 77 Valid
   230 228  229  228  230  228  232     vpd  0   0;  %State 230 Check if Right Poke 77 Valid
   231 231  231  231  231  231  512     lvd l1vid 0; %State 231 Give Left Reward
   232 232  232  232  232  232  512     rvd r1vid 0;]%State 232 Give Right Reward
%End Poke 77

    state_transition_matrix{78}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   220 219  220  219  220  219  219     180  0   0;  %State 219 Pre-Poke 74
   220 219  220  219  220  219  221     vpd  0   0;  %State 220 Check if Poke 74 Valid
   221 222  221  222  221  222  221     180  0   0;  %State 221 Wait for Release of Poke 74
%End Poke 74 
   223 222  223  222  223  222  222     180  0   0;  %State 222 Pre-Poke 75
   223 222  223  222  223  222  224     vpd  0   0;  %State 223 Check if Poke 75 Valid
   224 225  224  225  224  225  224     180  0   0;  %State 224 Wait for Release of Poke 75 
%End Poke 75 
   226 225  226  225  226  225  225     180  0   0;  %State 225 Pre-Poke 76 
   226 225  226  225  226  225  227     vpd  0   0;  %State 226 Check if Poke 76 Valid
   227 228  227  228  227  228  277     180  0   0;  %State 227 Wait for Release of Poke 76
%End Poke 76 
   229 228  229  228  229  228  228     180  0   0;  %State 228 Pre-Poke 77
   229 228  229  228  229  228  230     vpd  0   0;  %State 229 Check if Poke 77 Valid
   230 231  230  231  230  231  230     180  0   0;  %State 230 Wait for Release of Poke 77
%End Poke 77
   231 231  232  231  233  231  231     180  0   0;  %State 231 Is Poke 78 Left or Right?
   232 231  232  231  233  231  234     vpd  0   0;  %State 232 Check if Left Poke 78 Valid
   233 231  232  231  233  231  235     vpd  0   0;  %State 233 Check if Right Poke 78 Valid
   234 234  234  234  234  234  512     lvd l1vid 0; %State 234 Give Left Reward
   235 235  235  235  235  235  512     rvd r1vid 0;]%State 235 Give Right Reward
%End Poke 78

    state_transition_matrix{79}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   220 219  220  219  220  219  219     180  0   0;  %State 219 Pre-Poke 74
   220 219  220  219  220  219  221     vpd  0   0;  %State 220 Check if Poke 74 Valid
   221 222  221  222  221  222  221     180  0   0;  %State 221 Wait for Release of Poke 74
%End Poke 74 
   223 222  223  222  223  222  222     180  0   0;  %State 222 Pre-Poke 75
   223 222  223  222  223  222  224     vpd  0   0;  %State 223 Check if Poke 75 Valid
   224 225  224  225  224  225  224     180  0   0;  %State 224 Wait for Release of Poke 75 
%End Poke 75 
   226 225  226  225  226  225  225     180  0   0;  %State 225 Pre-Poke 76 
   226 225  226  225  226  225  227     vpd  0   0;  %State 226 Check if Poke 76 Valid
   227 228  227  228  227  228  277     180  0   0;  %State 227 Wait for Release of Poke 76
%End Poke 76 
   229 228  229  228  229  228  228     180  0   0;  %State 228 Pre-Poke 77
   229 228  229  228  229  228  230     vpd  0   0;  %State 229 Check if Poke 77 Valid
   230 231  230  231  230  231  230     180  0   0;  %State 230 Wait for Release of Poke 77
%End Poke 77
   232 231  232  231  232  231  231     180  0   0;  %State 231 Pre-Poke 78
   232 231  232  231  232  231  233     vpd  0   0;  %State 232 Check if Poke 78 Valid
   233 234  233  234  233  234  233     180  0   0;  %State 233 Wait for Release of Poke 78
%End Poke 78
   234 234  235  234  236  234  234     180  0   0;  %State 234 Is Poke 79 Left or Right?
   235 234  235  234  236  234  237     vpd  0   0;  %State 235 Check if Left Poke 79 Valid
   236 234  235  234  236  234  238     vpd  0   0;  %State 236 Check if Right Poke 79 Valid
   237 237  237  237  237  237  512     lvd l1vid 0; %State 237 Give Left Reward
   238 238  238  238  238  238  512     rvd r1vid 0;]%State 238 Give Right Reward
%End Poke 79

    state_transition_matrix{80}= [...
% Cin  Cout Lin  Lout Rin Rout Timeup Timer DIO A0    
   1    0    1    0    1    0    0      180  0   0;  %State 0 Pre-Poke
   1    0    1    0    1    0    2      vpd  0   0;  %State 1 Check if Valid Poke
   2    3    2    3    2    3    2      180  0   0;  %State 2 Wait for Release of Poke
%End Poke 1
   4    3    4    3    4    3    3      180  0   0;  %State 3 Pre-Poke 2
   4    3    4    3    4    3    5      vpd  0   0;  %State 4 Check if Poke 2 Valid
   5    6    5    6    5    6    5      180  0   0;  %State 5 Wait for Release of Poke 2 
%End Poke 2 
   7    6    7    6    7    6    6      180  0   0;  %State 6 Pre-Poke 3
   7    6    7    6    7    6    8      vpd  0   0;  %State 7 Check if Poke 3 Valid 
   8    9    8    9    8    9    8      180  0   0;  %State 8 Wait for Release of Poke 3 
%End Poke 3 
   10   9    10   9    10   9    9      180  0   0;  %State 9 Pre-Poke 4
   10   9    10   9    10   9    11     vpd  0   0;  %State 10 Check if Poke 4 Valid
   11   12   11   12   11   12   11     180  0   0;  %State 11 Wait for Release of Poke 4 
%End Poke 4
   13   12   13   12   13   12   12     180  0   0;  %State 12 Pre-Poke 5
   13   12   13   12   13   12   14     vpd  0   0;  %State 13 Check if Poke 5 Valid
   14   15   14   15   14   15   14     180  0   0;  %State 14 Wait for Release of Poke 5
%End Poke 5
   16   15   16   15   16   15   15     180  0   0;  %State 15 Pre-Poke 6
   16   15   16   15   16   15   17     vpd  0   0;  %State 16 Check if Poke 6 Valid
   17   18   17   18   17   18   17     180  0   0;  %State 17 Wait for Release of Poke 6
%End Poke 6
   19   18   19   18   19   18   18     180  0   0;  %State 18 Pre-Poke 7
   19   18   19   18   19   18   20     vpd  0   0;  %State 19 Check if Poke 7 Valid
   20   21   20   21   20   21   20     180  0   0;  %State 20 Wait for Release of Poke 7
%End Poke 7
   22   21   22   21   22   21   21     180  0   0;  %State 21 Pre-Poke 8
   22   21   22   21   22   21   23     vpd  0   0;  %State 22 Check if Poke 8 Valid
   23   24   23   24   23   24   23     180  0   0;  %State 23 Wait for Release of Poke 8
%End Poke 8
   25   24   25   24   25   24   24     180  0   0;  %State 24 Pre-Poke 9
   25   24   25   24   25   24   26     vpd  0   0;  %State 25 Check if Poke 9 Valid
   26   27   26   27   26   27   26     180  0   0;  %State 26 Wait for Release of Poke 9
%End Poke 9
   28   27   28   27   28   27   27     180  0   0;  %State 27 Pre-Poke 10
   28   27   28   27   28   27   29     vpd  0   0;  %State 28 Check if Poke 10 Valid
   29   30   29   30   29   30   29     180  0   0;  %State 29 Wait for Release of Poke 10
%End Poke 10
   31   30   31   30   31   30   30     180  0   0;  %State 30 Pre-Poke 11
   31   30   31   30   31   30   32     vpd  0   0;  %State 31 Check if Poke 11 Valid
   32   33   32   33   32   33   32     180  0   0;  %State 32 Wait for Release of Poke 11
%End Poke 11
   34   33   34   33   34   33   33     180  0   0;  %State 33 Pre-Poke 12
   34   33   34   33   34   33   35     vpd  0   0;  %State 34 Check if Poke 12 Valid
   35   36   35   36   35   36   35     180  0   0;  %State 35 Wait for Release of Poke 12
%End Poke 12
   37   36   37   36   37   36   36     180  0   0;  %State 36 Pre-Poke 13
   37   36   37   36   37   36   38     vpd  0   0;  %State 37 Check if Poke 13 Valid
   38   39   38   39   38   39   38     180  0   0;  %State 38 Wait for Release of Poke 13
%End Poke 13
   40   39   40   39   40   39   39     180  0   0;  %State 39 Pre-Poke 14
   40   39   40   39   40   39   41     vpd  0   0;  %State 40 Check if Poke 14 Valid
   41   42   41   42   41   42   41     180  0   0;  %State 41 Wait for Release of Poke 14
%End Poke 14
   43   42   43   42   43   42   42     180  0   0;  %State 42 Pre-Poke 15
   43   42   43   42   43   42   44     vpd  0   0;  %State 43 Check if Poke 15 Valid
   44   45   44   45   44   45   44     180  0   0;  %State 44 Wait for Release of Poke 15
%End Poke 15
   46   45   46   45   46   45   45     180  0   0;  %State 45 Pre-Poke 16
   46   45   46   45   46   45   47     vpd  0   0;  %State 46 Check if Poke 16 Valid
   47   48   47   48   47   48   47     180  0   0;  %State 47 Wait for Relase of Poke 16
%End Poke 16
   49   48   49   48   49   48   48     180  0   0;  %State 48 Pre-Poke 17
   49   48   49   48   49   48   50     vpd  0   0;  %State 49 Check if Poke 17 Valid
   50   51   50   51   50   51   50     180  0   0;  %State 50 Wait for Release of Poke 17
%End Poke 17
   52   51   52   51   52   51   51     180  0   0;  %State 51 Pre-Poke 18
   52   51   52   51   52   51   53     vpd  0   0;  %State 52 Check if Poke 18 Valid
   53   54   53   54   53   54   54     180  0   0;  %State 53 Wait for Release of Poke 18
%End Poke 18
   55   54   55   54   55   54   54     180  0   0;  %State 54 Pre-Poke 19
   55   54   55   54   55   54   56     vpd  0   0;  %State 55 Check if Poke 19 Valid
   56   57   56   57   56   57   56     180  0   0;  %State 56 Wait for Relase of Poke 19
%End Poke 19 
   58   57   58   57   58   57   57     180  0   0;  %State 57 Pre-Poke 20
   58   57   58   57   58   57   59     vpd  0   0;  %State 58 Check if Poke 20 Valid
   59   60   59   60   59   60   59     180  0   0;  %State 59 Wait for Release of Poke 20
%End Poke 20
   61   60   61   60   61   60   60     180  0   0;  %State 60 Pre-Poke 21
   61   60   61   60   61   60   62     vpd  0   0;  %State 61 Check if Poke 21 Valid
   62   63   62   63   62   63   62     180  0   0;  %State 62 Wait for Release of Poke 21
%End Poke 21
   64   63   64   63   64   63   63     180  0   0;  %State 63 Pre-Poke 22
   64   63   64   63   64   63   65     vpd  0   0;  %State 64 Check if Poke 22 Valid
   65   66   65   66   65   66   65     180  0   0;  %State 65 Wait for Release of Poke 22
%End Poke 22
   67   66   67   66   67   66   66     180  0   0;  %State 66 Pre-Poke 23
   67   66   67   66   67   66   68     vpd  0   0;  %State 67 Check if Poke 23 Valid
   68   69   68   69   68   69   68     180  0   0;  %State 68 Wait for Release of Poke 23
%End Poke 23
   70   69   70   69   70   69   69     180  0   0;  %State 69 Pre-Poke 24
   70   69   70   69   70   69   71     vpd  0   0;  %State 70 Check if Poke 24 Valid
   71   72   71   72   71   72   71     180  0   0;  %State 71 Wait for Release of Poke 24
%End Poke 24
   73   72   73   72   73   72   72     180  0   0;  %State 72 Pre-Poke 25
   73   72   73   72   73   72   74     vpd  0   0;  %State 73 Check if Poke 25 Valid
   74   75   74   75   74   75   74     180  0   0;  %State 74 Wait for Release of Poke 25
%End Poke 25
   76   75   76   75   76   75   75     180  0   0;  %State 75 Pre-Poke 26
   76   75   76   75   76   75   77     vpd  0   0;  %State 76 Check if Poke 26 Valid
   77   78   77   78   77   78   77     180  0   0;  %State 77 Wait for Release of Poke 26
%End Poke 26
   79   78   79   78   79   78   78     180  0   0;  %State 78 Pre-Poke 27
   79   78   79   78   79   78   80     vpd  0   0;  %State 79 Check if Poke 27 Valid
   80   81   80   81   80   81   80     180  0   0;  %State 80 Wait for Release of Poke 27
%End Poke 27
   82   81   82   81   82   81   81     180  0   0;  %State 81 Pre-Poke 28
   82   81   82   81   82   81   83     vpd  0   0;  %State 82 Check if Poke 28 Valid
   83   84   83   84   83   84   83     180  0   0;  %State 83 Wait for Release of Poke 28
%End Poke 28
   85   84   85   84   85   84   84     180  0   0;  %State 84 Pre-Poke 29
   85   84   85   84   85   84   86     vpd  0   0;  %State 85 Check if Poke 29 Valid
   86   87   86   87   86   87   86     180  0   0;  %State 86 Wait for Release of Poke 29
%End Poke 29
   88   87   88   87   88   87   87     180  0   0;  %State 87 Pre-Poke 30
   88   87   88   87   88   87   89     vpd  0   0;  %State 88 Check if Poke 30 Valid
   89   90   89   90   89   90   89     180  0   0;  %State 89 Wait for Release of Poke 30
%End Poke 30
   91   90   91   90   91   90   90     180  0   0;  %State 90 Pre-Poke 31
   91   90   91   90   91   90   92     vpd  0   0;  %State 91 Check if Poke 31 Valid
   92   93   92   93   92   93   92     180  0   0;  %State 92 Wait for Release of Poke 31
%End Poke 31
   94   93   94   93   94   93   93     180  0   0;  %State 93 Pre-Poke 32
   94   93   94   93   94   93   95     vpd  0   0;  %State 94 Check if Poke 32 Valid
   95   96   95   96   95   96   95     180  0   0;  %State 95 Wait for Release of Poke 32
%End Poke 32
   97   96   97   96   97   96   96     180  0   0;  %State 96 Pre-Poke 33
   97   96   97   96   97   96   98     vpd  0   0;  %State 97 Check if Poke 33 Valid
   98   99   98   99   98   99   98     180  0   0;  %State 98 Wait for Release of Poke 33
%End Poke 33
   100  99  100   99  100   99   99     180  0   0;  %State 99 Pre-Poke 34
   100  99  100   99  100   99  101     vpd  0   0;  %State 100 Check if Poke 34 Valid
   101 102  101  102  101  102  101     180  0   0;  %State 101 Wait for Release of Poke 34
%End Poke 34
   103 102  103  102  103  102  102     180  0   0;  %State 102 Pre-Poke 35
   103 102  103  102  103  102  104     vpd  0   0;  %State 103 Check if Poke 35 Valid
   104 105  104  105  104  105  104     180  0   0;  %State 104 Wait for Release of Poke 35
%End Poke 35
   106 105  106  105  106  105  105     180  0   0;  %State 105 Pre-Poke 36
   106 105  106  105  106  105  107     vpd  0   0;  %State 106 Check if Poke 36 Valid
   107 108  107  108  107  108  107     180  0   0;  %State 107 Wait for Release of Poke 36
%End Poke 36
   109 108  109  108  109  108  108     180  0   0;  %State 108 Pre-Poke 37
   109 108  109  108  109  108  110     vpd  0   0;  %State 109 Check if Poke 37 Valid
   110 111  110  111  110  111  110     180  0   0;  %State 110 Wait for Release of Poke 37
%End Poke 37
   112 111  112  111  112  111  111     180  0   0;  %State 111 Pre-Poke 38
   112 111  112  111  112  111  113     vpd  0   0;  %State 112 Check if Poke 38 Valid
   113 114  113  114  113  114  113     180  0   0;  %State 113 Wait for Release of Poke 38
%End Poke 38
   115 114  115  114  115  114  114     180  0   0;  %State 114 Pre-Poke 39
   115 114  115  114  115  114  116     vpd  0   0;  %State 115 Check if Poke 39 Valid
   116 117  116  117  116  117  116     180  0   0;  %State 116 Wait for Release of Poke 39
%End Poke 39
   118 117  118  117  118  117  117     180  0   0;  %State 117 Pre-Poke 40
   118 117  118  117  118  117  119     vpd  0   0;  %State 118 Check if Poke 40 Valid
   119 120  119  120  119  120  119     180  0   0;  %State 119 Wait for Release of Poke 40
%End Poke 40
   121 120  121  120  121  120  120     180  0   0;  %State 120 Pre-Poke 41 
   121 120  121  120  121  120  122     vpd  0   0;  %State 121 Check if Poke 41 Valid
   122 123  122  123  122  123  122     180  0   0;  %State 122 Wait for Release of Poke 41
%End Poke 41
   124 123  124  123  124  123  123     180  0   0;  %State 123 Pre-Poke 42
   124 123  124  123  124  123  125     vpd  0   0;  %State 124 Check if Poke 42 Valid
   125 126  125  126  125  126  125     180  0   0;  %State 125 Wait for Release of Poke 42
%End Poke 42
   127 126  127  126  127  126  126     180  0   0;  %State 126 Pre-Poke 43
   127 126  127  126  127  126  128     vpd  0   0;  %State 127 Check if Poke 43 Valid
   128 129  128  129  128  129  128     180  0   0;  %State 128 Wait for Release of Poke 43
%End Poke 43
   130 129  130  129  130  129  129     180  0   0;  %State 129 Pre-Poke 44
   130 129  130  129  130  129  131     vpd  0   0;  %State 130 Check if Poke 44 Valid
   131 132  131  132  131  132  131     180  0   0;  %State 131 Wait for Release of Poke 44
%End Poke 44
   133 132  133  132  133  132  132     180  0   0;  %State 132 Pre-Poke 45
   133 132  133  132  133  132  134     vpd  0   0;  %State 133 Check if Poke 45 Valid
   134 135  134  135  134  135  134     180  0   0;  %State 134 Wait for Release of Poke 45
%End Poke 45
   136 135  136  135  136  135  135     180  0   0;  %State 135 Pre-Poke 46
   136 135  136  135  136  135  137     vpd  0   0;  %State 136 Check if Poke 46 Valid
   137 138  137  138  137  138  137     180  0   0;  %State 137 Wait for Release of Poke 46
%End Poke 46
   139 138  139  138  139  138  138     180  0   0;  %State 138 Pre-Poke 47
   139 138  139  138  139  138  140     vpd  0   0;  %State 139 Check if Poke 47 Valid
   140 141  140  141  140  141  140     180  0   0;  %State 140 Wait for Relase of Poke 47
%End Poke 47
   142 141  142  141  142  141  141     180  0   0;  %State 141 Pre-Poke 48
   142 141  142  141  142  141  143     vpd  0   0;  %State 142 Check if Poke 48 Valid
   143 144  143  144  143  144  143     180  0   0;  %State 143 Wait for Release of Poke 48
%End Poke 48
   145 144  145  144  145  144  144     180  0   0;  %State 144 Pre-Poke 49
   145 144  145  144  145  144  146     vpd  0   0;  %State 145 Check if Poke 49 Valid
   146 147  146  147  146  147  146     180  0   0;  %State 146 Wait for Release of Poke 49
%End Poke 49
   148 147  148  147  148  147  147     180  0   0;  %State 147 Pre-Poke 50
   148 147  148  147  148  147  149     vpd  0   0;  %State 148 Check if Poke 50 Valid
   149 150  149  150  149  150  149     180  0   0;  %State 149 Wait for Release of Poke 50
%End Poke 50
   151 150  151  150  151  150  150     180  0   0;  %State 150 Pre-Poke 51
   151 150  151  150  151  150  152     vpd  0   0;  %State 151 Check if Poke 51 Valid
   152 153  152  153  152  153  152     180  0   0;  %State 152 Wait for Release of Poke 51
%End Poke 51
   154 153  154  153  154  153  153     180  0   0;  %State 153 Pre-Poke 52
   154 153  154  153  154  153  155     vpd  0   0;  %State 154 Check if Poke 52 Valid
   155 156  155  156  155  156  155     180  0   0;  %State 155 Wait for Release of Poke 52
%End Poke 52
   157 156  157  156  157  156  156     180  0   0;  %State 156 Pre-Poke 53
   157 156  157  156  157  156  158     vpd  0   0;  %State 157 Check if Poke 53 Valid
   158 159  158  159  158  159  158     180  0   0;  %State 158 Wait for Release of Poke 53 
%End Poke 53
   160 159  160  159  160  159  159     180  0   0;  %State 159 Pre-Poke 54
   160 159  160  159  160  159  161     vpd  0   0;  %State 160 Check if Poke 54 Valid
   161 162  161  162  161  162  161     180  0   0;  %State 161 Wait for Release of Poke 54
%End Poke 54
   163 162  163  162  163  162  162     180  0   0;  %State 162 Pre-Poke 55
   163 162  163  162  163  162  164     vpd  0   0;  %State 163 Check if Poke 55 Valid
   164 165  164  165  164  165  164     180  0   0;  %State 164 Wait for Release of Poke 55
%End Poke 55
   166 165  166  165  166  165  165     180  0   0;  %State 165 Pre-Poke 56
   166 165  166  165  166  165  167     vpd  0   0;  %State 166 Check if Poke 56 Valid
   167 168  167  168  167  168  167     180  0   0;  %State 167 Wait for Release of Poke 56
%End Poke 56
   169 168  169  168  169  168  168     180  0   0;  %State 168 Pre-Poke 57
   169 168  169  168  169  168  168     vpd  0   0;  %State 169 Check if Poke 57 Valid
   170 171  170  171  170  171  170     180  0   0;  %State 170 Wait for Release of Poke 57
%End Poke 57 
   172 171  172  171  172  171  171     180  0   0;  %State 171 Pre-Poke 58
   172 171  172  171  172  171  173     vpd  0   0;  %State 172 Check if Poke 58 Valid
   173 174  173  174  173  174  173     180  0   0;  %State 173 Wait for Release of Poke 58
%End Poke 58
   175 174  175  174  175  174  174     180  0   0;  %State 174 Pre-Poke 59
   175 174  175  174  175  174  176     vpd  0   0;  %State 175 Check if Poke 59 Valid
   176 177  176  177  176  177  176     180  0   0;  %State 176 Wait for Release of Poke 59
%End Poke 59
   178 177  178  177  178  177  177     180  0   0;  %State 177 Pre-Poke 60
   178 177  178  177  178  177  179     vpd  0   0;  %State 178 Check if Poke 60 Valid
   179 180  179  180  179  180  179     180  0   0;  %State 179 Wait for Release of Poke 60
%End Poke 60
   181 180  181  180  181  180  180     180  0   0;  %State 180 Pre-Poke 61
   181 180  181  180  181  180  182     vpd  0   0;  %State 181 Check if Poke 61 Valid
   182 183  182  183  182  183  182     180  0   0;  %State 182 Wait for Release of Poke 61
%End Poke 61
   184 183  184  183  184  183  183     180  0   0;  %State 183 Pre-Poke 62
   184 183  184  183  184  183  185     vpd  0   0;  %State 184 Check if Poke 62 Valid
   185 186  185  186  185  186  185     180  0   0;  %State 185 Wait for Release of Poke 62
%End Poke 62
   187 186  187  186  187  186  186     180  0   0;  %State 186 Pre-Poke 63
   187 186  187  186  187  186  188     vpd  0   0;  %State 187 Check if Poke 63 Valid
   188 189  188  189  188  189  188     180  0   0;  %State 188 Wait for Release of Poke 63
%End Poke 63
   190 189  190  189  190  189  189     180  0   0;  %State 189 Pre-Poke 64
   190 189  190  189  190  189  191     vpd  0   0;  %State 190 Check if Poke 64 Valid
   191 192  191  192  191  192  191     180  0   0;  %State 191 Wait for Release of Poke 64
%End Poke 64
   193 192  193  192  193  192  192     180  0   0;  %State 192 Pre-Poke 65
   193 192  193  192  193  192  194     vpd  0   0;  %State 193 Check if Poke 65 Valid
   194 195  194  195  194  195  194     180  0   0;  %State 194 Wait for Release of Poke 65
%End Poke 65
   196 195  196  195  196  195  195     180  0   0;  %State 195 Pre-Poke 66
   196 195  196  195  196  195  197     vpd  0   0;  %State 196 Check if Poke 66 Valid
   197 198  197  198  197  198  197     180  0   0;  %State 197 Wait for Release of Poke 66
%End Poke 66
   199 198  199  198  199  198  198     180  0   0;  %State 198 Pre-Poke 67
   199 198  199  198  199  198  200     vpd  0   0;  %State 199 Check if Poke 67 Valid
   200 201  200  201  200  201  200     180  0   0;  %State 200 Wait for Release of Poke 67 
%End Poke 67
   202 201  202  201  202  201  201     180  0   0;  %State 201 Pre-Poke 68
   202 201  202  201  202  201  203     vpd  0   0;  %State 202 Check if Poke 68 Valid
   203 204  203  204  203  204  203     180  0   0;  %State 203 Wait for Release of Poke 6
%End Poke 68
   205 204  205  204  205  204  204     180  0   0;  %State 204 Pre-Poke 69
   205 204  205  204  205  204  206     vpd  0   0;  %State 205 Check if Poke 69 Valid
   206 207  206  207  206  207  206     180  0   0;  %State 206 Wait for Release of Poke 69
%End Poke 69
   208 207  208  207  208  207  207     180  0   0;  %State 207 Pre-Poke 70
   208 207  208  207  208  207  209     vpd  0   0;  %State 208 Check if Poke 70 Valid
   209 210  209  210  209  210  209     180  0   0;  %State 209 Wait for Release of Poke 70 
%End Poke 70
   211 210  211  210  211  210  210     180  0   0;  %State 210 Pre-Poke 71
   211 210  211  210  211  210  212     vpd  0   0;  %State 211 Check if Poke 71 Valid
   212 213  212  213  212  213  212     180  0   0;  %State 212 Wait for Release of Poke 71
%End Poke 71
   214 213  214  213  214  213  213     180  0   0;  %State 213 Pre-Poke 72
   214 213  214  213  214  213  215     vpd  0   0;  %State 214 Check if Poke 72 Valid
   215 216  215  216  215  216  215     180  0   0;  %State 215 Wait for Release of Poke 72
%End Poke 72
   217 216  217  216  217  216  216     180  0   0;  %State 216 Pre-Poke 73
   217 216  217  216  217  216  218     vpd  0   0;  %State 217 Check if Poke 73 Valid
   218 219  218  219  218  219  218     180  0   0;  %State 218 Wait for Release of Poke 73
%End Poke 73
   220 219  220  219  220  219  219     180  0   0;  %State 219 Pre-Poke 74
   220 219  220  219  220  219  221     vpd  0   0;  %State 220 Check if Poke 74 Valid
   221 222  221  222  221  222  221     180  0   0;  %State 221 Wait for Release of Poke 74
%End Poke 74 
   223 222  223  222  223  222  222     180  0   0;  %State 222 Pre-Poke 75
   223 222  223  222  223  222  224     vpd  0   0;  %State 223 Check if Poke 75 Valid
   224 225  224  225  224  225  224     180  0   0;  %State 224 Wait for Release of Poke 75 
%End Poke 75 
   226 225  226  225  226  225  225     180  0   0;  %State 225 Pre-Poke 76 
   226 225  226  225  226  225  227     vpd  0   0;  %State 226 Check if Poke 76 Valid
   227 228  227  228  227  228  277     180  0   0;  %State 227 Wait for Release of Poke 76
%End Poke 76 
   229 228  229  228  229  228  228     180  0   0;  %State 228 Pre-Poke 77
   229 228  229  228  229  228  230     vpd  0   0;  %State 229 Check if Poke 77 Valid
   230 231  230  231  230  231  230     180  0   0;  %State 230 Wait for Release of Poke 77
%End Poke 77
   232 231  232  231  232  231  231     180  0   0;  %State 231 Pre-Poke 78
   232 231  232  231  232  231  233     vpd  0   0;  %State 232 Check if Poke 78 Valid
   233 234  233  234  233  234  233     180  0   0;  %State 233 Wait for Release of Poke 78
%End Poke 78
   235 234  235  234  235  234  234     180  0   0;  %State 234 Pre-Poke 79
   235 234  235  234  235  234  236     vpd  0   0;  %State 235 Check if Poke 79 Valid
   236 237  236  237  236  237  236     180  0   0;  %State 236 Wait for Release of Poke 79
%End Poke 79
   237 237  238  237  239  237  237     180  0   0;  %State 237 Is Poke 80 Left or Right?
   238 237  238  237  239  237  240     vpd  0   0;  %State 238 Check if Left Poke 80 Valid
   239 237  238  237  239  237  241     vpd  0   0;  %State 239 Check if Right Poke 80 Valid
   240 240  240  240  240  240  512     lvd l1vid 0; %State 240 Give Left Reward
   241 241  241  241  241  241  512     rvd r1vid 0;]%State 241 Give Right Reward 
out=state_transition_matrix{RewardRatio};


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function plot_ratio
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% prepare axis to plot score
fig=findobj('tag','progressiveratioled');
figure(fig);
ax = findobj(fig,'tag','score_ratio');
if ~isempty(ax)
    axes(ax);
    set(ax,'pos',[.15 .45 .75 .5]);
else
    ax = axes('tag','score_ratio','pos',[.15 .45 .75 .5]);    
end
plot(GetParam(me,'RewardRatio','list'),'.'); hold on
plot(1,NextRewardRatio,'or');
xlabel('rewards');
ylabel('reward ratio');
set(ax,'tag','score_ratio');

% --------------------------------------------------------------------
function update_ratio_plot

Reward = GetParam(me,'Rewards');
RewardRatio=GetParam(me,'RewardRatio','list');
fig=findobj('tag','progressiveratioled');
a = findobj(fig,'tag','score_ratio');
if ~isempty(a)
    axes(a);
    plot(RewardRatio,'.');
    hold on;
    plot(Reward+1,NextRewardRatio,'or');
    hold off;
    xlabel('rewards');
    ylabel('reward ratio');
    set(a,'tag','score_ratio');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
% Simple function for getting the name of this m-file.
out=lower(mfilename);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out = callback
out = [lower(mfilename) ';'];