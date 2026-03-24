function out = operant(varargin)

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
        
        n=n+1;

        InitParam(me,'WaterValveDur','ui','edit','value',0.2,'user',0.2,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'WaterValveDur','label','WaterValvDur');
        InitParam(me,'Left2Port','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*1.6 n*vs hs*.65 vs]);
        SetParamUI(me,'Left2Port','String','Left Port 2','label','');
        InitParam(me,'Right2Port','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.9 n*vs hs*.65 vs]);
        SetParamUI(me,'Right2Port','String','Right Port 2','label','');
         n=n+1;
        InitParam(me,'ValidPokeDur','ui','edit','value',0.1,'user',0.1,'pos',[h n*vs hs*.7 vs]);
        SetParamUI(me,'ValidPokeDur','label','ValidPokeDur');
        InitParam(me,'Left1Port','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*1.6 n*vs hs*.65 vs]);
        SetParamUI(me,'Left1Port','String','Left Port 1','label','');
        InitParam(me,'CenterPort','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.25 n*vs hs*.65 vs]);
        SetParamUI(me,'CenterPort','String','Center Port','label','');    
        InitParam(me,'Right1Port','ui','pushbutton','value',0,'Enable','on','pref',0,'pos',[h+hs*2.9 n*vs hs*.65 vs]);
        SetParamUI(me,'Right1Port','String','Right Port 1','label',''); n=n+1.4;
        
        InitParam(me,'Rewards','ui','disp','value',0,'pos',[h n*vs hs*.7 vs]); 
        SetParamUI(me,'Rewards','label','Rewards');
        % message box
        uicontrol(fig,'tag','message','style','edit',...
            'enable','inact','horiz','left','pos',[h+hs*1.6 n*vs hs*1.95 vs]); n = n+1.4;
        
        TotalReward=80;
        InitParam(me,'TotalReward','value',TotalReward);
        
        % reward schedule (determines ratio that rat can get reward for water pokes)
        ratio = [1 1 1 1 1 1 2 2 2 2 2 3 3 3 3 4 4 4 5 5]; % 'progressive fixed ratio'
        for i = 21: TotalReward 
            ratio(i) = ceil(rand*6);						% 'random ratio'
        end
        
        trial = rem((GetParam('rpbox','trial')-20),60)+21;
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
        plot_ratio;
        update_ratio_plot;
        
    case 'update'
        Event=Getparam('rpbox','event','user');
        for i=1:size(Event,1)
            if Event(i,2)==1
                SetParamUI(me,'CenterPort','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==2
                SetParamUI(me,'CenterPort','BackgroundColor',[0.8 0.8 0.8]);
            elseif Event(i,2)==3
                SetParamUI(me,'Left1Port','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==4
                SetParamUI(me,'Left1Port','BackgroundColor',[0.8 0.8 0.8]);
            elseif Event(i,2)==5
                SetParamUI(me,'Right1Port','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==6
                SetParamUI(me,'Right1Port','BackgroundColor',[0.8 0.8 0.8]);
            elseif Event(i,2)==7
                SetParamUI(me,'Left2Port','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==8
                SetParamUI(me,'Left2Port','BackgroundColor',[0.8 0.8 0.8]);
            elseif Event(i,2)==9
                SetParamUI(me,'Right2Port','BackgroundColor',[0 1 0]);
            elseif Event(i,2)==10
                SetParamUI(me,'Right2Port','BackgroundColor',[0.8 0.8 0.8]);
            else
            end
        end
    case 'state512'
        SetParam(me,'Rewards',GetParam(me,'Rewards')+1);
        update_ratio_plot;
        next_ratio=NextRewardRatio;
        rpbox('send_matrix',state_transition_matrix(next_ratio));
        update_ratio_plot;
        
    case 'left1port'
        wvd=GetParam(me,'WaterValveDur');
        rpbox('bit',log2(l1vid),1);
        pause(wvd);
        rpbox('bit',log2(l1vid),0);
        message(me,['Left Valve 1 Opened ' num2str(wvd) ' Sec'],'cyan');
        
    case 'right1port'
        wvd=GetParam(me,'WaterValveDur');
        rpbox('bit',log2(r1vid),1);
        pause(wvd);
        rpbox('bit',log2(r1vid),0);
        message(me,['Right Valve 1 Opened '  num2str(wvd)  ' Sec'],'cyan');

    case 'left2port'
        wvd=GetParam(me,'WaterValveDur');
        rpbox('bit',log2(l2vid),1);
        pause(wvd);
        rpbox('bit',log2(l2vid),0);
        message(me,['Left Valve 2 Opened ' num2str(wvd) ' Sec'],'cyan');
        
    case 'right2port'
        wvd=GetParam(me,'WaterValveDur');
        rpbox('bit',log2(r2vid),1);
        pause(wvd);
        rpbox('bit',log2(r2vid),0);
        message(me,['Right Valve 2 Opened '  num2str(wvd)  ' Sec'],'cyan');
        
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
% The rows are the states (from Staet 0 upto 32)
% The timer is in unit of seconds, # of columns >= # of states
% DIO output in "word" format, 1=DIO-0_ON, 8=DIO-3_ON (DIO-0~8) 
% AO output in "word" format, 1=AO-1_ON, 3=AO-1,2_ON,  (AO-1,2)
vpd=GetParam(me,'ValidPokeDur');
wvd=GetParam(me,'WaterValveDur');

% these globals are defined in mystartup.m
global left1water right1water left2water right2water;
l1vid = left1water;
r1vid = right1water;
l2vid = left2water;
r2vid = right2water;


state_transition_matrix{1}=[ ...
%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
    0    0   1    0   2    0    3    0    4    0       0    180   0   0;  % State 0 "Pre-State"
    1    0   1    0   2    0    3    0    4    0      20    vpd   0   0;  % State 1 "Left Poke1 in"
    2    0   1    0   2    0    3    0    4    0      21    vpd   0   0;  % State 2 "Right Poke1 in"
    3    0   1    0   2    0    3    0    4    0      22    vpd   0   0;  % State 3 "Left Poke2 in"
    4    0   1    0   2    0    3    0    4    0      23    vpd   0   0;  % State 4 "Right Poke2 in"
    zeros(15,14);
   20   20  20   20  20   20   20   20   20   20      512    wvd l1vid  0;  % State 20 "Valid Poke ==> Water!!! :)"
   21   21  21   21  21   21   21   21   21   21      512    wvd r1vid  0;  % State 21 "Valid Poke ==> Water!!! :)"
   22   22  22   22  22   22   22   22   22   22      512    wvd l2vid  0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23  23   23  23   23   23   23   23   23      512    wvd r2vid  0;];% State 23 "Valid Poke ==> Water!!! :)"

state_transition_matrix{2}=[ ...
%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
    1    0   1    0   1    0    1    0    1    0       0     180   0   0;  % State 0 "Pre-State"
    1    0   1    0   1    0    1    0    1    0       2     vpd   0   0;  % State 1 "1st Poke in"
    2    3   2    3   2    3    2    3    2    3       2     180   0   0;  % State 2 "pre 1st Poke out"
                                                     
    3    3   4    3   5    3    6    3    7    3       3     180   0   0;  % State 3 "pre 2nd Poke in"
    4    3   4    3   5    3    6    3    7    3      20     vpd   0   0;  % State 4 "Left 2nd Poke1 in"
    5    3   4    3   5    3    6    3    7    3      21     vpd   0   0;  % State 5 "Right 2nd Poke1 in"
    6    3   4    3   5    3    6    3    7    3      22     vpd   0   0;  % State 6 "Left 2nd Poke2 in"
    7    3   4    3   5    3    6    3    7    3      23     vpd   0   0;  % State 7 "Right 2nd Poke2 in"
    zeros(12,14);
   20   20  20   20  20   20   20   20   20   20      512    wvd l1vid  0;  % State 20 "Valid Poke ==> Water!!! :)"
   21   21  21   21  21   21   21   21   21   21      512    wvd r1vid  0;  % State 21 "Valid Poke ==> Water!!! :)"
   22   22  22   22  22   22   22   22   22   22      512    wvd l2vid  0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23  23   23  23   23   23   23   23   23      512    wvd r2vid  0;];% State 23 "Valid Poke ==> Water!!! :)"

state_transition_matrix{3}=[ ...
%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
    1    0   1    0   1    0    1    0    1    0       0     180   0   0;  % State 0
    1    0   1    0   1    0    1    0    1    0       2     vpd   0   0;  % State 1
    2    3   2    3   2    3    2    3    2    3       2     180   0   0;  % State 2
    4    3   4    3   4    3    4    3    4    3       3     180   0   0;  % State 3
    4    3   4    3   4    3    4    3    4    3       5     vpd   0   0;  % State 4
    5    6   5    6   5    6    5    6    5    6       5     180   0   0;  % State 5
                                                      
    6    6   7    6   8    6    9    6   10    6       6     180   0   0;  % State 6 "pre 3rd Poke in"
    7    6   7    6   8    6    9    6   10    6      20     vpd   0   0;  % State 7 "Left 3rd Poke1 in"
    8    6   7    6   8    6    9    6   10    6      21     vpd   0   0;  % State 8 "Right 3rd Poke1 in"
    9    6   7    6   8    6    9    6   10    6      22     vpd   0   0;  % State 9 "Left 3rd Poke2 in"
   10    6   7    6   8    6    9    6   10    6      23     vpd   0   0;  % State 10 "Right 3rd Poke2 in"
    zeros(9,14);
   20   20  20   20  20   20   20   20   20   20      512    wvd l1vid  0;  % State 20 "Valid Poke ==> Water!!! :)"
   21   21  21   21  21   21   21   21   21   21      512    wvd r1vid  0;  % State 21 "Valid Poke ==> Water!!! :)"
   22   22  22   22  22   22   22   22   22   22      512    wvd l2vid  0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23  23   23  23   23   23   23   23   23      512    wvd r2vid  0;];% State 23 "Valid Poke ==> Water!!! :)"

state_transition_matrix{4}=[ ...
%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
    1    0   1    0   1    0    1    0    1    0       0     180   0   0;  % State 0
    1    0   1    0   1    0    1    0    1    0       2     vpd   0   0;  % State 1
    2    3   2    3   2    3    2    3    2    3       2     180   0   0;  % State 2   
    4    3   4    3   4    3    4    3    4    3       3     180   0   0;  % State 3
    4    3   4    3   4    3    4    3    4    3       5     vpd   0   0;  % State 4
    5    6   5    6   5    6    5    6    5    6       5     180   0   0;  % State 5
    7    6   7    6   7    6    7    6    7    6       6     180   0   0;  % State 6   
    7    6   7    6   7    6    7    6    7    6       8     vpd   0   0;  % State 7
    8    9   8    9   8    9    8    9    8    9       8     180   0   0;  % State 8
    9    9  10    9  11    9   12    9   13    9       9     180   0   0;  % State 9 "pre 4th Poke in"
   10    9  10    9  11    9   12    9   13    9      20     vpd   0   0;  % State 10 "Left 4th Poke1 in"
   11    9  10    9  11    9   12    9   13    9      21     vpd   0   0;  % State 11 "Right 4th Poke1 in"
   12    9  10    9  11    9   12    9   13    9      22     vpd   0   0;  % State 12 "Left 4th Poke2 in"
   13    9  10    9  11    9   12    9   13    9      23     vpd   0   0;  % State 13 "Right 4th Poke2 in"
    zeros(6,14);
   20   20  20   20  20   20   20   20   20   20      512    wvd l1vid  0;  % State 20 "Valid Poke ==> Water!!! :)"
   21   21  21   21  21   21   21   21   21   21      512    wvd r1vid  0;  % State 21 "Valid Poke ==> Water!!! :)"
   22   22  22   22  22   22   22   22   22   22      512    wvd l2vid  0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23  23   23  23   23   23   23   23   23      512    wvd r2vid  0;];% State 23 "Valid Poke ==> Water!!! :)"

state_transition_matrix{5}=[ ...
%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
    1    0   1    0   1    0   1    0    1     0       0     180   0   0;  % State 0
    1    0   1    0   1    0   1    0    1     0       2     vpd   0   0;  % State 1
    2    3   2    3   2    3   2    3    2     3       2     180   0   0;  % State 2   
    4    3   4    3   4    3   4    3    4     3       3     180   0   0;  % State 3
    4    3   4    3   4    3   4    3    4     3       5     vpd   0   0;  % State 4
    5    6   5    6   5    6   5    6    5     6       5     180   0   0;  % State 5
    7    6   7    6   7    6   7    6    7     6       6     180   0   0;  % State 6   
    7    6   7    6   7    6   7    6    7     6       8     vpd   0   0;  % State 7
    8    9   8    9   8    9   8    9    8     9       8     180   0   0;  % State 8
   10    9   10   9   10   9   10   9    10    9       9     180   0   0;  % State 9   
   10    9   10   9   10   9   10   9    10    9      11     vpd   0   0;  % State 10
   11   12   11   12  11   12  11   12   11    12     11     180   0   0;  % State 11
   12   12  13   12  14   12   15   12   16   12      12     180   0   0;  % State 12 "pre 5th Poke in"
   13   12  13   12  14   12   15   12   16   12      20     vpd   0   0;  % State 13 "Left 5th Poke1 in"
   14   12  13   12  14   12   15   12   16   12      21     vpd   0   0;  % State 14 "Right 5th Poke1 in"
   15   12  13   12  14   12   15   12   16   12      22     vpd   0   0;  % State 15 "Left 5th Poke2 in"
   16   12  13   12  14   12   15   12   16   12      23     vpd   0   0;  % State 16 "Right 5th Poke2 in"
    zeros(3,14);
   20   20  20   20  20   20   20   20   20   20      512    wvd l1vid  0;  % State 20 "Valid Poke ==> Water!!! :)"
   21   21  21   21  21   21   21   21   21   21      512    wvd r1vid  0;  % State 21 "Valid Poke ==> Water!!! :)"
   22   22  22   22  22   22   22   22   22   22      512    wvd l2vid  0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23  23   23  23   23   23   23   23   23      512    wvd r2vid  0;];% State 23 "Valid Poke ==> Water!!! :)"

state_transition_matrix{6}=[ ...
%  Cin Cout Lin Lout Rin Rout Lin2 Lout2 Rin2 Rout2 TimeUp Timer DIO AO  
    1    0   1    0   1    0   1    0    1     0       0     180   0   0;  % State 0
    1    0   1    0   1    0   1    0    1     0       2     vpd   0   0;  % State 1
    2    3   2    3   2    3   2    3    2     3       2     180   0   0;  % State 2   
    4    3   4    3   4    3   4    3    4     3       3     180   0   0;  % State 3
    4    3   4    3   4    3   4    3    4     3       5     vpd   0   0;  % State 4
    5    6   5    6   5    6   5    6    5     6       5     180   0   0;  % State 5
    7    6   7    6   7    6   7    6    7     6       6     180   0   0;  % State 6   
    7    6   7    6   7    6   7    6    7     6       8     vpd   0   0;  % State 7
    8    9   8    9   8    9   8    9    8     9       8     180   0   0;  % State 8
   10    9   10   9   10   9   10   9    10    9       9     180   0   0;  % State 9   
   10    9   10   9   10   9   10   9    10    9      11     vpd   0   0;  % State 10
   11   12   11   12  11   12  11   12   11    12     11     180   0   0;  % State 11
   13   12   13   12  13   12  13   12   13    12     12     180   0   0;  % State 12   
   13   12   13   12  13   12  13   12   13    12     14     vpd   0   0;  % State 13
   14   15   14   15  14   15  14   15   14    15     14     180   0   0;  % State 14
   15   15  16   15  17   15   18   15   19   15      15     210   0   0;  % State 15 "pre 5th Poke in"
   16   15  16   15  17   15   18   15   19   15      20     vpd   0   0;  % State 16 "Left 5th Poke1 in"
   17   15  16   15  17   15   18   15   19   15      21     vpd   0   0;  % State 17 "Right 5th Poke1 in"
   18   15  16   15  17   15   18   15   19   15      22     vpd   0   0;  % State 18 "Left 5th Poke2 in"
   19   15  16   15  17   15   18   15   19   15      23     vpd   0   0;  % State 19 "Right 5th Poke2 in"
   20   20  20   20  20   20   20   20   20   20      512    wvd l1vid  0;  % State 20 "Valid Poke ==> Water!!! :)"
   21   21  21   21  21   21   21   21   21   21      512    wvd r1vid  0;  % State 21 "Valid Poke ==> Water!!! :)"
   22   22  22   22  22   22   22   22   22   22      512    wvd l2vid  0;  % State 22 "Valid Poke ==> Water!!! :)"
   23   23  23   23  23   23   23   23   23   23      512    wvd r2vid  0;];% State 23 "Valid Poke ==> Water!!! :)"

out=state_transition_matrix{RewardRatio};


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function plot_ratio
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% prepare axis to plot score
fig=findobj('tag',me);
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
global exper

Reward = GetParam(me,'Rewards');
RewardRatio=GetParam(me,'RewardRatio','list');
fig=findobj('tag',me);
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

