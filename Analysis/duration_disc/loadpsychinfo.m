function [] = loadpsychinfo(ratname,varargin)
% Looks at a variety of performance metrics for psychometric sessions,
% showing summary graphs for each one

% When 'justgetdata' flag is used, the following fields are assigned in the
% caller's namespace:
% bias_val
% weber
% cpoke_stats, apoke_stats
% means_hh, sem_hh, lds
pairs = { ...
    'binmin', 200 ; ...
    'binmax', 500 ; ...
    'infile', 'psych' ; ...
    'bgcolor', 'grey'; ... % background color of figures
    'justgetdata', 0 ; ... % if true, doesn't plot anything, just assigns data in caller's namespace
                           % see comments above for fields assigned
    };
parse_knownargs(varargin,pairs);

switch bgcolor
    case 'grey', bgcolor = [0.8 0.8 0.8];
    case 'red', bgcolor = [1 0.8 0.8];
    case 'blue', bgcolor = [0.8 0.8 1];
    case 'green', bgcolor = [0.8 1 0.8];
    otherwise bgcolor = [0.8 0.8 0.8];
end;

global Solo_datadir;
if isempty(Solo_datadir), mystartup; end;
outdir = [Solo_datadir filesep 'Data' filesep ratname filesep];
fname = [outdir infile '.mat'];

load(fname);

%Fields are: 'dates','logdiff', 'hit_history','numtrials',
%'logflag','psychflag','left_tone','right_tone', 'side_list');

% ------------------------------------------------------
% Hit history plot
% ------------------------------------------------------

if ~justgetdata

    figure;
    set(gcf,'Position', [400         852        900         220],'COlor', bgcolor);

    %plot(1:length(hit_history),hit_history,'.r'); hold on;
    axes;
    patch([0 0 sum(numtrials) sum(numtrials)], [0 0.5 0.5 0],[1 0.8 0.8]); hold on;
    %patch([0 0 sum(numtrials) sum(numtrials)], [0.5 0.8 0.8 0.5],[1 0.8 0.6]);
    patch([0 0 sum(numtrials) sum(numtrials)], [0.8 1 1 0.8],[1 1 0.6]);
    plot_hitrate(hit_history,numtrials);
    draw_separators(numtrials,0,1);
    offset=0;
    for k = 1:length(numtrials),
        t= text(offset+ 10, 1.05, dates{k});
        set(t,'FontWeight','bold');
        offset=offset+numtrials(k);
    end;
    %title('Hit history (Raw)');
    pos = get(gca,'Position');
    set(gca,'Position',[0.04 0.5 0.9 0.35],'XLim',[0 sum(numtrials)],'XTick',[sum(numtrials)]);
    title('Hit rate through the sessions');


    % tones plot
    axes;
    plot(1:length(left_tone), left_tone,'-r'); hold on;
    plot(1:length(right_tone), right_tone,'-b');
    draw_separators(numtrials,0,1);
    ylabel('Logdiff');
    pos = get(gca,'Position');
    set(gca,'Position',[0.04 0.1 0.9 0.3],'XLim',[0 sum(numtrials)],'XTick',[sum(numtrials)],'YLim',[0.1 0.6]);


end;
% ------------------------------------------------------
% psych curve
% ------------------------------------------------------
[xcomm xfin xmid weber] = plot_psych_curve(left_tone, right_tone, hit_history, numtrials, psychflag, side_list, binmin,binmax,'justgetdata', justgetdata);
if ~justgetdata
    set(gcf,'Position',[0    140   530   250],'Color', bgcolor);
end;
bias_val = exp(xmid) - sqrt(binmin*binmax);

% ------------------------------------------------------
% Weber & bias_val plot
% ------------------------------------------------------
if ~justgetdata
    figure;
    set(gcf,'Position',[800 130 440 260],'Color', bgcolor);
    %axes('Position',[0.1 0.55 0.5 0.4]);
    subplot(2,1,1);
    l=plot(1:length(weber),weber,'.g');
    set(l,'Color',[0.32 0.49,1], 'MarkerSize',20);
    xlabel('Day'); ylabel('Weber ratio');
    set(gca,'YLim',[0.15 0.3], 'YTick',0.15:0.05:0.3);
    title('Behaviour of Weber ratio over days');

    %axes('Position',[0.1 0.1 0.5 0.3]);

    subplot(2,1,2);
    l=plot(1:length(bias_val), bias_val,'.g');
    set(l,'Color',[0.32 0.49,1], 'MarkerSize',20);
    hold on;
    if max(bias_val) > 0,
        text(1, max(bias_val)+5,'Right bias_val', 'Color', 'r','FontWeight','bold');
    else
        text(1, min(bias_val)-5, 'Left bias_val', 'COlor','r', 'FontWEight','bold');
    end;


    xlabel('Day'); ylabel('bias_val (ms)');
    title('Behavior of bias_val over days');
    set(gca,'YLim', [min(bias_val)-10 max(bias_val)+10]);
