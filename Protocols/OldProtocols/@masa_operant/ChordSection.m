function  [x, y, Tone]  =  ChordSection(obj,action, x,  y)

GetSoloFunctionArgs;
%SoloFunction('ChordSection', 'rw_args',{}, ...
%                 'ro_args', {'n_done_trials'});
% Deals with chord generation and uploading for a protocol.
% init: Initialises UI parameters specifying types of sound; calls 'make' and 'upload'
% make: Generates chord for the upcoming trial
% upload: The chord is set to be sound type "1" in the RPBox


switch action,
 case 'init'
  fig = gcf; rpbox('InitRP3StereoSound'); figure(fig);
  
  oldx = x; oldy = y;  x = 5; y = 5;
  SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable', 0);
  
  EditParam(obj, 'SoundSPL',     70,  x, y);   next_row(y);
  EditParam(obj, 'SoundDur',    0.02, x, y);   next_row(y);
  EditParam(obj, 'BaseFreqL',     4,  x, y);   next_row(y);
  EditParam(obj, 'BaseFreqR',     4,  x, y);   next_row(y);
  EditParam(obj, 'NTones',        1,  x, y);   next_row(y);
  EditParam(obj, 'RampDur',    0.005, x, y);   next_row(y, 1.5);
  %EditParam(obj, 'ValidSoundTime',  0.03,  x, y);   next_row(y);
  set(value(myfig), ...
      'Visible', 'off', 'MenuBar', 'none', 'Name', 'Chord Parameters', ...
      'NumberTitle', 'off', 'CloseRequestFcn', ...
      ['ChordSection(' class(obj) '(''empty''), ''chord_param_hide'')']);
  set_size(value(myfig), [210 141]);
  x = oldx; y = oldy; figure(fig);
  MenuParam(obj, 'ChordParameters', {'hidden', 'view'}, 1, x, y); next_row(y, 1.5);
  set_callback({ChordParameters}, {'ChordSection', 'chord_param_view'});
  
  MenuParam(obj, 'Tone', {'OFF', 'ON'}, 1, x, y); next_row(y, 1.5);
  
  SoloParamHandle(obj, 'sound_dataL');
  SoloParamHandle(obj, 'sound_dataR');
  SoloParamHandle(obj, 'sound_dataB');
  SoloParamHandle(obj, 'start_sound_data');
  
  set_callback({SoundSPL, SoundDur, BaseFreqL, BaseFreqR, NTones, RampDur}, ...
      {'ChordSection', 'make'});
  
  ChordSection(obj, 'make');
  ChordSection(obj, 'upload');
  ChordSection(obj, 'make_upload_othersounds');
  
 case 'make'                 % ----------- case MAKE ----------------
      soundL = MakeChord(50e6/1024,  70-SoundSPL, ...
                    BaseFreqL*1000, value(NTones), SoundDur*1000, RampDur*1000);
      soundR = MakeChord(50e6/1024,  70-SoundSPL, ...
                    BaseFreqR*1000, value(NTones), SoundDur*1000, RampDur*1000);
      sound_dataL.value = soundL;
      sound_dataR.value = soundR;
      sound_dataB.value = [soundL; soundR];
      
 case 'upload'
      sm = rpbox('getsoundmachine');
      sm = SetSampleRate(sm, 50e6/1024);
      sm = LoadSound(sm, 1, value(sound_dataL), 'left', 0, 0);
      sm = LoadSound(sm, 2, value(sound_dataR), 'right', 0, 0);
      sm = LoadSound(sm, 3, value(sound_dataB), 'both', 0, 0);
      sm = rpbox('setsoundmachine', sm);
 
 case 'make_upload_othersounds'
      base_freq_start = 1;
      n_tones_start = 16;
      sound_dur_start = 0.05;
      ramp_dur_start = 0.005;
      sound_spl_start = SoundSPL;
      start_chord = MakeChord(50e6/1024,  70-sound_spl_start, ...
               base_freq_start*1000, value(n_tones_start), ...
               sound_dur_start*1000, ramp_dur_start*1000);
      start_chord_data = [start_chord; start_chord];
        
      sm = rpbox('getsoundmachine');
      sm = SetSampleRate(sm, 50e6/1024);
      sm = LoadSound(sm, 101, value(start_chord_data), 'both', 0, 0);
      sm = rpbox('setsoundmachine', sm);
                       
 case 'delete'            , % ------------ case DELETE ----------
  delete(value(myfig));
  
 case 'chord_param_view',   % ------- case CHORD_PARAM_VIEW
  switch value(ChordParameters)
   case 'hidden',
    set(value(myfig), 'Visible', 'off');
    
   case 'view',
    set(value(myfig), 'Visible', 'on');
  end;

 case 'chord_param_hide',
  ChordParameters.value = 'hidden';
  set(value(myfig), 'Visible', 'off');
    
 otherwise
  error(['Don''t know how to handle action ' action]);
end;

return;
    
