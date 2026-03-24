function [] = timeout_histogram(rat, task, date)
% Shows the proportion of trials in a session with 0, 1, 2, ... timeouts.
% Results are displayed as a histogram.
% Input args:
% 1. Ratname
% 2. Taskname
% 3. Date
%
% Example usage: timeout_histogram('cuauhtemoc','duration_discobj','060215a');
%
% NOTE: The x-axis currently shows an upperbound of 10 timeouts (for
% display purposes)

load_datafile(rat, task, date);

global Super_Protocols;

if find(strcmp(Super_Protocols, task)) > 0
    evs= eval(['saved_history.' task '_LastTrialEvents']);
    rts = eval(['saved_history.' task '_RealTimeStates']);
else
    evs= eval(['saved_history.' task '_LastTrialEvents']);
    rts = saved_history.make_and_upload_state_matrix_RealTimeStates;
end;

if rows(rts) == rows(evs) + 1
    rts = rts(2:end);
end;

p = parse_trial(evs, rts);

ind = multiple_timeouts(p, 'lower_bound',-1);
tcount = cell2mat(ind(:,2));
%figure;
bins = min(tcount):1:max(tcount);
hist(tcount, bins);
n = hist(tcount, bins);

for k = 1:length(bins)
    prop = (n(k)/sum(n)) * 100;
    if prop > 0
        text(bins(k)-0.4, n(k)+5, sprintf('%2.1f%%', prop), 'FontWeight', 'bold', 'FontSize',11);    
    end;
end;

title(sprintf('%s: %s (%s) \n  Timeout Count Histogram: n=%i',  make_title(rat), make_title(task), date, sum(n)));
axis([min(bins)-0.5 min(max(bins), 10) 0 max(n)+(0.1*max(n))]);
xlabel('# Timeouts / trial');
ylabel('No. trials');

