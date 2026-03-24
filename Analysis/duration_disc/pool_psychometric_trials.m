function [tally p] = pool_psychometric_trials(rat, task, date_set, varargin)

pairs = { ...
    'binmin', 0     ; ...
    'binmax', 0     ; ...
    'num_bins', 8   ; ...
    'drop_last', 0  ; ...
    'fsize', 12     ; ...
    'psych_flag_date', '06/01/23' ; ...
    'nodist', 0 ;  ...
    };
parse_knownargs(varargin, pairs);

if ~strcmpi(computer, 'mac')
    fsize =9; 
end;

[dummy bins] = generate_bins(binmin, binmax, num_bins);
replong = zeros(1,cols(bins)-1); tally = zeros(1, cols(bins)-1);

for d = 1:rows(date_set)
    date = date_set{d};
    load_datafile(rat, task, date(1:end));

    % Set up tones array
    t1 = saved.ChordSection_tone1_list;
    t2 = saved.ChordSection_tone2_list;

    left = 1; right = 1-left;
    tones = zeros(size(t1));

    sides = saved.SidesSection_side_list;
    tones(find(sides == left)) = t1(find(sides == left));
    tones(find(sides == right)) = t2(find(sides == right));

    % Set up "reported long array"
    left_t = find(sides == left);
    hh = eval(['saved.' task '_hit_history']); rep_long = hh;
    rep_long(intersect(left_t, find(hh == 0))) = 1;
    rep_long(intersect(left_t,find(hh==1))) = 0;

    % now get psychometric trials
    the_day = [date(1:2) '/' date(3:4) '/' date(5:6)];

    if datenum(the_day, 'yy/mm/dd') < datenum(psych_flag_date, 'yy/mm/dd')
        t1r = saved_history.ChordSection_Tone1_random;
        t2r = saved_history.ChordSection_Tone2_random;
        t1r = t1r(1:end-drop_last); t2r = t2r(1:end-drop_last); % drop last X trials here
        psych = intersect(find(strcmp(t1r,'on')), find(strcmp(t2r,'on')));
    else            psych_on = saved_history.ChordSection_psych_on;
        psych = find(cell2mat(psych_on) > 0);

    end;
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

    % Analyse only psychometric trials
    rep_long = rep_long(trials);
    tones = tones(trials) * 1000;


    % need to do this for LHS endpoint; everything else is taken care of
    idx = find(tones == bins(1));
    tally(1) = tally(1) + length(idx); replong(1) = replong(1) + sum(rep_long(idx));

    for k = 2:length(bins)
        idx = intersect(find(tones > bins(k-1)), find(tones <= bins(k)));
        tally(k-1) = tally(k-1) + length(idx);
        replong(k-1) = replong(k-1) + sum(rep_long(idx));
    end;

    % now plot
    p = replong ./ tally;
    variance = (p .* (1-p)) ./ tally;
    stdev = sqrt(variance);

end;

% perform logistic regression and calculate Weber ratio
x = log(bins(1:end-1));
b = glmfit(x', [replong; tally]', 'binomial');
minx = min(x) - 1;
maxx = max(x) + 1;
xx = minx:(maxx-minx)/100:maxx;
yy = glmval(b, xx, 'logit');
[xcomm, xfin, xmid, weber] = get_weber(xx,yy);
minus_sd = normcdf(-1); plus_sd = normcdf(1);
mp = log(sqrt(binmin*binmax));
bias = exp(xmid)-exp(mp);


% Plotting begins here ---------------------------
fig = figure;
curr_x = 0.05; curr_width = 0.4;
if nodist == 0
    axes('Position', [curr_x 0.3 curr_width 0.6]);
    bar(bins(1:end-1), tally, 'stacked');
    for k = 1:length(bins)-1
        h = text(bins(k)-10, tally(k)+(0.08*tally(k)), int2str(tally(k)));
        set(h, 'FontSize',fsize,'FontWeight','bold');
    end;
    xlabel('Bins of tone duration (milliseconds)');
    ylabel('Sample size (n)');
    t= title(sprintf('%s: %s (%s to %s): \nTone sampling distribution (n=%i)', make_title(rat), make_title(task), date_set{1}, date_set{end}, length(trials)));
    set(t, 'FontSize', fsize, 'FontWeight','bold');
    axis([binmin-25 binmax+25 0 max(tally)+(0.1*max(tally))]);
    curr_x = curr_x + 0.5;
else
    curr_x = 0.1; curr_width = 0.85;
