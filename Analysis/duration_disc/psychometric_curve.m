function [weber bfit bias xx yy xmid xcomm xfin] = psychometric_curve(rat, task, date, varargin)

pairs =  { ...
    'drop_last', 0 ; ...
    'trial_set', [] ;  ... % allows user to provide preset trial numbers
    'binmin', 0 ;  ...
    'binmax', 0 ; ...
    'binsamp', 0 ; ...    % 1 means that tones are only equal to bin centers
    'nodist', 0 ; ...     % 1 means don't print histogram of bin sizes
    'noplot', 0 ; ...     % 1 means don't plot anything
    'rlist', [] ; ...     % passed by GUI callback
    'plist', [] ; ...     % passed by GUI callback
    'dlist', [] ; ...     % passed by GUI callback
    'psych_flag_date', '06/01/23' ; ...
    'replong_in', []  ; ... % Used to construct curve when given raw "reported long" values for bins
    'tally_in', [] ; ...    % Used to construct curve when given raw tallies for each bin
    'spoonfeed', 0 ; ...    % 1 means construct curve using given raw data of tally and replong
    'pitches', 0 ; ...      % 1 means use fields that store pitches
    'fsize', 12 ; ...
    };
parse_knownargs(varargin, pairs);

if ~strcmpi(computer, 'MAC'), fsize = 9; end;
if strcmpi(task, 'dual_discobj'), 
  pitches = 1; 
  binmin = 1;
  binmax = 15;
elseif strcmpi(task, 'duration_discobj'),
  pitches = 0;
  binmin = 300;
  binmax = 800;
  end;


if ~isstr(rat)
    if nargin < 5   % src, event + 3 mandatory
        error('Either make the rat a string, or give me more args!');
    end;
end;

if ~isempty(rlist)
    rat = get(rlist, 'String'); rat = rat{get(rlist, 'Value')};
    task = get(plist, 'String'); task = [lower(task{get(plist, 'Value')}) 'obj'];t
    date = get(dlist, 'String'); date = date{get(dlist, 'Value')};
    binmin = str2num(get(binmin, 'String')); binmax = str2num(get(binmax, 'String'));
end;

load_datafile(rat, task, date(1:end-1), date(end));

% Set up tones array
if pitches == 0
    t1 = saved.ChordSection_tone1_list;
    t2 = saved.ChordSection_tone2_list;

    if binmin == 0
        t1from = saved_history.ChordSection_Tone_Dur1;
        temp_un = unique(cell2mat(t1from(2:end)));
        if length(temp_un) > 1
            error('Lower tone frequency was changed during the trials. Manually set a binmin value.');
        else
            binmin = temp_un*1000;
        end;
    end;

    if binmax == 0
        t2to = saved_history.ChordSection_Tone_Dur2;
        temp_un = unique(cell2mat(t2to(2:end)));
        if length(temp_un) > 1
            error('Upper tone frequency was changed during the trials. Manually set a binmax value.');
        else
            binmax = temp_un*1000;
        end;
    end;

else
    t1 = saved.ChordSection_pitch1_list;
    t2 = saved.ChordSection_pitch2_list;
end;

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

the_day = [date(1:2) '/' date(3:4) '/' date(5:6)];

if isempty(trial_set)
    % now get psychometric trials
    if pitches > 0
        psych_on = saved_history.ChordSection_pitch_psych;
        psych = find(cell2mat(psych_on) > 0);
    else
        the_day = [date(1:2) '/' date(3:4) '/' date(5:6)];
        if datenum(the_day, 'yy/mm/dd') < datenum(psych_flag_date, 'yy/mm/dd')
            t1r = saved_history.ChordSection_Tone1_random;
            t2r = saved_history.ChordSection_Tone2_random;
            t1r = t1r(1:end-drop_last); t2r = t2r(1:end-drop_last); % drop last X trials here
            psych = intersect(find(strcmp(t1r,'on')), find(strcmp(t2r,'on')));
        else            psych_on = saved_history.ChordSection_psych_on;
            psych = find(cell2mat(psych_on) > 0);

        end;
    end;
    contigs = make_contigs(psych);
    if cols(contigs) >1
        sprintf('Found > 1 contig of randomised trials; taking only the last one')
        trials = contigs{cols(contigs)};
    else
        trials = contigs{1};
    end;

    done_trials = eval(['saved.' task '_n_done_trials']);
    i = find(trials > done_trials);
    if ~isempty(i)
        trials = trials(1:i(1)-1);
    end;
