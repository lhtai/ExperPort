function [real_slope dist] = monotonicity_test(x,y,varargin)

% Determines level of monotonicity of data (y) as function of x.
% Does a linear fit to data getting slope M.
% Does Monte Carlo simulations (200 of them) and gets slope for each sim.
% Say distribution of these slopes is D.
% Finally, determines how many standard deviations our real slope is from
% the center of D.
%

pairs = { ...
    'figpos', [500 100 400 200] ; ...
    'width', 400 ; ...
    'height', 200 ; ...
    'figtitle', 'No title' ; ...
    'newfig', 1; ...
    'numsim', 500 ; ...
    'graphic', 1; ...
    };
parse_knownargs(varargin, pairs);

p = polyfit(x,y,1);
real_slope = p(1);

slopes = [];
for s = 1:numsim
    newy = y(randperm(length(y)));
    p = polyfit(x,newy,1);
    slopes = [slopes p(1)];
end;

if graphic > 0
    if newfig > 0
        figure;
        figpos = [figpos(1) figpos(2) width height];
        set(gcf,'Position',figpos);
    end;

    hist(slopes);
    hold on;
    line([mean(slopes) mean(slopes)], [0 30], 'Color','r','LineWidth',2);
    line([-1*std(slopes) std(slopes)], [15 15], 'Color','r','LineWidth',2);
    line([real_slope real_slope], [0 30], 'COlor','g','LineWidth',2);


    xlabel('Simulation slope distribution');
    if isempty(find(~isnan(slopes))), minX = -10; maxX = 10; 
    else
        minX = min(slopes)-10; maxX = max(slopes)+10; 
    end;
    set(gca,'XLim',[minX maxX], 'YLim', [0 numsim/4]);

    text(-9, (numsim/4)-5, sprintf('%i sims', numsim));
    title(figtitle);
end;

dist = abs(real_slope - mean(slopes)) / std(slopes);