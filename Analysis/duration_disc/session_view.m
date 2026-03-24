function [] = session_view(ratname,date,varargin)

% Comprehensive view of many (but not all) task-relevant variable values as
% function of the session.

pairs = { ...
    'f', 14 ; ...
    };
parse_knownargs(varargin,pairs);

ratrow = rat_task_table(ratname);
task = ratrow{1,2};

load_datafile(ratname,date);

hh = eval(['saved.' task '_hit_history']);
idx= find(~isnan(hh)); maxt= max(idx);

% Sound params
if strcmpi(task(1:3),'dua')
    tdur_left = cell2mat(saved_history.ChordSection_Tone_Dur_L);
    tdur_right = cell2mat(saved_history.ChordSection_Tone_Dur_R);

    tfreq_left= saved.ChordSection_pitch1_list; tfreq_left = tfreq_left(1:maxt);%cell2mat(saved_history.ChordSection_Tone_Freq_L);
    tfreq_right= saved.ChordSection_pitch2_list;tfreq_right = tfreq_right(1:maxt);%cell2mat(saved_history.ChordSection_Tone_Freq_R);
else
    
    %tdur_left = cell2mat(saved_history.ChordSection_Tone_Dur1);
    %tdur_right = cell2mat(saved_history.ChordSection_Tone_Dur2);
    tdur_left = saved.ChordSection_tone1_list; tdur_left= tdur_left(1:maxt); 
    tdur_right = saved.ChordSection_tone2_list; tdur_right = tdur_right(1:maxt);
    
    tfreq = cell2mat(saved_history.ChordSection_Tone_Freq);
end;

tone_loc = saved_history.ChordSection_Tone_Loc;
go_loc = saved_history.ChordSection_GO_Loc;

% silent flanking periods
pre_gomin = cell2mat(saved_history.ChordSection_Min_2_GO);
pre_gomax = cell2mat(saved_history.ChordSection_Max_2_GO);
pre_cuemin = cell2mat(saved_history.VpdsSection_MinValidPokeDur);
pre_cuemax = cell2mat(saved_history.VpdsSection_MaxValidPokeDur);
vpd = saved.VpdsSection_vpds_list;


% sharpening stuff
vanilla_on = cell2mat(saved_history.ChordSection_vanilla_on);
logdiff = cell2mat(saved_history.ChordSection_logdiff);

psych_on = 0;
if strcmpi(task(1:3),'dur')
    psych_on = cell2mat(saved_history.ChordSection_psych_on);
else
    psych_on = cell2mat(saved_history.ChordSection_pitch_psych);
end;


% loc logic
goloc = zeros(length(go_loc), 1);
toneloc = zeros(length(tone_loc), 1);

idx = find(strcmpi(go_loc, 'on'));
goloc(idx) = 1;
idx = find(strcmpi(tone_loc, 'on'));
toneloc(idx) = 1;

goloc = zeros(length(go_loc), 1);
toneloc = zeros(length(tone_loc), 1);

idx = find(strcmpi(go_loc, 'on'));
goloc(idx) = 1;
idx = find(strcmpi(tone_loc, 'on'));
toneloc(idx) = 1;

%vol
gospl_left =  cell2mat(saved_history.ChordSection_SoundSPL_L);
gospl_right =cell2mat(saved_history.ChordSection_SoundSPL_R);
tonevol_left =  cell2mat(saved_history.ChordSection_Tone_SPL_L);
tonevol_right =  cell2mat(saved_history.ChordSection_Tone_SPL_R);

% Bad Boy SPL
bbspl = saved_history.TimesSection_BadBoySPL;
bb = zeros(length(bbspl), 1);
i = find(strcmpi(bbspl, 'normal'));
bb(i) = 1;
i = find(strcmpi(bbspl, 'Louder'));
bb(i) = 2;
i = find(strcmpi(bbspl,'Loudest'));
bb(i) = 3;



% Figure 1 Cue parameters
% gcf,
ssize = get(0,'ScreenSize');
BIG_SCR = 1000; % height threshold of big screen
h_offset = 0;
if ssize(4) > BIG_SCR, h_offset = ssize(4)-BIG_SCR; end;% compensate for taller monitors

