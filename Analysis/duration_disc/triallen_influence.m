function [outdata] = triallen_influence(ratname, varargin)
% This script works for duration_discobj
% In the case where the short and long tone trial durations are mostly
% non-overlapping, analyzes the rat's performance in the section that
% _does_ overlap.
% The goal is to retrospectively determine if the rat made its decision
% based on poke duration. If a 'hit' were defined relative to the poke
% duration midpoint (instead of our intention where a 'hit' is relative
% to the tone duration midpoint), how well is the rat doing?

pairs =  { ...
    'from', '000000'; ...
    'to', '999999'; ...
    'yoff',100; ...
    'graphic', 1 ; ...
    'verbose', 1 ; ...
    'sharp', 0 ; ... % if true, uses dates for sharpening stage
    'psych_before', 0; ... % if true, uses dates for psychometric curves prior to lesion
    'psych_after', 0 ; ... % if true, uses dates for psych curves after lesion
    };
parse_knownargs(varargin, pairs);

ratrow = rat_task_table(ratname);
task = ratrow{1,2};

if sharp > 0, 
    d = ratrow{1,3}; from = d{1}; to = d{2};
elseif psych_before
        d = ratrow{1,4}; from = d{1}; to = d{2};
elseif psych_after
        d = ratrow{1,5}; from = d{1}; to = d{2};
end;

        
fields = {'MinValidPokeDur','MaxValidPokeDur', 'Min_2_GO', ...
    'Max_2_GO', 'dur_short','dur_long',...
    'psych','vpd','prechord','logdiff', ...
    'sides'};

get_fields(ratname, 'from', from, 'to',to,'datafields',fields);

% Change names
% filter any psychometric trials
% Remember, this is removing trials across days!!!!!
idx = find(psych < 1);
numpsych =find(psych>0);

for f = 1:length(fields)
    eval([fields{f} ' = ' fields{f} '(idx);']);
end;
hit_history=hit_history(idx);
%
%     MinValidPokeDur = MinValidPokeDur(idx);
% MaxValidPokeDur = MaxValidPokeDur(idx);
% Min_2_GO = Min_2_GO(idx);
% Max_2_GO = Max_2_GO(idx);
% dur_short = dur_short(idx);
% dur_long = dur_long(idx);
% psych = psych(idx);
% vpd = vpd(idx);
% prechord = prechord(idx);
%
% logdiff = logdiff(idx);

fprintf(1,'Psych=%i, so after filtering=%i and %i\n', length(numpsych), length(vpd), length(MinValidPokeDur));

nopsychtr = length(idx);

% ------------------------------------
% Get variable period ranges
% ------------------------------------

if length(unique(MinValidPokeDur)) > 1 || length(unique(MaxValidPokeDur))>1, error('>1 Pre-sound range. Check datafile'); ...
end;
if length(unique(Min_2_GO)) > 1 || length(unique(Max_2_GO))>1, error('>1 Post-sound range. Check datafile'); ...
end;

pre_min = MinValidPokeDur(1);
pre_max = MaxValidPokeDur(1);
post_min = Min_2_GO(1);
post_max = Max_2_GO(1);

unld = unique(logdiff);

outdata = {};

