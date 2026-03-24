function [] = savepsychinfo(ratname, varargin)
% Saves psychometric curve data from multiple sessions for given rat
% By setting 'before' or 'after' flags, will save data from psychometric
% sessions before or after (respectively) the lesion.
% The rat's task and necessary dates are obtained from the cell array in
% the file Analysis/duration_disc/rat_task_table

pairs =  { ...
    'from', '000000'; ...
    'to', '999999'; ...
    'before', 0 ; ...
    'after', 0 ; ...
    'outfile', 'psych' ; ... % name for output file. Default is: psych.mat
    };
parse_knownargs(varargin, pairs);

ratrow = rat_task_table(ratname);
if after > 0 
    dates = ratrow{1,5};
    from = dates{1}; to = dates{2};
elseif before > 0
    dates = ratrow{1,4};
    from = dates{1}; to = dates{2};
end;

fprintf(1,'Saving data from %s to %s...\n',from,to);

global Solo_datadir;
outdir = [Solo_datadir filesep 'Data' filesep ratname filesep];
fname = [outdir outfile '.mat'];
fprintf(1, 'Output file is:\n%s\n', fname);

if ~exist(outdir, 'dir'), error('Directory does not exist!:\n%s\n', outdir); end;

% if adding a fieldname here, REMEMBER to add it to the list of fields
% saved to a file below
fields = {'dur_short','dur_long',...
    'psych','logdiff', ...
    'logflag', 'sides', ...
    'events'};

dates = get_files(ratname, 'fromdate', from, 'todate', to);
get_fields(ratname, 'from', from, 'to',to,'datafields',fields);

left_tone = dur_short;
right_tone = dur_long;
side_list = sides;
psychflag = psych;

save(fname, 'dates','logdiff', 'hit_history','numtrials',...
    'logflag','psychflag','left_tone','right_tone', 'side_list',...
    'events');

% dates = get_files(ratname, 'fromdate', from, 'todate', to);
% 
% logdiff=[];
% hit_history=[];
% max_trials=[];
% logflag=[];
% psychflag=[];
% left_tone=[];
% right_tone=[];
% side_list =[];
% 
% for d = 1:rows(dates)
%     date = dates{d};
%     load_datafile(ratname,task,date);
% 
%     % sharpening stuff
%     lon = cell2mat(saved_history.ChordSection_vanilla_on);
%     pson = 0;
%     if strcmpi(task(1:3),'dur')
%         pson = cell2mat(saved_history.ChordSection_psych_on);
%     else
%         pson = cell2mat(saved_history.ChordSection_pitch_psych);
%     end;
%     ld = cell2mat(saved_history.ChordSection_logdiff);
%     
%     % hits and session boundary
%     hh = eval(['saved.' task '_hit_history']);
%     maxt = eval(['saved_history.' task '_Max_Trials']);
%     maxt = cell2mat(maxt); maxt = maxt(end);
%     
%     idx = find(~isnan(hh));
%     maxt = length(idx);
%     
%     % other fields
%     sl = saved.SidesSection_side_list; side_list = [side_list sl(1:maxt)];
%     ltone = saved.ChordSection_tone1_list; left_tone = [left_tone ltone(1:maxt)];
%     rtone = saved.ChordSection_tone2_list; right_tone = [right_tone rtone(1:maxt)];
%     
%     hit_history = [hit_history hh(1:maxt)];
%     logdiff = [logdiff; ld(1:maxt)];
%     max_trials=[max_trials maxt];
%     logflag = [logflag; lon(1:maxt)];
%     psychflag = [psychflag; pson(1:maxt)];
%     fprintf(1,'.');
% end;
% 
% fprintf(1,'\n');
% save(fname, 'dates','logdiff', 'hit_history','max_trials','logflag','psychflag','left_tone','right_tone', 'side_list');