end;


% ------------------------------------------------------
% proportion graph
% ------------------------------------------------------
if justgetdata
else
    inc_dots = 0;
    show_proportions(psychflag, logdiff, numtrials,dates,'inc_dotdisplay',inc_dots,'bgcolor', bgcolor);
    if inc_dots > 0
        set(gcf,'Position',[420   500   668   522]);
    else
        set(gcf,'Position',[420   500   668   320]);
    end;
end;

% ------------------------------------------------------
% Overall performance metric: Hit rate, Weber ratio, bias_val
% ------------------------------------------------------

% show overall hit rate
lds = {};
means_hh = [];
sem_hh = [];
% first for all logdiffs
unld = unique(logdiff);
nonpsych = find(psychflag < 1);
for k = 1:length(unld)
    idx = find(logdiff == unld(k));
    idx= intersect(idx, nonpsych);
    if length(idx) > 5
        hh = hit_history(idx);
        means_hh = horzcat(means_hh, mean(hh));
        sem_hh = horzcat(sem_hh, std(hh)/sqrt(length(hh)));
        lds = horzcat(lds, num2str(unld(k)));
    end;
end;
% now overall non-psych hit rate
hh = hit_history(find(psychflag < 1));
no_hh = hh;
means_hh = horzcat(means_hh, mean(hh));
sem_hh = horzcat(sem_hh, std(hh)/sqrt(length(hh)));
lds = horzcat(lds, 'v');

% now overall psych hit rate
hh = hit_history(find(psychflag > 0));
ps_hh=hh;
means_hh = horzcat(means_hh, mean(hh));
sem_hh = horzcat(sem_hh, std(hh)/sqrt(length(hh)));
lds =horzcat(lds, 'ps');

if ~justgetdata
    figure; set(gcf,'Position',[0 350 250 500],'Color',bgcolor);

    subplot(3,1,1);% Average hit rate

    p=patch([0 0 2 2],[0 0.5 0.5 0], [1 0 0]);
    set(p,'facealpha',0.2,'EdgeColor','none'); hold on;
    p=patch([0 0 2 2],[0.8 1 1 0.8], [1 1 0]);
    set(p,'facealpha',0.2,'EdgeColor','none'); hold on;

    barweb(means_hh, sem_hh, 0.5, [], [],'Rat','Avg. hit rate (%) (SEM)');

    set(gca,'YLim',[0.5 1], 'YTick',0.5:0.1:1, 'YTickLabel',50:10:100,'XTick',0.7:0.15:1.3,'XTickLabel',lds);
    title('Overall success rate');
    t=text(1.2, 0.9, sprintf('%2.0f%% (%2.0f)\nPs: %2.0f%% (%2.0f)', ...
        mean(no_hh)*100, std(no_hh*100)/sqrt(length(no_hh)), mean(ps_hh)*100, std(ps_hh*100)/sqrt(length(ps_hh))));
    set(t,'FontSize',12);

    subplot(3,1,2);
    barweb(mean(weber), std(weber), 0.25, ratname, [],'Rat', 'Average weber (SD)');
    set(gcf,'Color',bgcolor);
    title('Overall Weber ratio');
    t=text(1.2, 0.1, sprintf('%1.2f (%1.2f)', mean(weber), std(weber)));
    set(t,'FontWeight','bold','FontSize',14);

    subplot(3,1,3);
    bias_val = exp(xmid) - sqrt(binmin*binmax);
    barweb(mean(bias_val), std(bias_val), 0.25, ratname, [],'Rat','Average bias_val (ms) (SD)');
    bias_valdir = 'LEFT'; if mean(bias_val) > 0, bias_valdir='RIGHT'; end;
    t=text(1.2, 20, sprintf('%2.0fms (%2.0f)\nto the\n%s', round(mean(bias_val)), round(std(bias_val)),bias_valdir));
    set(t,'FontWeight','bold','FontSize',14);
    title('Overall bias_val');