else
    trials = trial_set;
end;


% Analyse only psychometric trials
rep_long = rep_long(trials);
if pitches  > 0
    tones = tones(trials);
else
    tones = tones(trials) * 1000;
end;

if pitches == 0
    if datenum(the_day, 'yy/mm/dd') < datenum(psych_flag_date, 'yy/mm/dd')
        [dummy bins] = generate_bins(binmin,binmax, 8);
    else
        [dummy bins] = generate_bins(binmin,binmax, 7);
    end;
else
    [dummy bins] = generate_bins(binmin, binmax, 8, 'pitches',1);
    bins = bins';
end;

replong = zeros(1,rows(bins)-1); tally = zeros(1, rows(bins)-1);

% need to do this for LHS endpoint; everything else is taken care of
idx = find(tones == bins(1));
tally(1) = length(idx); replong(1) = sum(rep_long(idx));

for k = 2:length(bins)
    idx = intersect(find(tones > bins(k-1)), find(tones <= bins(k)));
    tally(k-1) = length(idx);
    replong(k-1) = sum(rep_long(idx));
end;

if spoonfeed > 0
    replong = replong_in;
    tally = tally_in;
    trials = ones(1, sum(tally));
end;

% Perform logistic regression and calculate Weber ratio
if pitches > 0
    x = log2(bins(1:end-1));
    if (x(1) == 0), x(1) = 0.00001; end;
    mp = log2(sqrt(binmin*binmax));
    minx = min(x)-0.5; maxx=max(x)+0.5;
else
    x = log(bins(1:end-1));
    mp = log(sqrt(binmin*binmax));
    minx = min(x)-0.3; maxx=max(x)+0.3;
end;
b = glmfit(x', [replong; tally]', 'binomial'); bfit = b;


xx = minx:(maxx-minx)/100:maxx;
yy = glmval(b, xx, 'logit');

[xcomm, xfin, xmid, weber] = get_weber(xx,yy, 'pitches', pitches);

if pitches > 0
    bias = 2^(xmid)-2^(mp);
else
    bias = exp(xmid)-exp(mp);
end;

if noplot > 0, 
       xmid = exp(xmid);
    xcomm = exp(xcomm);
    xfin = exp(xfin);
return; end;

% ---------------------------------------------
% Plotting begins here
% ---------------------------------------------
p = replong ./ tally;
variance = (p .* (1-p)) ./ tally;
stdev = sqrt(variance);

fig = figure;
if strcmpi(computer, 'MAC')
    set(fig, 'MenuBar','none', 'Toolbar', 'none');
end;