hit_array = []; % r-by-2 matrix; column1: logdiff; column 2: average hit rate
for g = 1:length(unld)
    idx = find(logdiff == unld(g));
    if length(idx) > 5

        outdata{end+1,1} = unld(g);

        if verbose > 0
            fprintf(1,'\n\nLogdiff %1.1f\n', unld(g));
        end;
        idx = find(logdiff == unld(g));
        logd_short = dur_short(idx);
        logd_long = dur_long(idx);
        pre = vpd(idx);
        post = prechord(idx);
        logd_sides = sides(idx);
        hh = hit_history(idx);

        % trial length distribution
        if length(unique(logd_short)) > 1 || length(unique(logd_long))>1,
            error('>1 tone pair! check datafile');
        end;
        

        logd_short = logd_short(1);
        logd_long = logd_long(1);

        % store hits
        hit_array = [hit_array; unld(g) mean(hh)];
        
        if verbose > 0
            % Print summary info
            fprintf(1,'VPD specified range: [%1.1f, %1.1f]\n', pre_min, pre_max);
            fprintf(1,'VPD sampled extremes: [%1.1f, %1.1f]\n', min(pre), max(pre));
            fprintf(1,'Post sampled extremes: [%1.1f, %1.1f]\n', min(post), max(post));
            fprintf(1,'Short tone: %1.1f, Long tone: %1.1f\n', logd_short*1000, logd_long*1000);
        end;


        % ------------------------------------
        % Calculate trial length
        % ------------------------------------

        stim = zeros(size(logd_sides)); stim(find(logd_sides > 0)) = logd_short;
        stim(find(logd_sides < 1)) = logd_long;
        trial_length = stim + pre + post;

        idx_left = find(logd_sides > 0);
        idx_right = find(logd_sides < 1);

        short_realtrials = trial_length(idx_left);
        long_realtrials = trial_length(idx_right);
        if verbose > 0
            fprintf(1,'Short trials: %1.1f-%1.1f\n', min(short_realtrials), max(short_realtrials));
            fprintf(1,'Long trials: %1.1f-%1.1f\n',min(long_realtrials), max(long_realtrials));

        end;
        % Plot trial length distribution

        w=get(0,'ScreenSize');
        if graphic > 0
            figure;
            %set(gcf, 'Position', [10 g*300, 0.9*1000, 220]);
            set(gcf, 'Position', [10 g*300, 0.9*1200, 220]);