end;


% ------------------------------------------------------
% finally, graph of event analysis
% ------------------------------------------------------


[cpoke_stats apoke_stats] = events_summary(ratname, 'use_file', 1, 'infile', infile, 'graphic', ~justgetdata);
cpoke_stats = cpoke_stats(:,2);
apoke_stats = apoke_stats(:,2);
if ~justgetdata
    figure;
    subplot(2,1,1);
    barweb(mean(cpoke_stats), std(cpoke_stats), 0.25, ratname, [],'Rat','Time till trial initiation (SD)');
    subplot(2,1,2);
    barweb(mean(apoke_stats), std(apoke_stats), 0.25, ratname, [],'Rat','Time till answer poke (ms) (SD)');
end;


% ------------------------------------------------------
% Assigning variables in caller's namespace
% ------------------------------------------------------
if justgetdata
    fields = {'bias_val','weber','means_hh','sem_hh', 'lds', 'cpoke_stats', 'apoke_stats'};
    for i = 1:length(fields)
    assignin('caller',fields{i}, eval(fields{i}));
    end;
end;


% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Calculates and plots hit rate
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [] = plot_hitrate(hit_history,numtrials)
bout_size=15;
good=0.8;


% lookback hit rate
last_win = length(hit_history) - (bout_size-1);
first_win = bout_size;
binned = zeros(1, length(hit_history)-(bout_size-1));
for idx = bout_size:length(hit_history)
    start_idx = max(1, (idx-bout_size)+1);
    binned(idx - (bout_size-1)) = mean(hit_history(start_idx:idx));
end;

start_idx = 1; end_idx = last_win;

x = start_idx:end_idx;
xx = start_idx:0.01:end_idx;
yy = spline(x, binned, xx);
l = plot(x,binned, '-k');
line([start_idx end_idx], [good good], 'LineStyle','--','Color','b');
line([start_idx end_idx], [0.5 0.5], 'LineStyle', '--', 'Color', 'r');

%set(t,'FontSize',14,'FontWeight','bold');
xlabel('Trial #');
ylabel('Hit rate');
set(gca,'YLim',[0.35 1.1]);

offset =0;
for k=1:length(numtrials)
    currhh = hit_history(offset+1:offset+numtrials(k));
    t=text(offset+(numtrials(k)/2), 0.4, sprintf('%i', round(mean(currhh) * 100)));
    set(t,'FontWeight','bold');
    offset = offset+numtrials(k);
end;

% Draws vertical lines separating session info
function [] = draw_separators(numtrials,low,hi);
offset=0;
for k = 1:length(numtrials),
    offset=offset+numtrials(k);
    line([offset offset], [low hi], 'LineStyle','-', 'Color','k');

end


% Plots the logistic-fitted psychometric graph
% Returns the output of get_weber but amassed into an array
function [xcomm xfin xmid weber] = plot_psych_curve(ltone, rtone, hit_history, numtrials, psych_on, slist,binmin,binmax,varargin)
pairs = { ...
    'justgetdata', 1; ...
    };
parse_knownargs(varargin, pairs);
%binmin = 200;
%binmax = 500;
num_bins =8 ;
[dummy bins] = generate_bins(binmin, binmax, num_bins);
replong = zeros(1,cols(bins)-1); tally = zeros(1, cols(bins)-1);

xcomm = [];
xfin = [];
xmid =[];
weber =[];

