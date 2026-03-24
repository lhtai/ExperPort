function [ratrow] = rat_task_table(ratlist,varargin)
% Given a rat name, will return information on which task that rat does and
% the dates during which it was at the sharpening phase of training and the
% psychometric data collection phasese

pairs = { ...
    'get_all', 0 ; ...    % returns table
    'get_current', 0; ... % returns only rats that are currently training/testing
    'is_psych', 0 ; ...
    
    };
parse_knownargs(varargin,pairs);

NAME_COL = 1;
TASK_COL = 2;
SHARP_COL=3;
PREPSYCH_COL=4;
POSTPSYCH_COL=5;
CURRENT_COL=6;


rats_on_psych = {'Hare', 'Jabber','Eaglet', 'Cook', 'Knave','Queen', ...
                 'Baby', 'Gryphon','Bilbo'};

% Columns are:
% 1. Rat name
% 2. Task: 'd' duration, 'p' pitch
% 3. Sharpening date ranges:  2x1 cell
% 4. Psych date ranges BEFORE lesion: 2x1 cell
% 5. Psych date ranges AFTER lesion: 2x1 cell
% 6. Current: 0/1

rat_table = { ...
    'Hare','d' ,{'999999','999999'},{'070322','070417'}, {'070426', '999999'}, 1; ...
    'Duchess', 'd',{'999999','999999'},{'999999','999999'},{},0 ; ...
    'Baby', 'd',{'070309','070419'},{'070420','999999'},{},1 ; ...
    'Cook', 'd',{'070418','999999'},{'999999','999999'},{},1 ; ...   % Col3 contains dates for 0.6 practice
    'Gryphon', 'd',{'070315','070427'},{'070502','999999'},{},1 ; ... % 
    'Eaglet', 'd',{'070309','070321'},{'070322','070418'},{'070426','999999'},1; ...
    'Knave', 'p' ,{'070409','070423'},{'070503','999999'},{},1 ; ... % Col3 contains dates for 1 octave practice
    'Queen', 'p' ,{'070323','070419'},{'999999','999999'},{},1;...   % Col4 contains dates for 0.6 octave practice
    'Jabber','d' ,{'070310','070321'},{'070322','070406'},{'070426','999999'},1; ...
    'Wocky' ,'d' ,{'999999','999999'},{'999999','999999'},{},0; ...
    'Cheshire', 'p' ,{'999999','999999'},{'999999','999999'},{},0; ...
    'Executioner', 'p',{'070402','999999'},{'999999','999999'},{},1; ...
    'Lory', 'p' ,{'070402','999999'},{'999999','999999'},{},1; ...
    'Frodo' ,'d' ,{'999999','999999'},{'999999','999999'},{},0; ...
    'Samwise' ,'d' ,{'070410','999999'},{'999999','999999'},{},1; ...
    'Bilbo' ,'p',{'070329','070417'},{'070427','999999'},{},1 ; ...
    'Gandalf' ,'p' ,{'070405','999999'},{'999999','999999'},{},1; ...
    'Aragorn', 'p',{'070417','999999'},{'999999','999999'},{},1; ...
    'Gimli', 'p' ,{'070424','999999'},{'999999','999999'},{},1; ...
    'Legolas','d',{'070424','999999'},{'999999','999999'},{},1; ...
    };

% Tracks number of rats lesioned for each task
% This info could be extracted from the rat table above but what the heck.
% Each row contains tally for a particular combination of brain region and
% task
%   Column 1: Brain region
%   Column 2: Task_psych/ Task_nopsych
%   Column 3: A literal tally of the number of rats lesioned to date
lesion_tally = { ...
'Auditory cortex', 'duration_psych', ['Hare' 'Jabber' 'Eaglet'] ; ...
'Auditory cortex', 'pitch_psych', [0] ; ...
'Auditory cortex', 'pitch_nopsych', ['Knave' 'Queen' ] ; ...
'Auditory cortex', 'duration_nopsych', ['Cook'] ; ...
};

% 
% Rat rig # on 070507
%     'Hare'           [ 1]
%     'Duchess'        [ 1]
%     'Baby'           [12]
%     'Cook'           [12]
%     'Gryphon'        [16]
%     'Eaglet'         [15]
%     'Knave'          [11]
%     'Queen'          [15]
%     'Jabber'         [13]
%     'Wocky'          [13]
%     'Cheshire'       [15]
%     'Executioner'    [11]
%     'Lory'           [12]
%     'Frodo'          [13]
%     'Samwise'        [ 2]
%     'Bilbo'          [11]
%     'Gandalf'        [ 2]
%     'Aragorn'        [ 1]
%     'Gimli'          [14]
%     'Legolas'        [14]

ratrow = {};

if isstr(ratlist)
    ratlist = {ratlist};
elseif ~iscell(ratlist)
    error('ratlist should be a cell array');
end;

if is_psych
    ratrow = ~isempty(find(strcmpi(rats_on_psych, ratlist{1})));
    return;
end;

if get_current > 0
    idx = find(cell2mat(rat_table(:,CURRENT_COL)) > 0);
    ratlist = rat_table(idx,NAME_COL);
elseif get_all > 0
    ratlist = rat_table(:,NAME_COL);
end;

for k = 1:length(ratlist)
    idx = find(strcmpi(rat_table(:,NAME_COL), ratlist{k}));
    if ~isempty(idx), 
        if strcmpi(rat_table{idx,TASK_COL},'d')
            rat_table{idx,TASK_COL} = 'duration_discobj';
        else
            rat_table{idx,TASK_COL} = 'dual_discobj';
        end;
         ratrow = vertcat(ratrow, rat_table(idx,:));
    else
        warning('\n\tThe rat %s is not in the table.', ratlist{k});
    end;
    
    if ~strcmpi(ratlist{k},ratrow{end,NAME_COL}), % Check. Always check.
    error('Whoops! For some weird reason, pulled up the wrong rat info!!');
    end;
end;

