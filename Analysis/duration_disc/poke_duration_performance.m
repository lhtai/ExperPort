function [best_short, best_long, point] = poke_duration_performance(pre_min, ...
    pre_max, post_min, ...
    post_max, s1, s2, varargin)
% Considers the scenario in duration_discobj where the rat is using poke
% durations to make its 2AFC decision, rather than the duration of the
% sound stimulus.
% Treats the silent periods flanking the tone as uniform distributions,
% and thus the dist'n of a given trial as a sum of two uniforms.
%
% Answers the question: For a given poke duration threshold, how well
% can the rat do for short trials, and for long?
%
% Returns the poke duration at which the rat maximises the sum of
% p(short correct) and p(long correct) in three arguments:
% 1 -- best p(short correct)
% 2 -- best p(long correct)
% 3 -- poke duration that maximises the sum (1) + (2)

pairs = { ...
    'showplot', 1 ; ...
    'return_pdfs', 0 ; ... % when true, returns the distribution of
    % p(short correct) and p(long correct) as
    % first two arguments, and trial_length as third
    'showdiff', 1;  ...       % when true, shows plot if rat had been using solely sound duration
    'fsize', 12; ...                % and when using solely poke duration to make
    % decision;
    };
parse_knownargs(varargin, pairs);

close all;

% silent_length has value of total silent period
% silent_pdf has corresponding prob. density fn
[silent_lengths, silent_pdf] = pdf_sum_uni(pre_min, pre_max, post_min, ...
    post_max);

short_tone = s1; % duration of short tone
long_tone = s2;  % duration of long tone

% trial length distribution
short_trials = silent_lengths + short_tone;
long_trials = silent_lengths + long_tone;

thresh_array = [];
pr_short_correct = [];
pr_long_correct = [];

% consider an overlap zone between the two trials, bounded by [o1, o2].
% For simplicity, say o1 is the min(long_trials) and o2 is
% max(short_trials).
o1 = min(long_trials); o2 = max(short_trials);

threshrange = min(short_trials): 0.05: max(long_trials);
for thresh = threshrange
    pshort = cumsum_uni(short_trials, silent_pdf, thresh);
    plong = 1 - cumsum_uni(long_trials, silent_pdf, thresh);

    pr_short_correct = [pr_short_correct pshort];
    pr_long_correct = [pr_long_correct plong];

end;

both_tog = pr_short_correct + pr_long_correct;
maxidx = find(both_tog == max(both_tog));


% Figure 1 - probs of getting trials correct

if showplot > 0

    figure;
    set(gcf,'Menubar','none','Toolbar','none');


    subplot(2,1,1);
    plot(threshrange, pr_short_correct,'-b', threshrange, pr_long_correct, ...
        '-g');
    hold on;
    plot(threshrange, pr_short_correct,'.b', threshrange, pr_long_correct, ...
        '.g');
    line([min(threshrange) max(threshrange)], [0.8 0.8], 'Color','r', 'LineStyle',':');
    title(['Probability of accuracy in short or long trials based solely on ' ...
        'poke duration']);
    xlabel('Poke duration threshold (seconds)');
    ylabel('Probability of trials correct');
    legend({'Short','Long'});

    set(gca,'YLim', [0 1.2]);



    % Figure 2 - Graphically shows overlap and duration which maximises sum
    % of both types of trials
    subplot(2,1,2);
    line([min(short_trials) max(short_trials)],[1 1], 'Color','b','LineWidth',4);
    hold on;
    line([min(long_trials) max(long_trials)], [2 2], 'Color','g','LineWidth',4);
    set(gca,'XLim', [min(short_trials)-0.2 max(long_trials)+0.2], ...
        'YTickLabel',{},'YTick',[], ...
        'XTick', min(short_trials):0.2:max(long_trials));
    for k = 1:length(maxidx)
        line([threshrange(maxidx(k)) threshrange(maxidx(k))], [0 3],'Color','r');
    end;
    xlabel('Time since Cin (seconds)');