offset = 0;
for d = 1:length(numtrials)
    % Set up tones array
    t1 = ltone(offset+1:offset+numtrials(d));
    t2 = rtone(offset+1:offset+numtrials(d));
    sides = slist(offset+1:offset+numtrials(d));
    hh = hit_history(offset+1:offset+numtrials(d));
    psych = psych_on(offset+1:offset+numtrials(d));

    left = 1; right = 1-left;
    tones = zeros(size(t1));

    tones(find(sides == left)) = t1(find(sides == left));
    tones(find(sides == right)) = t2(find(sides == right));

    % Set up "reported long array"
    left_t = find(sides == left);
    rep_long = hh;
    rep_long(intersect(left_t, find(hh == 0))) = 1;
    rep_long(intersect(left_t,find(hh==1))) = 0;

    % now get psychometric trials

    trials = find(psych > 0);

    if ~isempty(trials)

        % Analyse only psychometric trials
        rep_long = rep_long(trials);
        tones = tones(trials) * 1000;

        % need to do this for LHS endpoint; everything else is taken care
        % of

        idx = find(tones == bins(1));
        tally(1) = tally(1) + length(idx); replong(1) = replong(1) + sum(rep_long(idx));

        curr_replong = sum(rep_long(idx));
        curr_tally = length(idx);

        for k = 2:length(bins)
            idx = intersect(find(tones > bins(k-1)), find(tones <= bins(k)));
            tally(k-1) = tally(k-1) + length(idx);
            replong(k-1) = replong(k-1) + sum(rep_long(idx));

            curr_replong = horzcat(curr_replong, sum(rep_long(idx)));
            curr_tally = horzcat(curr_tally, length(idx));

        end;

        % Now calculate weber for current session
        [xc xf xm wbr] = get_session_weber(replong, tally, bins);
        xcomm=horzcat(xcomm, xc);
        xfin=horzcat(xfin, xf);
        xmid=horzcat(xmid, xm);
        weber=horzcat(weber, wbr);
    end;

    offset = offset+numtrials(d);
end;

% now plot
p = replong ./ tally;
variance = (p .* (1-p)) ./ tally ;
stdev = sqrt(variance);

% perform logistic regression and calculate Weber ratio
x = log(bins(1:end-1));
b = glmfit(x', [replong; tally]', 'binomial');
minx = min(x) - 1;
maxx = max(x) + 1;
xx = minx:(maxx-minx)/100:maxx;
yy = glmval(b, xx, 'logit');
[overall_xc, overall_xf, overall_xmid, overall_weber] = get_weber(xx,yy);
%minus_sd = normcdf(-1); plus_sd = normcdf(1);
mp = log(sqrt(binmin*binmax));
bias_val = exp(overall_xmid)-exp(mp);


if ~justgetdata
    fprintf(1,'Midpoint is: %1.1f\n',exp(overall_xmid));
    fprintf(1,'bias_val is: %1.1f\n', exp(overall_xmid)-exp(mp));
    % Plotting begins here ---------------------------
    fig = figure;
    %set(gcf,
    %        'Name', sprintf('%s: Pooled psychometric trials', rat));
    curr_x = 0.05; curr_width = 0.4;
    axes('Position', [curr_x 0.15 curr_width 0.75]);
    bar(bins(1:end-1), tally, 'stacked');
    h = findobj(gcf,'Type','patch');
    set(h,'facealpha',0.5,'FaceColor','r','EdgeColor','r');
    for k = 1:length(bins)-1
        h = text(bins(k)-10, tally(k)+(0.08*tally(k)), int2str(tally(k)));
        set(h, 'FontSize',12,'FontWeight','bold');
    end;
    xlabel('Bins of tone duration (milliseconds)');
    ylabel('Sample size (n)');
    title('# trials in each bin');
    axis([binmin-25 binmax+25 0 max(tally)+(0.1*max(tally))]);
    curr_x = curr_x + 0.5;


    axes('Position', [curr_x 0.15 curr_width 0.75]);
    graf = plot(xx, yy, '-r'); set(graf, 'LineWidth', 1);hold on;

    graf = errorbar(log(bins(1:end-1)), p, stdev, stdev, '.r');
    set(graf, 'MarkerSize',10,'LineWidth',1);
    set(gca,'XTick', log(bins(1:end-1)),'YTick',0:0.2:1,'YTickLabel',[0:20:100]);
    set(gca, 'XTickLabel',bins(1:end-1));

    for k = 1:length(bins)-1
        ypos = p(k)+stdev(k)+0.04;
        h = text(log(bins(k))-0.03, ypos, sprintf('%i%%',round(p(k)*100)));
        set(h, 'FontSize',10, 'FontWeight','bold');
    end;

    text(log(binmin), 1, sprintf('MP\t%ims\nbias_val\t%ims', round(exp(overall_xmid)), round(exp(overall_xmid)-exp(mp))));

    axis([log(binmin)-0.1 log(binmax)+0.1 0 1.1])
    t= xlabel('Tone Duration (ms)'); set(t,'FontSize',12,'FontWeight','bold');
    t= ylabel('frequency of reporting "Long" (%)'); set(t,'FontSize',16,'FontWeight','bold');
    title('Overall psychometric curve');
    set(t, 'FontSize', 10, 'FontWeight', 'bold');

    set(fig, 'Position', [225 279 800 419]);
end;

