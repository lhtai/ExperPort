function  [x, y, SoundSPL, ChordSPL]  =  ChordSection(obj,action, x,  y)

GetSoloFunctionArgs;
% SoloFunction('ChordSection', 'rw_args',{}, ...
%      'ro_args', {'n_done_trials', 'DelayToReward', 'RewardList', 'ITImax'});

% Deals with chord generation and uploading for a protocol.
% init: Initialises UI parameters specifying types of sound; calls 'make' and 'upload'
% make: Generates chord for the upcoming trial
% upload: The chord is set to be sound type "1" in the RPBox

global fake_rp_box state_machine_server
persistent sound_samp_rate

switch action,
 case 'init'
  fig = gcf; rpbox('InitRP3StereoSound'); figure(fig);
  
  oldx = x; oldy = y;  x = 5; y = 5;
  SoloParamHandle(obj, 'myfig', 'value', figure, 'saveable', 0);
  
  EditParam(obj, 'NoiseLoudness',  -2,  x, y);   next_row(y);
  EditParam(obj, 'ChordSPL',     60,  x, y);   next_row(y, 1.5);
  
  EditParam(obj, 'SoundSPL',     40,  x, y);   next_row(y);
  EditParam(obj, 'SoundDur',    0.2,  x, y);   next_row(y);
  MenuParam(obj, 'ToneSS',{'FMTone', 'AMTone', 'Chord', 'PureTone', 1, x, y);
  next_row(y);
  MenuParam(obj, 'ToneSL',{'FMTone', 'AMTone', 'Chord', 'PureTone', 2, x, y);
  next_row(y);
  MenuParam(obj, 'ToneLS',{'FMTone', 'AMTone', 'Chord', 'PureTone', 3, x, y);
  next_row(y);
  MenuParam(obj, 'ToneLL',{'FMTone', 'AMTone', 'Chord', 'PureTone', 4, x, y);
  next_row(y);
  PushButtonParam(obj, 'ReloadNow', x, y);
  set(value(myfig), ...
      'Visible', 'off', 'MenuBar', 'none', 'Name', 'Chord Parameters', ...
      'NumberTitle', 'off', 'CloseRequestFcn', ...
      ['ChordSection(' class(obj) '(''empty''), ''chord_param_hide'')']);
  set_size(value(myfig), [210 280]);
  x = oldx; y = oldy; figure(fig);
  MenuParam(obj, 'ChordParameters', {'hidden', 'view'}, 1, x, y); next_row(y, 1.5);
  set_callback({ChordParameters}, {'ChordSection', 'chord_param_view'});
  
  sound_samp_rate=get_generic('sampling_rate');
  
  set_callback(ReloadNow, {'ChordSection','make_upload'; 'ChordSection', 'make_upload_othersounds'});
  
  ChordSection(obj, 'make_upload');
  ChordSection(obj, 'make_upload_othersounds');
  
 case 'make_upload'            
      %make sound %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      schedlist=value(ScheduleList);
      trialtype=schedlist(1,n_done_trials+1);
      
      %%%%load PPfilter for both%%%%
 
      % params.carrier_frequency      = 6000;
      % params.carrier_phase          = 0;
      % params.modulation_frequency	  = 50;
      % params.modulation_phase       = 0;
      % params.modulation_index       = 500;
      % params.amplitude              = value(SoundSPL)+ppval(PP,log10(params.carrier_frequency));
      % params.duration               = value(SoundDur)*1000;
      % params.ramp                   = 5;
      %
      % samplerate                    = sount_samp_rate;
      %
      % tone = MakeFMTone(params, samplerate);

      t=0:(1/(sound_samp_rate)):duration;
      t=t(1:(end-1));
      snd = zeros(1,length(t));

      if fake_rp_box==2,
          switch state_machine_server,
              case 'rtlinuxrig1',
              case 'rtlinuxrig2',
              case 'rtlinuxrig3',
              case 'rtlinuxrig4',
          end;

          Edge=MakeEdge( sound_samp_rate, risefall );
          LEdge=length(Edge);
          % Put a cos^2 gate on the leading and trailing edges.
          snd_l(1:LEdge)=snd_l(1:LEdge) .* fliplr(Edge);
          snd_l((end-LEdge+1):end)=snd_l((end-LEdge+1):end) .* Edge;
          snd_r(1:LEdge)=snd_r(1:LEdge) .* fliplr(Edge);
          snd_r((end-LEdge+1):end)=snd_r((end-LEdge+1):end) .* Edge;

          soundL=[snd_l zeros(1, ceil(sound_samp_rate*delay_to_reward/2))];
          soundR=[zeros(1, ceil(sound_samp_rate*delay_to_reward/2)) snd_r];

      elseif fake_rp_box==3,
          if rewardlist(1,n_done_trials+1)==1, %left small
              freq_l=value(FreqSmall);
          elseif rewardlist(1,n_done_trials+1)==2, %left large
              freq_l=value(FreqLarge);
          end;
          if rewardlist(2,n_done_trials+1)==1, %right small
              freq_r=value(FreqSmall);
          elseif rewardlist(2,n_done_trials+1)==2, %right large
              freq_r=value(FreqLarge);
          end;
              
          soundL = [MakeChord(sound_samp_rate, 70-SoundSPL, ...
              freq_l*1000, 1, SoundDur*1000, RampDur*1000) ...
              zeros(1,ceil(sound_samp_rate*delay_to_reward/2))];
          soundR = [zeros(1,ceil(sound_samp_rate*delay_to_reward/2)) ...
              MakeChord(sound_samp_rate, 70-SoundSPL, ...
              freq_r*1000, 1, SoundDur*1000, RampDur*1000)];
          %'vpd+0.001' to avoid stopping sound after playing sound in WlO or WrO
      end;
          
      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      
      sm = rpbox('getsoundmachine');
      sm = SetSampleRate(sm, sound_samp_rate);
      sm = LoadSound(sm, 1, soundSS, 'both', 0, 0); 
      sm = LoadSound(sm, 2, soundSL, 'both', 0, 0); 
      sm = LoadSound(sm, 3, soundLS, 'both', 0, 0); 
      sm = LoadSound(sm, 4, soundLL, 'both', 0, 0); 
      sm = rpbox('setsoundmachine', sm);
 
 case 'make_upload_othersounds'      
      % make chord %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
      attenuation = 70-value(ChordSPL);
      duration=0.1;

      t=0:(1/(sound_samp_rate)):duration;
      t=t(1:(end-1));
      chord = zeros(1,length(t));

      if fake_rp_box==2, 
      switch state_machine_server,
          case 'rtlinuxrig1',
              valL4k_sqsq2_0=31.4745; valR4k_sqsq2_0=37.0552;
              valL4k_sqsq2_1=29.2207; valR4k_sqsq2_1=19.9124;
              valL4k_sqsq2_2=26.3571; valR4k_sqsq2_2=29.4750;
              valL4k_sqsq2_3=22.3377; valR4k_sqsq2_3=22.9938;
              valL4k_sqsq2_4=30.8949; valR4k_sqsq2_4=27.9666;
              valL4k_sqsq2_5=25.1831; valR4k_sqsq2_5=12.6256;
              valL4k_sqsq2_6=20.9485; valR4k_sqsq2_6=23.3621;
              valL4k_sqsq2_7=24.8013; valR4k_sqsq2_7=35.0951;
          case 'rtlinuxrig2',
              valL4k_sqsq2_0=35.7048; valR4k_sqsq2_0=36.8530;
              valL4k_sqsq2_1=27.9991; valR4k_sqsq2_1=20.7935;
              valL4k_sqsq2_2=23.4617; valR4k_sqsq2_2=28.5163;
              valL4k_sqsq2_3=19.8249; valR4k_sqsq2_3=27.5578;
              valL4k_sqsq2_4=22.3357; valR4k_sqsq2_4=23.9502;
              valL4k_sqsq2_5=31.5192; valR4k_sqsq2_5=33.6413;
              valL4k_sqsq2_6=27.0136; valR4k_sqsq2_6=29.0971;
              valL4k_sqsq2_7=15.5537; valR4k_sqsq2_7=27.3841;
          case 'rtlinuxrig3',
              valL4k_sqsq2_0=33.4735; valR4k_sqsq2_0=31.9783;
              valL4k_sqsq2_1=23.9197; valR4k_sqsq2_1=21.8303;
              valL4k_sqsq2_2=22.9440; valR4k_sqsq2_2=21.9337;
              valL4k_sqsq2_3=27.6132; valR4k_sqsq2_3=23.5196;
              valL4k_sqsq2_4=27.9217; valR4k_sqsq2_4=23.8710;
              valL4k_sqsq2_5=31.2517; valR4k_sqsq2_5=23.8372;
              valL4k_sqsq2_6=20.5807; valR4k_sqsq2_6=13.3595;
              valL4k_sqsq2_7=29.0298; valR4k_sqsq2_7=20.8503;
          case 'rtlinuxrig4',
              valL4k_sqsq2_0=31.9616; valR4k_sqsq2_0=33.9960;
              valL4k_sqsq2_1=27.7783; valR4k_sqsq2_1=26.1126;
              valL4k_sqsq2_2=26.8784; valR4k_sqsq2_2=26.6866;
              valL4k_sqsq2_3=23.3755; valR4k_sqsq2_3=15.9951;
              valL4k_sqsq2_4=24.2441; valR4k_sqsq2_4=25.8376;
              valL4k_sqsq2_5=33.2510; valR4k_sqsq2_5=29.4539;
              valL4k_sqsq2_6=20.6955; valR4k_sqsq2_6=16.3960;
              valL4k_sqsq2_7=19.7377; valR4k_sqsq2_7=16.0913;
      end;

      chord_l= chord ...
          +1/16*10^((-attenuation-valL4k_sqsq2_0)/20)*(sin(2*pi*4000*t)) ...
          +1/16*10^((-attenuation-valL4k_sqsq2_1)/20)*(sin(2*pi*4000*sqrt(sqrt(2))*t)) ...
          +1/16*10^((-attenuation-valL4k_sqsq2_2)/20)*(sin(2*pi*4000*sqrt(2)*t)); ...
          +1/16*10^((-attenuation-valL4k_sqsq2_3)/20)*(sin(2*pi*4000*sqrt(sqrt(2))*sqrt(2)*t)) ...
          +1/16*10^((-attenuation-valL4k_sqsq2_4)/20)*(sin(2*pi*8000*t)) ...
          +1/16*10^((-attenuation-valL4k_sqsq2_5)/20)*(sin(2*pi*8000*sqrt(sqrt(2))*t)) ...
          +1/16*10^((-attenuation-valL4k_sqsq2_6)/20)*(sin(2*pi*8000*sqrt(2)*t)) ...
          +1/16*10^((-attenuation-valL4k_sqsq2_7)/20)*(sin(2*pi*8000*sqrt(sqrt(2))*sqrt(2)*t));
      chord_r= chord ...
          +1/16*10^((-attenuation-valR4k_sqsq2_0)/20)*(sin(2*pi*4000*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_1)/20)*(sin(2*pi*4000*sqrt(sqrt(2))*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_2)/20)*(sin(2*pi*4000*sqrt(2)*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_3)/20)*(sin(2*pi*4000*sqrt(sqrt(2))*sqrt(2)*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_4)/20)*(sin(2*pi*8000*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_5)/20)*(sin(2*pi*8000*sqrt(sqrt(2))*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_6)/20)*(sin(2*pi*8000*sqrt(2)*t)) ...
          +1/16*10^((-attenuation-valR4k_sqsq2_7)/20)*(sin(2*pi*8000*sqrt(sqrt(2))*sqrt(2)*t));
      
      chord_data=[chord_l;chord_r];
      
      elseif fake_rp_box==3,
          %       base_freq_chord = 1;
          base_freq_chord = 4;
          n_tones_chord = 8;
          %       sound_len_chord = max([itimax,vad_iti])+2;
          sound_len_chord = 1;
          ramp_dur_chord = 0.005;
          sound_spl_chord = value(ChordSPL);
          chord = MakeChord(sound_samp_rate,  70-sound_spl_chord, ...
              base_freq_chord*1000, value(n_tones_chord), ...
              sound_len_chord*1000, ramp_dur_chord*1000);
          chord_data = [chord; chord];
      end;
          
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

      noise_amp = 10^NoiseLoudness;
      noise_len = ITImax+1;
      noise_data ... 
       = noise_amp*rand(2,floor(noise_len*sound_samp_rate));
        
      sm = rpbox('getsoundmachine');
      sm = SetSampleRate(sm, sound_samp_rate);
      sm = LoadSound(sm, 100, value(chord_data), 'both', 0, 0);
      sm = LoadSound(sm, 111, value(noise_data), 'both', 0, 0);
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
    
