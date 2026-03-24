function [] = savelogdiffinfo(ratname, varargin)
% Saves data for all sessions where rat was sharpening.
% Gets the date range from the third column of the corresponding rat as in
% rat_Task_Table.m
pairs = { ...
    'outfile', 'logdiff'
    };

parse_knownargs(varargin,pairs);


global Solo_datadir;
if isempty(Solo_datadir), mystartup; end;

outdir = [Solo_datadir filesep 'Data' filesep ratname filesep];
fname = [outdir outfile '.mat'];
fprintf(1, 'Output file is:\n%s\n', fname);

if ~exist(outdir, 'dir'), error('Directory does not exist!:\n%s\n', outdir); end;

% look up dates for logdiff from rat table
ratrow = rat_task_table({ratname});
task = ratrow{1,2};
sdates = ratrow{1,3};
from = sdates{1}; to = sdates{2};
if strcmpi(to,'999999'),  to = yearmonthday;  end;
    


dates = get_files(ratname, 'fromdate', from, 'todate', to);

% idx = find(strcmpi(dates,'070409a'));
% Hack for Queen
%dates = vertcat(dates(1:idx-1), dates(idx+1:end));

if strcmpi(task(1:3),'dur')
    fields = {'logdiff','logflag','psych'};
else
    fields = {'logdiff','logflag','pitch_psych'};
end;
get_fields(ratname, 'task',task, 'from', from, 'to',to,'datafields',fields);
if strcmpi(task(1:3),'dur')
    psychflag = psych;
else
    psychflag = pitch_psych;
end;


save(fname, 'dates','logdiff', 'hit_history','numtrials','logflag','psychflag');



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
%     hh = eval(['saved.' task '_hit_history']);
%     maxt = eval(['saved_history.' task '_Max_Trials']);
%     maxt = cell2mat(maxt); maxt = maxt(end);
% 
%     idx = find(~isnan(hh));
%     maxt = length(idx);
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