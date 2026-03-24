function [] = add_entry(obj)
   
   GetSoloFunctionArgs;
   % SoloFunctionAddVars('add_entry', 'ro_args',{'right_time','left_time', ...
   %                 'right_dispense', 'left_dispense', 'initials'}, ...
   %                 'rw_args', {'table', 'list_table'});
   

   if isempty(value(initials)),
      errordlg(['Please enter your initials before trying to add an ' ...
                'entry']);
      return;
   end;
   
   x_time={left_time,right_time,left2_time,right2_time};

   x_dispense={left_dispense,right_dispense,left2_dispense,right2_dispense};
   x_water={'left1water','right1water','left2water','right2water'};
   x_str={};

    for i=1:4
       if x_time{i}~=0 && x_dispense{i}~=0;
          x_str{i} = sprintf('%s:  %.3f secs -->  %.1f ul', x_water{i}, ...
                         value(x_time{i}), value(x_dispense{i}));
       else
          x_str{i} = '';
       end;
    end

   if isempty(x_str{1})&& isempty(x_str{2})&& isempty(x_str{3})&& ...
       isempty(x_str{4}), return; end;
   
   bn = questdlg({'Are you SURE you want to permanently add this entry?'; ...
                  ' ' ; ...
                  ['Did you FLUSH the valves before measuring, to make ' ...
                   'sure there were no bubbles? Did you weigh the water ' ...
                   'CAREFULLY?'] ;  
                  ' ' ; ...                  
                  x_str{1}; ...
                  x_str{2}; ...
                  x_str{3}; ...
                  x_str{4}; ...
                  }, ...
                 'Adding entry', 'OK', 'Cancel', 'OK');

   if ~strcmp(bn, 'OK'), return; end;

   for i=1:4
       if ~isempty(x_str{i}),
           [table.value, offside] = ...
               add_entry(value(table), value(initials),x_water{i}, ...
               value(x_time{i}), value(x_dispense{i}));
           if ~isempty(offside),
               helpmessage(x_water{i}, offside);
           end
       end
   end
         
   ctable = cellstr(value(table));
   set(get_ghandle(list_table), 'string', ctable);
   list_table.value = length(ctable);
   
   save_table(value(table), 'commit', 1);
   return;
   
   
% --------

function [] = helpmessage(valve, offside)
   
   h = helpdlg([{ ...
     sprintf(['WARNING!! There are entries for "%s" with ' ... 
              'either lower dispense times yet higher ' ...
              'volumes, or higher dispense times yet lower ' ...
              'volumes!!!'], valve) ; ...
     ' ' ; ...
     'You should DELETE these.'; ...
     ' '} ; ...
     cellstr(offside)], [valve ' inconsistency warning']);
   
   
   pos = get(h, 'Position');
   set(h, 'Position', [pos(1:2) pos(3)*1.5 pos(4)]);
   set(findobj(h, 'Type', 'text'), 'FontName', 'Courier', 'FontSize', 12);   
   