% Given a set of pairs of signal-responses, does a logistic fit
% Returns the signal values -1SD, 0, +1SD away from the mean.
% Also returns the weber ratio
function [xcomm xmid xfin weber] = get_session_weber(replong,total,bins)
x = log(bins(1:end-1));
b = glmfit(x', [replong; total]', 'binomial');
minx = min(x) - 1;
maxx = max(x) + 1;
xx = minx:(maxx-minx)/100:maxx;
yy = glmval(b, xx, 'logit');
[xcomm, xfin, xmid, weber] = get_weber(xx,yy);
return;

function [] = show_proportions(psychflag, logdiff, numtrials,dates, varargin)
pairs = { ...
    'justgetdata', 0 ; ...
    'inc_dotdisplay', 0 ; ...
    'bgcolor', [0.8 0.8 0.8] ; ...
    };
parse_knownargs(varargin,pairs);

numrows=3;
if inc_dotdisplay < 1, numrows = 2; end;


ohfive_prop = [];
ohfour_prop = [];
psych_prop = []; % proportion of trials with psychflag > 0
offset = 0;
for k = 1:length(numtrials)
    templd = logdiff(offset+1:offset+numtrials(k));
    ct =length(find(templd == 0.5));
    ohfive_prop = [ohfive_prop ct/numtrials(k)];
    ct = length(find(templd == 0.4));
    ohfour_prop = [ohfour_prop ct/numtrials(k)];

    % now psych proportion
    psychcurr = psychflag(offset+1:offset+numtrials(k));
    psych_ct = length(find(psychcurr > 0));
    psych_prop = [psych_prop (psych_ct/numtrials(k))];
    offset = offset+numtrials(k);
end;

if ~justgetdata
    figure; set(gcf,'Color',bgcolor); %plotting starts here ----
    subplot(numrows,1,1);
    for k = 1:length(numtrials)
        patch([k-0.2 k+0.2 k+0.2 k-0.2],[0 0 ohfive_prop(k) ohfive_prop(k)], [0.4 0.4 0.4]); hold on;
        patch([k-0.2 k+0.2 k+0.2 k-0.2],[ohfive_prop(k) ohfive_prop(k) ohfive_prop(k)+ohfour_prop(k) ohfive_prop(k)+ohfour_prop(k)], [0.2 0.2 0.2]);
        patch([k-0.2 k+0.2 k+0.2 k-0.2],[ohfive_prop(k)+ohfour_prop(k) ohfive_prop(k)+ohfour_prop(k) 1 1], [0.8 0 0]);

    end;
    for k = 1:length(numtrials),
        t= text(k-0.5, 0.3,dates{k},'Rotation',90,'FontWeight','bold');
        set(t,'FontWeight','bold');
        offset=offset+numtrials(k);
    end;
    set(gca,'XLim', [-1 length(numtrials)+2],'YLim', [0 1.1],'YTick',[0 0.5 1], 'XTick',[]);
    title('Time spent in task epochs - Cumulative histogram view');

    if inc_dotdisplay > 0
        subplot(numrows,1,3);
        l=plot(1:length(ohfive_prop), ohfive_prop, '.r'); set(l,'Color',[0.4 0.4 0.4]); hold on;
        l=plot(1:length(ohfour_prop), ohfour_prop, '.g'); set(l,'Color',[0.2 0.2 0.2]);
        l=plot(1:length(psych_prop), psych_prop, '.b');set(l,'Color',[0.8 0 0]);
        set(gca,'XLim', [-1 length(numtrials)+2],'YLim', [0 1.5],'XTick',[], 'YTick', [0 0.5 1]);
        legend({'0.5', '0.4', 'Psych'},'Location', 'NorthWest');
        set(gcf,'Position',[ 420   625   773   151]);
        title('Time spent in task epochs - dots view');
    end;

    subplot(numrows,1,2);
    boxplot([ohfive_prop', ohfour_prop', psych_prop'],'labels',{'0.5', '0.4', 'Psychometric'},'width',0.3); hold on;
    vals = [0 0.25 0.5 0.75 1];
    for k = 1:length(vals)
        line([0 4], [vals(k) vals(k)], 'Color','r', 'LineStyle',':'); hold on;
    end;
    set(gca,'YLim',[-0.2 1.2], 'YTick',vals);
    patch([0 4 4 0],[1 1 2 2], [1 1 0.8]);
    title('Box plot of proportions');
end;
