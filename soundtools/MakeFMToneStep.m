function tone = MakeFMToneStep(varargin)

pref.maxSPL = 70;   % max. amplitude in dB SPL
pref.ramp   = 5;    % rising/falling edge (in ms)

% [This function generates frequency-modulated tone steps]
%
% function tone = MakeFMToneStep(varargin)
%   REQUIRED input paramters:
%   varargin{1} - parameters structure (see below)
%   varargin{2} - sampling rate of the resulting sound (in Hz)
%   varargin{3} - ppfilter file for speaker calibration
%
% This function makes linear tone sweep steps and requires the following
% parameter structures at each turning points.
% Each turning point MUST have the following fields.
%
% frequency      -   modulation frequency of the sound (in Hz)
% amplitude      -   amplitude/intensity of the sound (dB)
% time           -   time (in ms), zeros will be inserted if the first
%                       turning point time is not zero
% 
% ppfilter       -   speaker calibration file, if not supplied then will
% assume a flat speaker system.
% 
% Example:
% 
% params{1}.frequency	= 8000;
% params{1}.amplitude   = 60;
% params{1}.time        = 0;
% 
% params{2}.frequency	= 8000;
% params{2}.amplitude   = 60;
% params{2}.time        = 200;
% 
% params{3}.frequency	= 2000;
% params{3}.amplitude   = 60;
% params{3}.time        = 400;
% 
% params{4}.frequency	= 2000;
% params{4}.amplitude   = 60;
% params{4}.time        = 600;
% 
% ppfilter              = 'ppfilter.mat';
% samplerate            = 44100;
%
% tone = MakeFMTone(params, ppfilter, samplerate);
%   this creates 600 ms tone steps starting from 8kHz for 200ms and sweep to 2kHz and stay at 2kHz.
%
% The amplitude of the final sound depends on pref.maxSPL defined above, i.e. you MUST know the
% MAXIMUM dB SPL sound pressure level your system/speaker can deliver. Your requested amplitude will
% be adjusted to pref.SPL, i.e. if you say (pref.SPL) that your system is calibrated to 70 dB, and
% request amplitude of 80 dB, your sound wave's amplitude wil be larger than your system can handle
% and the actual sound coming out of the speaker will be distorted....

% orig: sFM.m Wang Lab, Johns Hopkins University (Edited on January 13, 2004 by Tom Lu)


if nargin<2
    return;
end

params          =varargin{1};
samplerate      =varargin{2};
ppfilter        =varargin{3};
phi=0;

%  figure out how many turning points are there
if length(params)<2
    error('must have at least two points for a tone or sweep');
end
npts=round(samplerate*(params{end}.time/1000));
tone=ones(1,npts);
if ~isempty(dir(ppfilter))
    PP=load(ppfilter);
    PP=PP.PP;
else
    PP=[];
end

for i=2:length(params)
    x_ind=(round(samplerate*(params{i-1}.time/1000))+1):round(samplerate*(params{i}.time/1000));
    x    =x_ind/samplerate;
    method=2;   % 1:linear 2: logarithmic method
    if method==1 || params{i-1}.frequency==params{i}.frequency
        Fc   =linspace(params{i-1}.frequency,params{i}.frequency, length(x_ind));
        [tone(x_ind) phi]= linearChirp(params{i-1}.frequency,x(1),params{i}.frequency,x(end),x,phi);
    elseif method==2
        Fc   =logspace(log10(params{i-1}.frequency),log10(params{i}.frequency), length(x_ind));
        [tone(x_ind) phi]= logarithmicChirp(params{i-1}.frequency,x(1),params{i}.frequency,x(end),x,phi);
    end
    Amp  =linspace(params{i-1}.amplitude,params{i}.amplitude, length(x_ind))-pref.maxSPL;
    if ~isempty(PP)
%         Amp = Amp + ppval(PP, log10(Fc));
        Amp = Amp + interp1(PP.breaks',ppval(PP,PP.breaks)',log10(Fc));
    end
    Amp=(10.^(Amp/20));
    if find(isnan(Amp))
        error('Frequency out of calibration filter range');
    end
    tone(x_ind) = tone(x_ind).*Amp;
end
ramp=pref.ramp;
edge=MakeEdge(ramp,samplerate);     % prepare the edges
ledge=length(edge);
tone(1:ledge)=tone(1:ledge).*fliplr(edge);
tone((end-ledge+1):end)=tone((end-ledge+1):end).*edge;


% Uncomment the following if you want to how the sounds look like    
% figure
% subplot(211)
% plot((1:length(tone))/samplerate*1000, tone)
% xlabel('Time (ms)')
% ylabel('amplitude')
% 
% subplot(212)
% % plot((1:length(fft(tone)))/length(fft(tone))*(samplerate/1000), abs(fft(tone)))
% specgram(tone,[],samplerate/1000)
% ylabel('Frequency (kHz)');

function [out next_phi] = linearChirp(f1,t1,f2,t2,t,t1_phi)
% General function to compute beta and y for both 
% linear and quadratic modes.
p=1; %linear method
beta   = (f2-f1).*((t2-t1).^(-p));
f0 = f1-beta.*t1;
delta_phi=(t1_phi/360)-mod( ( beta./(1+p).*(t1.^(1+p)) + f0.*t1 ),1);
out = sin(2*pi * ( beta./(1+p).*(t.^(1+p)) + f0.*t + delta_phi));
t_interval=t(2)-t(1);
next_phi=360*mod( ( beta./(1+p).*((t(end)+t_interval).^(1+p)) + f0.*(t(end)+t_interval) + delta_phi),1);

function [out next_phi] = logarithmicChirp(f1,t1,f2,t2,t,t1_phi)
% Logarithmic chirp:
f0=((f1)^t2./f2^t1)^(1/(t2-t1));
if (f0 < 1e-6), error('F0 > 1e-6 is required for a log-sweep.'); end
delta_phi=(t1_phi/360)-(t1/log(f1/f0)*(f0*(f1/f0)-f0));
instPhi = t1/log(f1/f0)*(f0*(f1/f0).^(t/t1)-f0);
out = sin(2*pi * (instPhi + delta_phi));
t_interval=t(2)-t(1);
instPhi = t1/log(f1/f0)*(f0*(f1/f0).^((t(end)+t_interval)/t1)-f0);
next_phi=360*mod((instPhi + delta_phi),1);