figure;set(gcf,'Menubar','none','Toolbar','none','Name',['Stimulus & Go ' ...
    'params'],'Position',  [ 41   293+h_offset   454   564]);
subplot(3,2,1); y_offset = 0.1; width = 1/8; height = 0.7; x_offset = 0.05;
%set(gca,'Position',[x_offset y_offset width height]); x_offset= x_offset + 0.17;
plot(1:length(tdur_left), tdur_left, '-b', 1:length(tdur_left), ...
    tdur_right,'-r');
set(gca,'YLim',[0 max(max(tdur_right),max(tdur_left))+0.1]);
ylabel('Tone Duration (s)');
s = sprintf('%s: %s (%s)\nStimulus durations', make_title(ratname), make_title(task), date);
t = title(s); set(t,'FontSize',f);


% Pitch
subplot(3,2,3);
%set(gca,'Position',[x_offset y_offset width height]); x_offset= x_offset+ 0.15;
if strcmpi(task(1:3),'dua')
    plot(1:length(tfreq_left), tfreq_left, '-b', 1:length(tfreq_left), ...
        tfreq_right,'-r');
    set(gca,'YLim',[0 20]);
    
    un = unique(tfreq_left);
    for k = 1:length(un), t=text(min(find(tfreq_left == un(k)))+5, un(k)+2, sprintf('%2.1f',un(k))); 
    set(t,'FontWeight','bold','FontSize',14,'Color','r'); end;

    un = unique(tfreq_right);
    for k = 1:length(un), t=text(min(find(tfreq_right == un(k)))+5, un(k)+2, sprintf('%2.1f',un(k))); 
    set(t,'FontWeight','bold','FontSize',14,'Color','r'); end;

    
else
    plot(1:length(tfreq), tfreq, '-k');
    
    un = unique(tfreq);
    for k = 1:length(un), t=text(min(find(tfreq == un(k)))+2, un(k)+2, sprintf('%2.1f',un(k))); 
    set(t,'FontWeight','bold','FontSize',14,'Color','r'); end;
    set(gca,'YLim',[0 20]);
end;
ylabel('Tone pitch (KHz)');

s = sprintf('Tone frequency');
t = title(s); set(t,'FontSize',f);

% Loc
subplot(3,2,5);
%set(gca,'Position',[x_offset y_offset width height]); x_offset= x_offset+ 0.17;
plot(1:length(goloc), goloc, '.g', 1:length(toneloc), toneloc, '-b');

if rat_task_table(ratname,'is_psych',1) && (sum(toneloc) > 1 || sum(goloc) > 1)
    warndlg('Localization cue is on!!!!');
    set(gca,'Color', 'y');
end;

set(gca, 'YLim', [-1 2], 'YTickLabel', {'', 'off', 'on', ''}, 'YTick', ...
    -1:1:2);

s = sprintf('Tone & GO Localisation');
t = title(s); set(t,'FontSize',f);

% volume
subplot(3,2,2);
%set(gca,'Position',[x_offset y_offset width height]); x_offset= x_offset+ 0.13;
plot(1:length(gospl_left), gospl_left, '-g', 1:length(gospl_left),gospl_right,'.g');
hold on;
plot(1:length(gospl_left), tonevol_left, '.r',1:length(gospl_left), tonevol_right,'-b');

set(gca,'YLim',[0  85]);
ylabel('Volume in SPL');
s = sprintf('Tone & GO Volume');
t = title(s); set(t,'FontSize',f);

% vanilla on
subplot(3,2,4);
%set(gca,'Position',[x_offset y_offset width height]); x_offset= x_offset+ 0.17;
l = plot(1:length(vanilla_on), vanilla_on+3,'-r'); set(l,'Color',[1 0.7 0.7],'LineWidth',2);
hold on;

l = plot(1:length(psych_on), psych_on,'-r'); set(l,'Color',[0.7 1 0.7],'LineWidth',2);

