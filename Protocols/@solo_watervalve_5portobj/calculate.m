function [] = calculate(obj, side)
   
   GetSoloFunctionArgs;
   
   if nargin<2, side == 'all'; end;
    
   x_time={left_time,right_time,left2_time,right2_time};
   x_weight={left_weight,right_weight,left2_weight,right2_weight};
   x_dispense={left_dispense,right_dispense,left2_dispense,right2_dispense};
   x_target={left_target,right_target,left2_target,right2_target};
   x_suggest={left_suggest,right_suggest,left2_suggest,right2_suggest};
   x_water={'left1water','right1water','left2water','right2water'};

   i=[];   
   if ismember(side, {'left'})
       i=1;
   elseif ismember(side, {'right'})
       i=2;
   elseif ismember(side, {'left2'})
       i=3;
   elseif ismember(side, {'right2'})
       i=4;
   elseif ismember(side, {'all'})
       i=(1:4);
   end
   for i=i;
       if x_time{i}==0 || x_weight{i}==0
           set(get_ghandle(x_target{i}), 'BackgroundColor', [1 1 1]);
           x_dispense{i}.value = 0;
       else
           x_dispense{i}.value = 1000*x_weight{i}/num_pulses;
           if abs(log(x_dispense{i}/x_target{i})) <= abs(log(1+error_tol/100)),
               set(get_ghandle(x_target{i}), 'BackgroundColor', [0.3 1 0.3]);
           else
               set(get_ghandle(x_target{i}), 'BackgroundColor', [1 0.3 0.3]);
           end;

           newtable = add_entry(table, ' ', x_water{i}, value(x_time{i}), ...
               value(x_dispense{i}));
           [sugg, errid, message] = ...
               interpolate_value(newtable, x_water{i}, value(x_target{i}),...
               'maxdistance', Inf);
           if isnan(sugg), % Try again looking within 30 days
               [sugg, errid, message] = ...
                   interpolate_value(newtable, x_water{i},value(x_target{i}),...
                   'maxdistance', Inf, 'maxdays', 30);
               if isnan(sugg), error(message); end;
           end;
           x_suggest{i}.value = round(sugg*1000)/1000;
       end
   end
   
   
   % --------

   if strcmp(side, 'generate')
       for i=1:length(x_water)
           [sugg, errid, message] = ...
               interpolate_value(table,x_water{i}, value(x_target{i}), ...
               'maxdistance', Inf);
           if isnan(sugg), % Try again looking within 30 days
               [sugg, errid, message] = ...
                   interpolate_value(table,x_water{i},value(x_target{i}),'maxdistance', ...
                   Inf, 'maxdays_warning', 30);
               if isnan(sugg), error(message); end;
           end;
           x_suggest.value = round(sugg*1000)/1000;
       end
   end