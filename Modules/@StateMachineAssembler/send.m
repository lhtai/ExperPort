% [state_matrix, assembled_state_names, state_machine] = send(sma, state_machine)

% Written by Carlos Brody October 2006

function [stm, assembled_state_names, sm] = send(sma, sm, varargin)

   global private_hack_ignore_next_ready_to_start_trial;

   pairs = { ...
     'do_all_but_send'    0  ; ...
     'run_trial_asap'     1  ; ...
     'input_lines'      struct('C', 1, 'L', 2, 'R', 3)  ; ...
     'dout_lines'       '0-15'   ; ...
     'sound_card_slot'  '0'; ...
   }; parseargs(varargin, pairs);
   
   if ~isempty(setdiff({'C', 'L', 'R'}, fieldnames(input_lines))),
       error(['Sorry, send.m only support input_lines structures with exactly three fields,\n' ...
           '''C'', ''L'', and ''R''. Bug Carlos to extend it to what you need or do it yourself.\n']);
   end;

   [stm, assembled_state_names] = assemble(sma);
   
   
   % --- Make right number of inputs ---
   
   input_map = sma.input_map;
   u = find(~strcmp('Tup', input_map(:,1)));
   input_map = input_map(u,:); %#ok<FNDSB>
   
   inputcols    = cell2mat(input_map(:,2)');
   inputrouting = zeros(size(inputcols));
   for i=1:length(inputcols),
       switch input_map{i,1},
           case 'Cin',  inputrouting(i) = +input_lines.C;
           case 'Cout', inputrouting(i) = -input_lines.C;
           case 'Lin',  inputrouting(i) = +input_lines.L;
           case 'Lout', inputrouting(i) = -input_lines.L;
           case 'Rin',  inputrouting(i) = +input_lines.R;
           case 'Rout', inputrouting(i) = -input_lines.R;
           otherwise,   inputrouting(i) = 0;
       end;
   end;
   sm = SetInputEvents(sm, inputrouting, 'ai');

   
   % --- Now outputs ---
   outputs = {};
   for i=1:rows(sma.output_map),
      switch sma.output_map{i,1},
       case 'DOut', 
         outputs = [outputs ; ...
                    {struct('type', 'dout', 'data', dout_lines)}];
         
       case 'SoundOut',
         outputs = [outputs ; ...
                    {struct('type', 'sound', 'data', sound_card_slot)}];
         
       case 'SchedWaveTrig',
         outputs = [outputs ; ...
                    {struct('type', 'sched_wave', 'data', [])}];
      end;
   end;
   
   sm = SetOutputRouting(sm, outputs);
   
   
   % --- Now sched waves ---
   %     If "dio_line" associated with a scheduled wave is not -1, this
   %       signifies that when the scheduled wave is triggered, the listed
   %       dio line should be turned on. For example, this allows a
   %       scheduled wave triggering to directly release water, turn on a
   %       light, etc.
   %     However, we need to adjust the dio_line listed by the dout_lines
   %       offset, just as we did above for the other dout_lines entries.
   %     We simply grab the lower end of the range specified in the
   %       dout_lines string (e.g. '6-11' --> 6).
   dio_lines_offset = str2double(strtok(dout_lines, '-'));
   
   swm = zeros(0, 7);
   for i=1:length(sma.sched_waves),
      if sma.sched_waves(i).dio_line == -1, this_dio_line = -1;
      else                                  this_dio_line = sma.sched_waves(i).dio_line + dio_lines_offset;
      end;
      swm = [swm ; sma.sched_waves(i).id sma.sched_waves(i).in_column-1 ...
             sma.sched_waves(i).out_column-1 this_dio_line ...
             sma.sched_waves(i).preamble sma.sched_waves(i).sustain ...
             sma.sched_waves(i).refraction];
   end;

   sm = SetScheduledWaves(sm, swm);
   
   if do_all_but_send==1, 
     return; 
   else
     sm = SetStateMatrix(sm, stm, 1);
     if run_trial_asap==1,
       sm = ReadyToStartTrial(sm);
       % fprintf(1, 'SENT just did RforT, %s\n', datestr(now));
       private_hack_ignore_next_ready_to_start_trial = 1;
     end;
   end;
   
   
   