line([1 length(vanilla_on)], [2 2],'Color', [0.5 0.5 0.5],'LineStyle',':');

set(gca, 'YLim', [-1 5], 'YTickLabel', {'off', 'on','off','on'}, 'YTick', ...
    [0 1 3 4]);
t = title(sprintf('Sharpening (PINK)\nPsych trials (BLUE) switches'));
set(t,'FontSize',f);

subplot(3,2,6);
%set(gca,'Position',[x_offset y_offset width height]);
l = plot(1:length(logdiff), logdiff,'.r'); set(l,'Color', [0.5 0 0.5]);
set(gca,'YLim',[0.2 1.2]);
t= title('Logdiff values');
set(t,'FontSize',f);

set(gcf,'Tag','sessionview');

datacursormode on;


%%%%%%%%%%
% FIGURE 1b: Psychometric curve if there were psych trials
%%%%%%%%%%

if sum(psych_on) > 5,
    psychometric_curve(ratname, 0,'usedate', date);
    set(gcf,'Tag','sessionview');
end;

%%%%%%%%%%
% FIGURE 2: Silent periods
%%%%%%%%%%
figure;set(gcf,'Menubar','none','Toolbar','none','Name',['Silent ' ...
    'periods'],'Position',[ 59    11+h_offset   323   293]);
subplot(2,2,[1 2]);
plot(1:length(pre_cuemin), pre_cuemin, '.k', 1:length(pre_cuemin), ...
    pre_cuemax, '.b');

ylabel('Silent period duration (s)');
set(gca,'YLim',[0 max(pre_cuemax)+0.2]);
s = sprintf('%s: %s (%s)\nInitial silent period', make_title(ratname), make_title(task), date);
t = title(s); set(t,'FontSize',f);

subplot(2,2,3);
hist(vpd);
t = title('VPD distr''n'); set(t,'FontSize',f);
set(gca,'XLim',[0 max(vpd)+0.2]); xlabel('VPD length (s)'); ylabel('# trials');

subplot(2,2,4);
plot(1:length(pre_gomin), pre_gomin, '.g', 1:length(pre_gomax), ...
    pre_gomax, '-r');
set(gca,'YLim',[0 0.4]);

ylabel('Silent period duration (s)');
t = title('Post-cue silent period');set(t,'FontSize',f);

set(gcf,'Tag','sessionview');

datacursormode on;

%%%%%%%%%%%%%%%%%%%%
% FIGURE 3: Performance
%%%%%%%%%%%%%%%%%%%%
sessionperf(ratname, task, date);
set(gcf,'Position',[411     2+h_offset   597   561]);
set(gcf,'Tag','sessionview');
datacursormode on;

%%%%%%%%%%%%%%%%%%%%
% FIGURE 4: Penalty params
%%%%%%%%%%%%%%%%%%%%
figure;
% badboyspl
subplot(2,1,1);
set(gcf,'Position',[1082          10+h_offset         360         280] , 'Menubar', 'none','Toolbar','none')
plot(1:length(bb), bb, '.r');
ylabel('BadboySPL');
set(gca,'YTick', 1:3, 'YTickLabel', {'normal','Louder','LOUDEST'}, 'XLim', ...
    [1 length(bb)], 'YLim', [0 4]);
xlabel('Trial #');
s = sprintf('%s: %s (%s)\nBadBoySPL', make_title(ratname), make_title(task), date);
t = title(s); set(t,'FontSize',f);

% lprob
subplot(2,1,2);
lp = lprob(ratname, task, date, 'newfig', 0, 'from', 1);
if rat_task_table(ratname,'is_psych',1) && length(unique(lp)) > 2
    warndlg('LProb is being changed!','LProb alert');
    set(gca,'Color','y');
end;
set(gcf,'Tag','sessionview');
datacursormode on;
%%%%%%%%%%%%%%%%%%%%
% FIGURE 5: Timeout
%%%%%%%%%%%%%%%%%%%%
timeout_count(ratname,task,date);
set(gcf,'Position', [1020         288+h_offset         423         569]);
set(gcf,'Tag','sessionview');
datacursormode on;