curr_x = 0.05; curr_width = 0.4;
if pitches > 0
    if nodist == 0
        axes('Position', [curr_x 0.3 curr_width 0.6]);
        bar(log2(bins(1:end-1)), tally, 'stacked');
        lbl = cell(0,0);
        for k = 1:length(bins)-1
            h = text(log2(bins(k)), tally(k)+1, int2str(tally(k)));
            set(h, 'FontSize',fsize,'FontWeight','bold');
            lbl{k} = sprintf('%1.1f', bins(k));
        end;
        xlabel('Bins of pitches (KHz)');
        set(gca,'XTick', log2(bins(1:end-1)));
        set(gca, 'XTickLabel',lbl);
        ylabel('Sample size (n)');
        t= title(sprintf('%s: %s (%s): \nTone sampling distribution (n=%i)', make_title(rat), make_title(task), date, length(trials)));
        set(t, 'FontSize', fsize, 'FontWeight','bold');
        temp = log2(bins(1:end-1));
        axis([min(temp)-0.5 max(temp)+0.5 0 max(tally)+3]);
        curr_x = curr_x + 0.5;
    else
        curr_x = 0.1; curr_width = 0.85;
    end;

    axes('Position', [curr_x 0.3 curr_width 0.6]);
    plot(xx, yy, '-r'); hold on;

    errorbar(log2(bins(1:end-1)), p, stdev, stdev, '.r');
    lbl = cell(0,0);
    for k = 1:length(bins)-1
        ypos = p(k)+stdev(k)+0.02;
        h = text(log2(bins(k))-0.08, ypos, sprintf('%2.1f%%',p(k)*100));
        set(h, 'FontSize',fsize, 'FontWeight','bold');
        if nodist > 0
            h = text(log2(bins(k))-0.08, ypos+0.05, sprintf('(%i)', tally(k)));
            set(h, 'FontSize',fsize, 'FontWeight','bold');
        end;
        lbl{k} = sprintf('%1.1f', bins(k));
    end;
    set(gca,'XTick', log2(bins(1:end-1)));
    set(gca, 'XTickLabel',lbl);
%    axis([log2(binmin)-0.1 log2(binmax)+0.1 0 1.1])

    xlabel('Tone Pitch (KHz)');

    ylabel('f(reporting high)');
    t = title(sprintf('%s: %s (%s): \n[Min,Max] = [%1.1f,%1.1f]KHz (n=%i)', make_title(rat), make_title(task), date, binmin, binmax,length(trials)));
    set(t, 'FontSize', fsize, 'FontWeight', 'bold');


    % -----------------------------------
    % Plotting for durations begins here
    % -----------------------------------
else
    if nodist == 0
        axes('Position', [curr_x 0.3 curr_width 0.6]);
        bar(bins(1:end-1), tally, 'stacked');
        for k = 1:length(bins)-1
            h = text(bins(k)-10, tally(k)+(30 * 1/max(tally)), int2str(tally(k)));
            set(h, 'FontSize',fsize,'FontWeight','bold');
        end;
        xlabel('Bins of tone duration (milliseconds)');
        ylabel('Sample size (n)');
        t= title(sprintf('%s: %s (%s): \nTone sampling distribution (n=%i)', make_title(rat), make_title(task), date, length(trials)));
        set(t, 'FontSize', fsize, 'FontWeight','bold');
        axis([binmin-25 binmax+25 0 max(tally)+3]);
        curr_x = curr_x + 0.5;
    else
        curr_x = 0.1; curr_width = 0.85;
    end;

    axes('Position', [curr_x 0.3 curr_width 0.6]);
    plot(xx, yy, '-r'); hold on;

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
    xlabel('Tone Duration (ms)');

    ylabel('f(reporting long)');
    t = title(sprintf('%s: %s (%s): \n[Min,Max] = [%i,%i]ms (n=%i)', make_title(rat), make_title(task), date, binmin, binmax,length(trials)));
    set(t, 'FontSize', fsize, 'FontWeight', 'bold');
end;


%if pitches == 0 
minus_sd = normcdf(-1); plus_sd = normcdf(1);
line([xcomm xcomm], [0 1], 'LineStyle', '--', 'Color', 'b');

%rng = max(x)-min(x);
%t= text(max(x)-(rng/10), 0.2, sprintf('%2.0f%%, %2.0f%%, %2.0f%%', minus_sd*100, 50, plus_sd*100));
%pos = get(t,'Position');
%line([pos(1)+pos(3) pos(1)+pos(3)+(rng/10)], [0.23 0.23], 'Linestyle','--', 'Color','b');

