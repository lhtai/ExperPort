function [] = surgery_effect(ratname,varargin)
% Looks at a number of metrics before and after surgery.
% Ideally, the date ranges for 'before' and 'after' are those from columns
% in rat_task_table.
% However, this script relies on input files saved using another script
% (savepsychinfo) and will only use fieldnames saved during the running of
% that script.
% Default file names:
% File containing BEFORE data: psych_before
% File containing AFTER data: psych_after
pairs = { ...
    'before_file', 'psych_before'; ...
    'after_file', 'psych_after'; ...
    'psych_session', 1; ... % set to 0 for rats which were lesioned during sharpening stage
    'figwidth', 300; 'figheight', 200; ...
    
    };
parse_knownargs(varargin,pairs);

% All of the data fields are stored 2-column cell arrays.
% Column 1 contains data for BEFORE surgery.
% Column 2 contains data for corresponding metric AFTER surgery
BEFORE_COL = 1;
AFTER_COL = 2;


webers = ... % 
    {[] []};
bias_cell = ...
    {[] []};
proportions = ...
    {[] []};
cpoke_dur = ...
    {[] []};
apoke_dur = ...
    {[] []};


% bias
% weber
% cpoke_stats, apoke_stats
% means_hh, sem_hh, lds
loadpsychinfo(ratname, 'infile', before_file, 'justgetdata',1);
weber = weber';
bias_val = bias_val';
means_hh = means_hh';
sem_hh = sem_hh';

webers{:,BEFORE_COL} = weber;
bias_cell{:,BEFORE_COL} = bias_val;
cpoke_dur{:,BEFORE_COL} = cpoke_stats;
apoke_dur{:,BEFORE_COL} = apoke_stats;
means_hh_cell{:,BEFORE_COL} = means_hh;
sem_hh_cell{:,BEFORE_COL} = sem_hh;
lds_cell{:,BEFORE_COL} = lds;

% now repeat for after psych
loadpsychinfo(ratname, 'infile', after_file, 'justgetdata',1);
weber = weber';
bias_val = bias_val';
means_hh = means_hh';
sem_hh = sem_hh';

webers{:,AFTER_COL} = weber;
bias_cell{:,AFTER_COL} = bias_val;
cpoke_dur{:,AFTER_COL} = cpoke_stats;
apoke_dur{:,AFTER_COL} = apoke_stats;
means_hh_cell{:,AFTER_COL} = means_hh;
sem_hh_cell{:,AFTER_COL} = sem_hh;
lds_cell{:,AFTER_COL} = lds;

% now trim means_hh_cell & sem_hh_cell to only have those logdiffs in
% common
[common idx_before idx_after] = intersect(lds_cell{:,BEFORE_COL}, lds_cell{:,AFTER_COL});
tmp = means_hh_cell{:,BEFORE_COL};
means_hh_cell{:,BEFORE_COL} = tmp(idx_before);
tmp = sem_hh_cell{:,BEFORE_COL};
sem_hh_cell{:,BEFORE_COL} = tmp(idx_before);

tmp = means_hh_cell{:,AFTER_COL};
means_hh_cell{:,AFTER_COL}  = tmp(idx_after);
tmp = sem_hh_cell{:,AFTER_COL};
sem_hh_cell{:,AFTER_COL} = tmp(idx_after);

datafields = {'webers', 'bias_cell', 'cpoke_dur', 'apoke_dur', 'means_hh_cell'};
tstr = {'Weber ratio', 'Side bias', ...
    'Time till Trial Initiation', 'Time till Answer Poke',...
    'Raw hit rate'};

figX = 5;
for f = 1:length(datafields)
    figure;
    str = datafields{f};
    if strcmpi(str,'means_hh_cell')
        % want to plot rows(lds) groups of 2 bars each so want rows(lds)
        % rows and 2 columns
          barweb([means_hh_cell{:,BEFORE_COL} means_hh_cell{:,AFTER_COL}], ...
           [sem_hh_cell{:,BEFORE_COL} sem_hh_cell{:,AFTER_COL}]);
          set(gcf,'Position', [20 500 400 200]);
    else
    barweb([mean(eval([str '{:,BEFORE_COL}'])) mean(eval([str '{:,AFTER_COL}']))], ...
           [std(eval([str '{:,BEFORE_COL}'])) std(eval([str '{:,AFTER_COL}']))]);
           set(gcf,'Position',[figX 200 figwidth figheight]);
    end;
    title(tstr{f});
    figX = figX+figwidth+100;

end;