function [] = make_and_upload_state_matrix(obj, action, x, y)

GetSoloFunctionArgs;
global left1water right1water left2water right2water

switch action
 case 'init'
   SoloParamHandle(obj, 'state_matrix');
   make_and_upload_state_matrix(obj, 'stop_matrix');
   return;
   
 case 'stop_matrix',
   stm = [ 0 0   0 0   0 0   0 0   0 0  511 0.01   0 0  ; ...
           1 1   1 1   1 1   1 1   1 1  512 0.5    0 0];

   stm = [stm ; zeros(511-rows(stm), cols(stm))];
   stm = [stm ; 511 511   511 511   511 511   511 511   511 511  511 1  0 0];
   
   rpbox_5port('send_matrix', stm);
   rpbox_5port('ForceState0');
   state_matrix.value = stm;
   return;
   
 case 'start_matrix'
   vid = [left1water right1water left2water right2water];
   valve_time=[left_time, right_time,left2_time, right2_time];
   [sorted_valve_time sorted_valve_idx]=sort(valve_time);
   ports=zeros(1,4);
   for i=1:4
       open_ports=vid(find(valve_time>=valve_time(sorted_valve_idx(i))));
       for j=1:length(open_ports)
           ports(i)=bitor(ports(i),open_ports(j));
       end
   end

   num_trains = 1; iti = ipi;
   stm = [ 0 0   0 0   0 0   0 0   0 0   1  0.01   0 0];

   for i=1:num_trains,
       for j=1:num_pulses,
           if valve_time(sorted_valve_idx(1))>0
               b = rows(stm);
               if b==512
                   b=513;
                   stm = [stm ; ...
                   512 512   512 512    512 512    512 512    512 512     0     99999        0   0;... % State 512 "End Of Trial"
                   b b   b b   b b   b b   b b   b+1+(b==511)  valve_time(sorted_valve_idx(1)) ports(1) 0 ];
               else
                   stm = [stm ; ...
                       b b   b b   b b   b b   b b   b+1+(b==511)  valve_time(sorted_valve_idx(1)) ports(1) 0 ];
               end
           end
           for k=2:4
               if valve_time(sorted_valve_idx(k))>valve_time(sorted_valve_idx(k-1))
                   b = rows(stm);
                   valve_time_diff=valve_time(sorted_valve_idx(k))-valve_time(sorted_valve_idx(k-1));
                   if b==512
                       b=513;
                       stm = [stm ; ...
                           512 512   512 512    512 512    512 512    512 512     0     99999        0   0;... % State 512 "End Of Trial"
                           b b   b b   b b   b b   b b   b+1+(b==511)  valve_time_diff ports(k) 0 ];
                   else
                       stm = [stm ; ...
                           b b   b b   b b   b b   b b   b+1+(b==511)  valve_time_diff ports(k) 0 ];
                   end
               end
           end
           b = rows(stm);
           if j==num_pulses, rest = iti; else rest = ipi; end;
           if b==512
               b=513;
               stm = [stm ; ...
                   512 512   512 512    512 512    512 512    512 512     0     99999        0   0;... % State 512 "End Of Trial"
                   b b   b b   b b   b b   b b   b+1+(b==511)  rest 0 0 ];
           else
               stm = [ stm ; ...
                   b b   b b   b b   b b   b b   b+1+(b==511)  rest 0 0 ];
           end
       end;
   end;
   b = rows(stm);
   if b==512
      b=513;  
       stm = [stm ; ...
           512 512   512 512    512 512    512 512    512 512     0     99999        0   0;... % State 512 "End Of Trial"
           b b   b b   b b   b b   b b   512 0.01  0 0];
   else
       stm = [stm ; ...
           b b   b b   b b   b b   b b   512 0.01  0 0];
   end
   stm = [stm ; zeros(512-rows(stm), cols(stm))];
   
   rpbox_5port('send_matrix', stm);
   rpbox_5port('ForceState0');
   state_matrix.value = stm;
   global fake_rp_box;
   if isempty(fake_rp_box) | fake_rp_box==0,  % If on RM1s, simulate
      rpbox_5port('runrpx');                        % Clicking twice on 'Run'...
      rpbox_5port('runrpx');
   end;
   return;
 
 otherwise
   error('Invalid action!');
end;