%t= text(max(x)-(rng/10), 0.1, 'Standard interval');
%pos = get(t,'Position');
%line([pos(1)+pos(3) pos(1)+pos(3)+(rng/10)], [0.12 0.12], 'Linestyle','--', 'Color','r');

line([xfin xfin], [0 1], 'LineStyle', '--', 'Color', 'b');
line([xmid xmid], [0 1], 'LineStyle', '--', 'Color', 'b');
%end;

line([mp mp], [0 1], 'LineStyle','--', 'Color','r', 'LineWidth', 1);
%line([log(binmin)-0.08 log(binmin)], [0.93 0.93], 'LineStyle','--', 'Color', 'k');
if pitches > 0
    axis([log2(binmin)-0.1 log2(binmax)+0.1 0 1.1])
else
    axis([log(binmin)-0.1 log(binmax)+0.1 0 1.1])
end;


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
    if pitches > 0
        t = [t uicontrol('Style', 'text', 'String', sprintf('Standard pitch (I)= %1.1fKHz (%1.2f)', 2^(mp), mp), 'Position', [x y t_width t_height])]; y = y+t_height;
        uicontrol('Style', 'text', 'String', 'Pitch Discrimination Parameters', ...
            'FontSize', fsize, 'FontWeight', 'bold', 'BackgroundColor', warm_red, 'ForegroundColor', 'w', 'Position', [x y t_width t_height*2]);

        x = x + t_width+5; t_width = t_width*1.3; y = 6;
        t = [t uicontrol('Style', 'text', ...
            'String', [ 'Bias (Bisection point - I) = ' sprintf('%3.1fms (%1.2f)', bias, (xmid-mp))], 'Position', [x y t_width t_height])]; y = y+t_height+5;
        t = [t uicontrol('Style', 'text', 'String', sprintf('50%%: %1.1fKHz (%1.2f)', 2^(xmid), xmid), 'Position', [x y t_width t_height])]; y = y+t_height;
        t = [t uicontrol('Style', 'text', 'String', sprintf('(16, 84)%%: (%1.1f, %1.1f)KHz (%1.2f, %1.2f)', 2^(xcomm), 2^(xfin), xcomm, xfin), 'Position', [x y t_width t_height])]; y = y+t_height;
    else
        t = [t uicontrol('Style', 'text', 'String', sprintf('Standard interval (I)= %3.0fms (%1.2f)', exp(mp), mp), 'Position', [x y t_width t_height])]; y = y+t_height;
        uicontrol('Style', 'text', 'String', 'Duration Discrimination Parameters', ...
            'FontSize', fsize, 'FontWeight', 'bold', 'BackgroundColor', teal, 'ForegroundColor', 'w', 'Position', [x y t_width t_height*2]);

        x = x + t_width+5; t_width = t_width*1.3; y = 6;
        t = [t uicontrol('Style', 'text', ...
            'String', [ 'Bias (Bisection point - I) = ' sprintf('%3.1fms (%1.2f)', bias, (xmid-mp))], 'Position', [x y t_width t_height])]; y = y+t_height+5;
        t = [t uicontrol('Style', 'text', 'String', sprintf('50%%: %3.0fms (%1.2f)', exp(xmid), xmid), 'Position', [x y t_width t_height])]; y = y+t_height;
        t = [t uicontrol('Style', 'text', 'String', sprintf('(16, 84)%%: (%3.0f, %3.0f)ms (%1.2f, %1.2f)', exp(xcomm), exp(xfin), xcomm, xfin), 'Position', [x y t_width t_height])]; y = y+t_height;
    end;
    u = uicontrol('Style', 'text', 'String', 'Data: Center and Spread Measures', ...
        'FontSize', fsize, 'FontWeight', 'bold', 'BackgroundColor',teal, 'ForegroundColor', 'w', 'Position', [x y t_width t_height]);
    if pitches > 0, set(u,'BackgroundColor', warm_red); end;
        


    for k = 1:length(t)
        set(t(k), 'FontSize',fsize, 'BackgroundColor','w');
    end;

 