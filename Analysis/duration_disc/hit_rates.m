function [h, l, last_win] = hit_rates(rat, task, date, varargin);
  
  % plots the hit rate of the rat in a forward-looking sliding window of
  % a specified size (bout_size).
  % Returns:
  % h = label for the y-axis
  % l = handle to the axis on which hit rate is plotted
  % last_win = the trial # for which the last window was computed.
 

pairs = { ...
    'bout_size', 20; ...
    'good', 0.8; ...
    'plot_title', sprintf('%s:%s (%s)\nHit rates: Look-ahead sliding window', make_title(rat), make_title(task), date) ; ...
    'verbose', 0        ; ...
    'plot_single', 0    ; ...
    'y_min', 0.3        ; ...
    'multiday', 0       ; ...   % when on, doesn't print "50%" and "80%" by indicator lines
    'fsize', 12         ; ...
    'show_to_zero', 0;  ...
    
    };
parse_knownargs(varargin, pairs);

plot_title = [plot_title sprintf(' (%i trials)', bout_size)];
if ~strcmpi(computer, 'MAC'), fsize = 9; end;

load_datafile(rat, task, date(1:end-1), date(end));
hit_history = eval(['saved.' task '_hit_history']);

hit_history = hit_history(find(~isnan(hit_history)));
overall_rate = mean(hit_history);

if plot_single
    binned = hit_history;
    last_win = 0;
else
    last_win = length(hit_history) - (bout_size-1);
    binned = zeros(1,last_win);
    for start_ind = 1:last_win
        binned(start_ind) = mean(hit_history(start_ind:start_ind+(bout_size-1)));
    end;
end;

if plot_single
    x = 1:length(hit_history);
    correct_val = 1.01;
    incorrect_val = 1;
    y = zeros(size(hit_history));
    y(find(hit_history ==1)) = correct_val;
    y(find(hit_history ==0)) = incorrect_val;
    plot(x(find(hit_history==1)), y(find(hit_history ==1)), 'g.', ...
        x(find(hit_history==0)), y(find(hit_history ==0)), 'r.');
else
    % % spline the data for a smoother look
    x = 1:last_win;
    xx = 1:0.01:last_win;
    yy = spline(x, binned, xx);
    l = plot(x,binned, '-k');
    line([1 last_win], [good good], 'LineStyle','--','Color','b');
    line([1 last_win], [0.5 0.5], 'LineStyle', '--', 'Color', 'r');
    if multiday > 0,
        text(last_win, good, sprintf('%2.1f%%', good*100), 'Color','b', 'FontAngle','italic');
        text(last_win, 0.5, sprintf('%2.1f%%', 0.5*100), 'Color','r', 'FontAngle','italic');
    end;

end;
t = title(plot_title);
%set(t,'FontSize',fsize,'FontWeight','bold');
set(gca, 'Tag', 'hrate');


if verbose
    % find contiguous good and not-good windows
    [inds] = find_intersection_points(binned, good);

    % find good bouts
    % NOTE: The assumption here as well as in inter-bout calculation is that
    % the first window is below threshold - so the first direction is UP.
    i=1;
    diffs = [];
    while i < length(inds)
        diffs = [diffs (inds(i+1)-inds(i))];
        i = i+2;
    end;

    % find non-good bouts
    i=2;
    ng_diffs = [];
    while i <= length(inds)-2
        ng_diffs = [ng_diffs (inds(i+1)-inds(i))];
        i=i+2;
    end;

    % get global statistics

    worse = length(find(binned < good));
    text(10, 0.48, ['b < ' num2str(good) ': ' int2str((worse/length(binned))*100) '%']);
    text(10, 0.51, ['Min value: ' sprintf('%2.2f', min(binned))]);
    text(10, 0.45, ['Good Dur (N,X,Av) = (' ...
        num2str(min(diffs)), ', '...
        num2str(max(diffs)), ', '  ...
        sprintf('%2.2f', mean(diffs)) ') win' ]);

    text(10, 0.42, ['Tween (N,X,Av) = (' ...
        num2str(min(ng_diffs)), ', '...
        num2str(max(ng_diffs)), ', '  ...
        sprintf('%2.2f', mean(ng_diffs)) ') win' ]);
end;

h = xlabel('Trial #');
%set(h,'FontSize',fsize, 'FontWeight', 'bold');
avg_text = text(3, y_min+0.02, sprintf('AVG=%2.2f%%', overall_rate*100), 'FontWeight','bold', 'FontSize', fsize);
%ylabel(['Hits']);
if plot_single
    ylim([0.9 1.05]);
    xlim([1 length(hit_history)+2]);
    
    h = ylabel(sprintf('Hit (green) or Miss (red)', bout_size));
    set(h,'FontSize',fsize, 'FontWeight', 'bold');
    h = title(sprintf('%s:%s (%s)\nRaw hits/misses (n=%i)', make_title(rat), make_title(task), date, length(hit_history)));
        %set(h,'FontSize',fsize, 'FontWeight', 'bold');
        set(gcf,'Position', [200 200 6*length(hit_history) 150], 'MenuBar', 'none', 'Toolbar', 'none')
elseif multiday < 1
    axis([0 last_win+15 y_min 1]);
    h = ylabel('Hit rate');
    %set(h,'FontSize',fsize, 'FontWeight', 'bold');
end;

if show_to_zero,
    axis([0 last_win 0 1]);
    set(avg_text,'Position', [3, 0.02]);
end;
h = gca;