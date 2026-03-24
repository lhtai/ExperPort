function [stdev] = psychometric_thru_time(rat, task, date, varargin)

% Divides psychometric trials into chunks of "sets" trials and performs
% psychometric analysis for each of them. Although these sets may be too
% small to provide psychometric threshold information, they allow
% assessment of performance as a function of time in the sessions / number
% of psychometric trials performed.
%
% My intention in writing this script is to determine whether performance
% in psychometric trials wanes as the number of "mixed bag" (random
% sampling) trials increases.


pairs = { ...
    'sets', 50 ; ...
    'min_set', 20 ; ...
};
parse_knownargs(varargin, pairs);

load_datafile(rat, task, date(1:end-1), date(end));


% now get psychometric trials
t1r = saved_history.ChordSection_Tone1_random;
t2r = saved_history.ChordSection_Tone2_random;
psych = intersect(find(strcmp(t1r,'on')), find(strcmp(t2r,'on')));
contigs = make_contigs(psych);
if cols(contigs) >1
    sprintf('Found > 1 contig of randomised trials; taking only the last one')
    trials = contigs{cols(contigs)};
else
    trials = contigs{1};
end;
i = find(trials > saved.duration_discobj_n_done_trials);
if ~isempty(i)
    trials = trials(1:i(1)-1);
end;

chunks = cell(0,0);
k = 1; ctr = 1;
while k+(sets-1) <= length(trials)
    chunks{ctr} = trials(k:k+(sets-1));
    ctr = ctr+1;
    k = k+sets;
end;

if k <= length(trials)
    chunks{ctr} = trials(k:end);
end;


stdev = cell(0,0); p = cell(0,0);
for k = 1:cols(chunks)
    if length(chunks{k}) > min_set
        [p{k}, stdev{k}] = psychometric_curve(rat, task, date, 'trial_set', chunks{k});
    end;
end;