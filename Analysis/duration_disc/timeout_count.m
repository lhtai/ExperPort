function [tcount] = timeout_count(rat,task,date, varargin)

pairs = { ...
    'show_plot', 1 ; ...
    };
parse_knownargs(varargin,pairs);

  load_datafile(rat,date);
  set_tlen = cell2mat(saved_history.TimesSection_TimeOutLength);
  evs = eval(['saved_history.' task '_LastTrialEvents;']);
  rts = eval(['saved_history.' task '_RealTimeStates;']); rts = rts(1:end-1);
  p = parse_trial(evs,rts);
  
  winsize = 15;
  
  tcount = []; tlen_norm = [];
  for k = 1:rows(p)
       tcount = [tcount rows(p{k}.timeout)];
       if rows(p{k}.timeout) > 0
       diff = p{k}.timeout(:,2) - p{k}.timeout(:,1);
                 tlen_norm = [tlen_norm sum(diff/set_tlen(k))];
       else
         tlen_norm = [tlen_norm 0];
       end;          
  end;
  
  trate = [];
  for k = winsize+1:rows(p)
      trate = [trate mean(tcount(k-winsize:k))];
  end;
 
  if show_plot > 0
  figure;
  set(gcf,'Name', 'Timeout Metrics','Menubar','none','Toolbar','none', ...
          'Position',[859 242 423 569]);
  subplot('Position',[0.05 0.4 0.6 0.6]);
  lbls = {};
  [n x] = hist(tcount); for k = 1:length(n), lbls{k} = sprintf('%i (%i%%)',round(x(k)), round((n(k)/sum(n)) * 100)); end;
  pie(n,lbls);
  xlabel('Timeout #s');
  s = sprintf('%s: %s (%s)\nTO Count Distn.', make_title(rat), make_title(task), date);
t= title(s); set(t,'FontSize',14);
colormap hot;
  
   subplot('Position',[0.7 0.3 0.3 0.3]);
   [n x] =hist(tlen_norm);
  pie(n, x);
  xlabel('Effective timeout #');
  s = sprintf('Norm. TO count');
t=title(s);
set(t,'FontSize',14);
  
%   subplot('Position', [0.1 0.07 0.8 0.2]);
%   plot(1:length(tlen_norm),tlen_norm,'.r');
%   ylabel('Effective timeout #'); xlabel('Trial#');
%   s = sprintf('%s: %s (%s)\nNormalized Timeout Count', make_title(rat), make_title(task), date);
% title(s);
  
 subplot('Position', [0.1 0.07 0.8 0.2]); 
 plot(winsize+1:length(tlen_norm),trate,'.b');
 set(gca,'YLim', [0 2], 'XLim',[winsize+1 length(tlen_norm)],'YTick',0:0.5:2);
 hold on;
 line([winsize+1 length(tlen_norm)],[0.5 0.5],'LineStyle','-','Color', ...
      'g');
 ylabel(sprintf('Timeout rate (winsize=%i)',winsize)); xlabel('Trial#');
 s = sprintf('%s: %s (%s)\nTimeout Rate', make_title(rat), make_title(task), date);
title(s);

  end;