end;

% Plot 'what if' scenarios for using poke duration and using sound
% duration to make decisions
if showdiff > 0
    figure;
  %  set(gcf,'Menubar','none','Toolbar','none');
    % first plot what happens if rat is timing sound

    line([min(threshrange)-0.5 max(threshrange)+0.5],[1.2 1.2], 'Color','k','LineWidth',2);
    line([min(short_trials) max(short_trials)],[1.4 1.4], 'Color','b','LineWidth',4);
    hold on;
    line([min(long_trials) max(long_trials)], [1.6 1.6], 'Color','g','LineWidth',4);

    short_thresh = threshrange(find(threshrange <= max(short_trials)+0.025));
    long_thresh = threshrange(find(threshrange >= min(long_trials)));
    p_goleft = zeros(size(short_thresh));
    %plot(threshrange, p_goleft, '.b','MarkerSize',8); hold on;
    plot(short_thresh, ones(size(short_thresh)), '-b','LineWidth',2); hold on;
    plot(long_thresh, zeros(size(long_thresh)), '-g', 'LineWidth', 2,'MarkerSize',10);
    t = xlabel('Trial length (s)'); set(t, 'FontSize',fsize, 'FontWeight', 'bold');
    t = ylabel('p(reporting "Short")');set(t, 'FontSize',fsize, 'FontWeight', 'bold');
    set(gca,'XLim',[min(threshrange)-0.2 max(threshrange) + 0.2], 'YLim', [-0.1 1.8], ...
        'YTick',0:0.5:1, 'YTickLabel',0:0.5:1);
    %title('What if he times sound?');
       

    figure;
   % set(gcf,'Menubar','none','Toolbar','none');
    % first plot what happens if rat is timing poke duration
    line([min(threshrange)-0.5 max(threshrange)+0.5],[1.2 1.2], 'Color','k','LineWidth',2);
    line([min(short_trials) max(short_trials)],[1.4 1.4], 'Color','b','LineWidth',4);
    hold on;
    line([min(long_trials) max(long_trials)], [1.6 1.6], 'Color','g','LineWidth',4);

    f = 0.95;
    p_goleft = ones(size(short_thresh)) .* 0.1;
    idx = find(short_thresh < max(short_trials) * f);
    p_goleft(idx) = 1;
    plot(short_thresh, p_goleft, '-b','LineWidth',2); hold on;
    
    long_thresh = find(threshrange >= min(long_trials));
    p_long = zeros(length(long_thresh),1); long_thresh = threshrange(long_thresh);
    long_left = find(long_thresh < (max(short_trials) * f));
    p_long(long_left) = 0.95;
    plot(long_thresh, p_long, '-g','LineWidth',2, 'MarkerSize',10);
%         plot(long_thresh, p_long, '-g','LineWidth',2, 'MarkerSize',10);
    
    line([max(short_trials)*f max(short_trials)*f], [0 1.6], 'LineWidth',2,'LineStyle',':','Color','r');

    set(gca,'XLim',[min(threshrange)-0.2 max(threshrange) + 0.2], 'YLim', [-0.1 1.8], ...
        'YTick',0:0.5:1, 'YTickLabel',0:0.5:1);

    t = xlabel('Trial length (s)'); set(t, 'FontSize',fsize, 'FontWeight', 'bold');
    t = ylabel('p(reporting "Short")');set(t, 'FontSize',fsize, 'FontWeight', 'bold');
    %title('What if he times poke duration?');
    


end;


if return_pdfs < 1
    point = threshrange(maxidx(1));
    best_short = cumsum_uni(short_trials, silent_pdf, ...
        point);
    best_long = 1 - cumsum_uni(long_trials, silent_pdf, ...
        point);

else
    best_short = pr_short_correct;
    best_long = pr_long_correct;
    point = threshrange;
end;