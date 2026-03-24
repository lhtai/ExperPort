clear params
params{1}.frequency=6000;
params{1}.amplitude=60;
params{1}.time     =0;
params{2}.frequency=6000;
params{2}.amplitude=60;
params{2}.time     =100;
params{3}.frequency=24000;
params{3}.amplitude=60;
params{3}.time     =400;
samplerate         =200000;
ppfilter='PPfilter_left.mat';
tone_left = MakeFMToneStep(params, samplerate,ppfilter)';
ppfilter='PPfilter_right.mat';
tone_right = MakeFMToneStep(params, samplerate,ppfilter)';

wavwrite([tone_left tone_right],samplerate,32,'tone_sweep6to24.wav');

% clear params
% params{1}.frequency=6000;
% params{1}.amplitude=60;
% params{1}.time     =0;
% params{2}.frequency=6000;
% params{2}.amplitude=60;
% params{2}.time     =400;
% samplerate         =200000;
% ppfilter='PPfilter_left.mat';
% tone_left = MakeFMToneStep(params,ppfilter, samplerate)';
% ppfilter='PPfilter_right.mat';
% tone_right = MakeFMToneStep(params,ppfilter, samplerate)';
% 
% wavwrite([tone_left tone_right],samplerate,32,'tone_6k_400ms.wav');