%            set(gcf,'Menubar','none','Toolbar','none');

            axes('position',[0.04 0.2 0.15 0.5]);
            hist(short_realtrials);
            p=findobj(gca,'Type','patch'); set(p,'FaceColor', [1 0 0],'EdgeColor',[1 0 0],'facealpha',0.75);
            hold on;
            hist(long_realtrials);
            p=findobj(gca,'Type','patch');
            set(p,'facealpha',0.25, 'EdgeColor','none');

            title('Trial length distribution');
            xlabel('Trial length (s)');
            ylabel('#trials');
            %   legend({'Short','Long'})

            t=text(0.1, 10,sprintf('n=%i',length(long_realtrials))); set(t,'Color','b');
            text(0.1, 5,sprintf('n=%i',length(short_realtrials)), 'Color','r');
            ymax = get(gca,'Position'); xmax=get(gca,'XLim');
            text(0.1, 15, sprintf('n=%i',length(idx)), 'Color','k','FontWeight','bold','FontSize',12);

        end;
        % -------------------
        % Look at side choice as a function of tone and trial length
        % -------------------

        side_choice = zeros(size(hh));

        % side_choice = 1 means 'chose left'
        % side_choice = 0 means 'chose right'
        side_choice(find(logd_sides > 0 & hh > 0)) = 1; % short tone trial correct
        side_choice(find(logd_sides < 1 & hh < 1)) = 1; % long tone trial incorrect

        side_choice_longt = side_choice(idx_right);
        side_choice_shortt = side_choice(idx_left);

        % Make sure side_choice is infact what we think it is
        tmp = side_choice(find(logd_sides > 0 & hh < 1)); if sum(tmp) > 0, ...
                error('side_choice defined inccorectly!'); end;
        tmp = side_choice(find(logd_sides < 1 & hh > 0)); if sum(tmp) > 0, ...
                error('side_choice defined incorrectly!'); end;

        % Get side choice rate as fn of trial length
        numbins = 10;
        [xshort binned_hits_short sd_hit_short] = bin_hits(short_realtrials, numbins, ...
            side_choice_shortt);
        % Want frequency going RIGHT
        % for short trials
        binned_hits_short = 100 - binned_hits_short;

        [xlong binned_hits_long sd_hit_long] = bin_hits(long_realtrials, numbins, side_choice_longt);

        % ------
        % Plot frequency of "Error" for both short and long trials
        % --------


        corrshort=corrcoef(xshort', sd_hit_short');
        corrlong=corrcoef(xlong, sd_hit_long);

        outdata{end,2} = corrshort(1,2);
        outdata{end,3} = corrlong(1,2);

        if graphic > 0
            axes('position',[0.25 0.15 0.5 0.7]);
            l = errorbar(xlong, binned_hits_long, sd_hit_long, sd_hit_long, '.b','MarkerSize',20);
            hold on;

            l = errorbar(xshort, 100-binned_hits_short,sd_hit_short,sd_hit_short, '.r','MarkerSize',18);
            line([min(xshort) max(xlong)], [75 75], 'LineStyle', ':', 'Color','r');
            set(gca,'XLim', [0 xlong(end) + 0.3]);


            % Show correlation coeff
            t=text(0.1, 100, sprintf('r=%1.2f',corrshort(1,2)), 'Color','k','FontSize',12,'FontWeight','bold');
            if abs(corrshort(1,2) > 0.55), set(t,'BackgroundColor','y'); end;
            t=text(0.1, 10, sprintf('r=%1.2f',corrlong(1,2)), 'Color','k','FontSize',12, 'FontWeight','bold');
            if abs(corrlong(1,2) > 0.55), set(t,'BackgroundColor','y'); end;

            t=xlabel('Trial length (seconds)');
            set(t,'FontSize',12,'FontWeight','bold');
            t=ylabel({'frequency of reporting "Short" (%)'});

            set(t,'FontSize',12,'FontWeight','bold');
            set(gca,'YLim',[0 110],'YTick',0:10:100);

            %  legend({'Long tones','Short tones'});
            t=sprintf('%s (%s-%s): Log difference of %1.1f',ratname, from, to,unld(g));
            title(t);
        end;

        % calculate monotonicity
        if graphic > 0
            axes('position',[0.8 0.55 0.15 0.3]);
            [slope dist] = monotonicity_test(xshort, sd_hit_short,'figtitle', 'Monotonicity test:SHORT','newfig',0);
            set(gca,'YTIck',[],'XTick',[]); xlabel('');
            if dist > 2, set(gca,'Color', 'y');end;
            if verbose > 0
                fprintf(1,'\nMonotonicity distance: %1.1f', dist);
            end;
            axes('position',[0.8 0.05 0.15 0.3]);
            [slope dist] = monotonicity_test(xlong, sd_hit_long,'figtitle', 'Monotonicity test:LONG','newfig',0);
            if dist > 2, set(gca,'Color','y'); end;
            if verbose >0
                fprintf(1,'\nMonotonicity distance: %1.1f', dist);
            end;
            set(gca,'YTIck',[],'XTick',[]); xlabel('');
        else
            [shortslope shortdist] = monotonicity_test(xshort, sd_hit_short,'graphic',0);
            [longslope longdist] = monotonicity_test(xlong, sd_hit_long,'graphic',0);
            outdata{end,4} = shortslope;
            outdata{end,5} = shortdist;
            outdata{end,6} = longslope;
            outdata{end,7} = longdist;
        end;
    end;
end;

figure;
plot(hit_array(:,1), hit_array(:,2), '.k','MarkerSize',20);
title('Hit rate for different tone pairs');
ylabel('% success');
xlabel('Logdiff');


% Bins the range "to_bin" into "numbins" equally-spaced bins
% For each bin, calculates the hit rate.
% Returns: 1) The # of entries in each bin
%  2) The mean hit rate for the bin
function [x binned_hrate binned_sem] = bin_hits(to_bin, numbins, hits)
idx_crosschk = [];
binwidth = (max(to_bin) - min(to_bin)) / numbins;
[n,x] = hist(to_bin,numbins);
binned_hrate = []; binned_sem = [];
idx_so_far = []; % avoid rebinning
for k = 1:numbins
    idx=[];
    if k == 1,
        idx = find(to_bin < x(k));
    end;
    idx = [ idx find(to_bin > (x(k)-(binwidth/2)) & ...
        to_bin <= (x(k)+(binwidth/2)) )];
    idx = unique(idx);

    idx = setdiff(idx, idx_so_far);
    idx_so_far = [idx_so_far idx];
    idx_crosschk = [ idx_crosschk  length(idx)];

    hitbin = hits(idx); hitbin = hitbin*100;
    binned_hrate = [binned_hrate mean(hitbin);];
    binned_sem = [binned_sem std(hitbin)/sqrt(length(hitbin))];

end;
%idx_crosschk
%n