end;

axes('Position', [curr_x 0.3 curr_width 0.6]);
plot(xx, yy, '-r'); hold on;

line([xcomm xcomm], [0 1], 'LineStyle', '--', 'Color', 'b');

rng = max(x)-min(x);
t= text(max(x)-(rng/10), 0.2, sprintf('%2.0f%%, %2.0f%%, %2.0f%%', minus_sd*100, 50, plus_sd*100));
pos = get(t,'Position');
line([pos(1)+pos(3) pos(1)+pos(3)+(rng/10)], [0.23 0.23], 'Linestyle','--', 'Color','b');

t= text(max(x)-(rng/10), 0.1, 'Standard interval');
pos = get(t,'Position');
line([pos(1)+pos(3) pos(1)+pos(3)+(rng/10)], [0.12 0.12], 'Linestyle','--', 'Color','r');

line([xfin xfin], [0 1], 'LineStyle', '--', 'Color', 'b');
line([xmid xmid], [0 1], 'LineStyle', '--', 'Color', 'b');

line([mp mp], [0 1], 'LineStyle','--', 'Color','r', 'LineWidth', 1);


errorbar(log(bins(1:end-1)), p, stdev, stdev, '.r');
set(gca,'XTick', log(bins(1:end-1)));
set(gca, 'XTickLabel',bins(1:end-1));

for k = 1:length(bins)-1
    ypos = p(k)+stdev(k)+0.02;
    h = text(log(bins(k))-0.03, ypos, sprintf('%2.2f%%',p(k)*100));
    set(h, 'FontSize',fsize, 'FontWeight','bold');
    if nodist > 0
        h = text(log(bins(k))-0.03, ypos+0.05, sprintf('(%i)', tally(k)));
        set(h, 'FontSize',fsize, 'FontWeight','bold');
    end;
end;

axis([log(binmin)-0.1 log(binmax)+0.1 0 1.1])
xlabel('Tone Duration (ms)');
ylabel('f(reporting long)');
t = title(sprintf('%s: %s (%s to %s): \n[Min,Max] = [%i,%i]ms', make_title(rat), make_title(task), date_set{1}, date_set{end}, binmin, binmax));
set(t, 'FontSize', fsize, 'FontWeight', 'bold');

if nodist > 0
    set(fig,'Position', [225 279 485 435]);
else
    set(fig, 'Position', [225 279 800 419]);
end;

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% FOOTER DATA %%%%%%%%%%%%%%%%%%%%
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
warm_red = [0.96 0.25 0.16];
teal = [0 0.7 0.58];
t = []; t_height = 15; t_width = 200; x = 3; y = 6;
% Stats at the bottom
t = [t uicontrol('Style', 'text', 'String', sprintf('Weber ratio:%1.3f', weber), 'Position', [x y t_width t_height], 'FontWeight', 'bold')]; y = y + t_height;
t = [t uicontrol('Style', 'text', 'String', sprintf('Standard interval (I)= %3.0fms (%1.2f)', exp(mp), mp), 'Position', [x y t_width t_height])]; y = y+t_height;
uicontrol('Style', 'text', 'String', 'Duration Discrimination Parameters', ...
    'FontSize', fsize, 'FontWeight', 'bold', 'BackgroundColor', teal, 'ForegroundColor', 'w', 'Position', [x y t_width t_height*2]);

x = x + t_width+5; t_width = t_width*1.3; y = 6;
t = [t uicontrol('Style', 'text', ...
    'String', [ 'Bias (Bisection point - I) = ' sprintf('%3.1fms (%1.2f)', bias, (xmid-mp))], 'Position', [x y t_width t_height])]; y = y+t_height+5;
t = [t uicontrol('Style', 'text', 'String', sprintf('50%%: %3.0fms (%1.2f)', exp(xmid), xmid), 'Position', [x y t_width t_height])]; y = y+t_height;
t = [t uicontrol('Style', 'text', 'String', sprintf('(16, 84)%%: (%3.0f, %3.0f)ms', exp(xcomm), exp(xfin)), 'Position', [x y t_width t_height])]; y = y+t_height;
uicontrol('Style', 'text', 'String', 'Data: Center and Spread Measures', ...
    'FontSize', fsize, 'FontWeight', 'bold', 'BackgroundColor',teal, 'ForegroundColor', 'w', 'Position', [x y t_width t_height]);


for k = 1:length(t)
    set(t(k), 'FontSize',fsize, 'BackgroundColor','w');
end;
