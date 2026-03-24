function CalibrateForTuningCurve( varargin )

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Begin main body.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if ( nargin == 0 )
    CreateGUI;
    while ~ LoadFile
    end
    SetDefaults;
    InitializeRPS;
    InitializeNidaq;
else
    switch char(varargin{1})
        case 'FilterGUI'
            FilterGUI;
        case 'SetFilterParams'
            SetFilterParams;
        case 'load_file'
            LoadFile;
        case 'TonesGUI'
            TonesGUI;
        case 'SetTonesParams'
            SetTonesParams;
        case 'filtered'
            ComputeTones('filtered');
            PassToRPS;
            PlayGo;
            StopRPS;
            AnlTones('filtered');
            PlotTones('filtered');
        case 'unfiltered'
            ComputeTones('unfiltered');
            PassToRPS;
            PlayGo;
            StopRPS;
            AnlTones('unfiltered');
            PlotTones('unfiltered');
        case 'ComputeFilter'
            ComputeFilter;
            PlotFilter;
        case 'IterateFilter'
            IterateFilter;
            ComputeTones('filtered');
            PassToRPS;
            PlayGo;
            StopRPS;
            AnlTones('filtered');
            PlotTones('filtered');
            [ud mainfig]=getUserData;
            for i=1:8
            ud=get(mainfig,'UserData');
                if range(ud.filtered.Volumes)>ud.tones.CalibrationTarget
                    set(mainfig,'Name',['Calibrate Speaker... ' num2str(i) '/8 iterations']);
                    IterateFilter;
                    ComputeTones('filtered');
                    PassToRPS;
                    PlayGo;
                    StopRPS;
                    AnlTones('filtered');
                    PlotTones('filtered');
                end
            end
            set(mainfig,'Name','Calibrate Speaker');
        case 'terminate'
            StopRPS;
            Terminate;
        case 'left_speaker'
            Choose_left_speaker;
        case 'right_speaker'
            Choose_right_speaker;
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% End main body.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CreateGUI
%		Create the necessary components.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function CreateGUI

thisfig=findobj('Type','figure','Name','Calibrate Speaker','tag','Calibrate_Speaker');
close(thisfig);
thisfig=figure;
set(thisfig,'NumberTitle','off',...
    'Name','Calibrate Speaker','tag','Calibrate_Speaker',...
    'DeleteFcn',[me ' terminate;']);

% Create axes for plotting.
axes('units','normal',...
    'position',[0.1 0.35 0.8 0.575],...
    'Tag','');

% Sampling rate menu
%uicontrol('Style','text','Units','normal',...
%   'FontWeight','bold',...
%   'tag','sample rate description', ...
%   'Position',[0.525 0.05 0.125 0.075], ...
%   'String','sample Rate');
%uicontrol('Style','popupmenu','Units','normal',...
%   'tag','sample rate', ...
%   'Position',[0.525 0 0.125 0.05], ...
%   'String','25000|50000|100000');

% Buttons

% Play description
uicontrol('Style','text','Units','normal',...
    'tag','play description', ...
    'Position',[0.1 0.175 0.125 0.05], ...
    'FontWeight','bold',...
    'String','Play');
% Play raw, full scale to see what filter is needed.
uicontrol('Style','push','Units','normal',...
    'tag','play unfiltered', ...
    'Position',[0.1 0.125 0.125 0.05], ...
    'String','Unfiltered',...
    'Callback',[me ' unfiltered;']);
% Play through the filter.
uicontrol('Style','push','Units','normal',...
    'Enable','off',...
    'tag','play filtered', ...
    'Position',[0.1 0.075 0.125 0.05], ...
    'String','Filtered',...
    'Callback',[me ' filtered;']);

% Compute filter based on recent unfiltered play.
uicontrol('Style','push','Units','normal',...
    'Enable','off',...
    'tag','compute filter', ...
    'Position',[0.26 0.125 0.15 0.05], ...
    'String','Compute Filter',...
    'Callback',[me ' ComputeFilter;']);

% Iterate filter based on recent unfiltered play.
uicontrol('Style','push','Units','normal',...
    'Enable','off',...
    'tag','iterate filter', ...
    'Position',[0.26 0.075 0.15 0.05], ...
    'String','Iterate Filter',...
    'Callback',[me ' IterateFilter;']);

% Choose left speaker to calibrate
uicontrol('Style','push','Units','normal',...
    'tag','left speaker', ...
    'Position',[0.45 0.125 0.125 0.05], ...
    'String','Left Speaker',...
    'Callback',[me ' left_speaker;']);

% Speaker status description
uicontrol('Style','text','Units','normal',...
    'tag','left speaker status', ...
    'Position',[0.45 0.07 0.125 0.05], ...
    'FontWeight','bold',...
    'String','Full Volume');

% Choose right speaker to calibrate
uicontrol('Style','push','Units','normal',...
    'tag','right speaker', ...
    'Position',[0.6 0.125 0.125 0.05], ...
    'String','Right Speaker',...
    'Callback',[me ' right_speaker;']);

% Speaker status description
uicontrol('Style','text','Units','normal',...
    'tag','right speaker status', ...
    'Position',[0.6 0.07 0.125 0.05], ...
    'FontWeight','normal',...
    'String','Mute');

% Parameters description
uicontrol('Style','text','Units','normal',...
    'tag','parameters description', ...
    'Position',[0.775 0.175 0.125 0.075], ...
    'FontWeight','bold',...
    'String','Adjust Parameters');

% Filter parameters button
uicontrol('Style','push','Units','normal',...
    'tag','filter parameters', ...
    'Position',[0.775 0.125 0.125 0.05], ...
    'String','Parameters',...
    'Callback',[me ' FilterGUI;']);

% Tones parameters button
%uicontrol('Style','push','Units','normal',...
%	'tag','filter parameters', ...
%	'Position',[0.775 0.075 0.125 0.05], ...
%	'String','Tones',...
%	'Callback',[me ' TonesGUI;']);
uicontrol('Style','push','Units','normal',...
    'tag','load file', ...
    'Position',[0.775 0.075 0.125 0.05], ...
    'String','Load File',...
    'Callback',[me ' load_file;']);

% Status
uicontrol('Style','text','Units','normal',...
    'FontWeight','bold',...
    'tag','status',...
    'Position',[0 0 1 0.05],...
    'String','Welcome to speaker calibration.');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CreateGUI : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% InitializeNidaq
%		Configure the Nidaq.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function InitializeNidaq

[ud mainfig]=getUserData;
status_message('Initializing Nidaq');

% Input channel for recording
hwinfo=daqhwinfo('nidaq');
ud.daq.in.obj=analoginput('nidaq',hwinfo.InstalledBoardIds{1});
set(ud.daq.in.obj,'InputType','SingleEnded');
inchan=addchannel(ud.daq.in.obj,0);

% Set some general parameters.
% Target sample rate is card's maximum.
cardinfo=daqhwinfo( ud.daq.in.obj );
set(ud.daq.in.obj,'SampleRate', cardinfo.MaxSampleRate );
ud.daq.in.obj.Channel.InputRange=[-10 10];
ud.daq.in.obj.Channel.SensorRange=[-10 10];
ud.daq.in.obj.Channel.UnitsRange=[-10 10];

set(ud.daq.in.obj,'LoggingMode','Memory');
set(ud.daq.in.obj,'SamplesPerTrigger',inf);
set(ud.daq.in.obj,'SamplesAcquiredFcnCount',round(ud.daq.in.obj.samplerate));
set(ud.daq.in.obj,'SamplesAcquiredFcn','fig=findobj(''Type'',''figure'',''tag'',''Calibrate_Speaker'');ud=get(fig,''UserData'');stop(ud.daq.in.obj)');
% DIO line 0 for triggering for cards with DIO lines
if ~isempty(hwinfo.ObjectConstructorName{3})
    ud.daq.dio.obj=digitalio('nidaq',hwinfo.InstalledBoardIds{1});
    addline(ud.daq.dio.obj,0,'Out');
    set(ud.daq.in.obj,'TriggerType','Immediate');
else
    set(ud.daq.in.obj,'TriggerType','Immediate');   % trigger without using dio lines
%         set(ud.daq.in.obj,'TriggerType','HWDigital');   % trigger using dio lines
end

set(mainfig,'UserData',ud);
status_message('Finished Nidaq initialization.');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% InitializeNidaq : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% LoadFile
%		Load file describing tones and store it in the UserData structure.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function ret=LoadFile

% Initially return 0 for failure to get a new file.
ret=0;

% Query the user for which file.
[gotfile,gotpath]=uigetfile('*.txt','Select tones');

if ( gotfile ~= 0 )
    ret=1;
    [ud mainfig]=getUserData;
    ud.tones.file=gotfile;
    ud.tones.path=gotpath;

    completefile=[ gotpath '\' gotfile ];
    %load completefile ud.tones.frequency -ASCII
    fid = fopen( completefile, 'rt');
    filedata=fscanf(fid,'%e\n');
    fclose(fid);
    ud.tones.frequency=filedata(1:end);
    set(mainfig,'UserData',ud);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% LoadFile : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SetDefaults
%		Set some default parameters.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function SetDefaults

[ud mainfig]=getUserData;

% Set which speaker to calibrate 
ud.Speaker='left';

% Set what dB we would like to play.
ud.tones.MaxVolume=70;

% Set a maximum number of steps.
ud.tones.MaxTones=100;

% Set a calibration target range (+- 1dB)
ud.tones.CalibrationTarget=1;

% System facts
% 1 V/Pa microphone calibration for B&K
ud.MicrophoneCal=1;

% Value for ACO determined empirically from B&K standard source at 40 dB gain.
% This 94 dB source resulted in a 3.80 V peak-to-peak signal. (1.3403 V/Pa)
% ud.MicrophoneCal = ( 3.80 / 2 / sqrt(2) ) / ( (2e-5) * 10^(94/20) );

% Make a results directory if none exists.
isdir=dir('results');
if size(isdir,1) == 0
    mkdir('results');
end

% Save a few things in it.
copyfile( [ lower(mfilename)  '.m' ], 'results' );
completefile=[ ud.tones.path '\' ud.tones.file ];
copyfile( completefile , 'results' );

set(mainfig,'UserData',ud);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SetDefaults : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% FilterGUI
%		Select characteristics of the filter to create.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function FilterGUI

parentfig=gcbf;
ud=get(parentfig,'UserData');

toclose=findobj('Type','figure','Name','Filter Parameters',...
    'NumberTitle','off',...
    'Menu','None',...
    'File',me);
close(toclose);
filterfig=figure('Name','Filter Parameters',...
    'NumberTitle','off',...
    'Menu','None',...
    'File',me);
thispos=get(filterfig,'Position');
set(filterfig,'Position',[thispos(1:2) thispos(3)/4 thispos(4)/2]);
winstep=1/10;
winheight=1/12;

uicontrol('Style','text','Units','normal',...
    'FontWeight','bold',...
    'tag','filter type description', ...
    'Position',[0 9*winstep 1 winstep], ...
    'String','Filter Parameters');

% Maximum volume
uicontrol('Style','text','Units','normal',...
    'FontWeight','bold',...
    'tag','maximum volume description', ...
    'Position',[0 7*winstep+winheight 1 winheight], ...
    'String','Max. Volume(dB)');
uicontrol('Style','edit','Units','normal',...
    'tag','maximum volume', ...
    'Position',[0.2 7*winstep 0.6 winheight], ...
    'String',ud.tones.MaxVolume,...
    'Callback',[me ' SetFilterParams;']);

% Maximum number of tones.
uicontrol('Style','text','Units','normal',...
    'FontWeight','bold',...
    'tag','tones number description', ...
    'Position',[0 5*winstep+winheight 1 winheight], ...
    'String','Number of Tones');
uicontrol('Style','edit','Units','normal',...
    'tag','tones number', ...
    'Position',[0.2 5*winstep 0.6 winheight], ...
    'String',ud.tones.MaxTones,...
    'Callback',[me ' SetFilterParams;']);

% Calibration target (+- ?dB).
uicontrol('Style','text','Units','normal',...
    'FontWeight','bold',...
    'tag','calibration target description', ...
    'Position',[0 3*winstep+winheight 1 winheight], ...
    'String','target range (+- ?dB)');
uicontrol('Style','edit','Units','normal',...
    'tag','calibration target', ...
    'Position',[0.2 3*winstep 0.6 winheight], ...
    'String',ud.tones.CalibrationTarget,...
    'Callback',[me ' SetFilterParams;']);

% Microphone Calibration unit; B&K=1V/Pa;
uicontrol('Style','text','Units','normal',...
    'FontWeight','bold',...
    'tag','microphone unit description', ...
    'Position',[0 1*winstep+winheight 1 winheight], ...
    'String','microphone unit (V/Pa)');
uicontrol('Style','edit','Units','normal',...
    'tag','microphone unit', ...
    'Position',[0.2 1*winstep 0.6 winheight], ...
    'String',ud.MicrophoneCal,...
    'Callback',[me ' SetFilterParams;']);

% Close button
uicontrol('Style','push','Units','normal',...
    'tag','close button', ...
    'Position',[0 0*winstep 1 winheight], ...
    'String','Close',...
    'Callback','close(gcf);');

% Make the background agree.
h=findobj(filterfig, 'Tag','close button');
bgcol=get(h, 'BackgroundColor');
set(filterfig,'Color',bgcol);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% FilterGUI : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SetFilterParams
%		Set filter parameters from the GUI values entered.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function SetFilterParams

[ud mainfig]=getUserData;
paramfig=findobj('Type','figure','Name','Filter Parameters',...
    'NumberTitle','off',...
    'Menu','None',...
    'File',me);

h=findobj(paramfig,'tag','maximum volume');
ud.tones.MaxVolume=wstr2num( get(h,'String') );

h=findobj(paramfig,'tag','tones number');
ud.tones.MaxTones=wstr2num( get(h,'String') );

h=findobj(paramfig,'tag','calibration target');
ud.tones.CalibrationTarget=wstr2num( get(h,'String') );

h=findobj(paramfig,'tag','microphone unit');
ud.MicrophoneCal=wstr2num( get(h,'String') );

set(mainfig,'UserData',ud);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SetFilterParams : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ComputeFilter
%		Based on GUI selections and unfiltered playing, compute the filter.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function ComputeFilter

status_message('Computing filter.');
[ud mainfig]=getUserData;

%DesiredVolume = min( min(ud.unfiltered.Volumes) , ud.tones.MaxVolume );
DesiredVolume = ud.tones.MaxVolume;
AdB=DesiredVolume - ud.unfiltered.Volumes;

% Calculate a piecewise polynomial (spline) that matches the desired gain.
f=ud.unfiltered.Frequencies;
ud.filter.PP=spline( log10(f), AdB );
PP=ud.filter.PP;
ud.filter.AdB=AdB;

CalibrationParams.frequency=f;
CalibrationParams.attenuation=-AdB;
CalibrationParams.DesiredVolume = DesiredVolume;
save(['PPfilter_' ud.Speaker],'PP','CalibrationParams');

set(mainfig,'UserData',ud);
h=findobj(mainfig,'Type','uicontrol',...
    'Style','pushbutton','Tag','play filtered');
set(h,'Enable','on');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ComputeFilter : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% IterateFilter
%		Based on current filter & filtered play, update filter.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function IterateFilter

status_message('Iterating filter.');
[ud mainfig]=getUserData;

AdB = ud.filter.AdB;

% Calculate a piecewise polynomial (spline) that matches the desired gain.
f=ud.filtered.Frequencies;

% Update AdB & PP by amount current filter is wrong.
DesiredVolume = ud.tones.MaxVolume;
AdB = AdB + (DesiredVolume - ud.filtered.Volumes);

ud.filter.PP=spline( log10(f), AdB );
PP=ud.filter.PP;
ud.filter.AdB=AdB;
CalibrationParams.frequency=f;
CalibrationParams.attenuation=-AdB;
CalibrationParams.DesiredVolume = DesiredVolume;
save(['PPfilter_' ud.Speaker],'PP','CalibrationParams');

set(mainfig,'UserData',ud);
h=findobj(mainfig,'Type','uicontrol',...
    'Style','pushbutton','Tag','play filtered');
set(h,'Enable','on');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% IterateFilter : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PlotFilter
%		Plot the computed filter with desired response from data.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function PlotFilter

[ud mainfig]=getUserData;

% Find the axes and make them current.
curaxes=findobj(mainfig,'Type','axes','Tag','');
axes(curaxes);

% If user desires less than possible, do as best we can.
%if min(ud.unfiltered.Volumes) < ud.tones.MaxVolume
%	mytitle=sprintf('Filter for %g dB (%g dB not possible)',...
%		min(ud.unfiltered.Volumes),ud.tones.MaxVolume);
%else
mytitle=sprintf('Filter for %g dB',ud.tones.MaxVolume);
%end

% First plot the desired response from data.
% Gain needed with conversion from dB
% Square root since filtfilt is used
%A=10.^(Adb./20);
%DesiredVolume = min( min(ud.unfiltered.Volumes) , ud.tones.MaxVolume );
DesiredVolume = ud.tones.MaxVolume;
AdB=DesiredVolume - ud.unfiltered.Volumes;

% Get frequencies from the unfiltered run.
f=ud.unfiltered.Frequencies;

fobtained=linspace( log10(min(f)), log10(max(f)) );
AdBobtained=ppval(ud.filter.PP, fobtained );
%AdBobtained=polyval(ud.filter.P, fobtained );

semilogx( f, AdB, 10.^fobtained, AdBobtained );

%semilogx(f,A,'ro');

% Now plot the filter performance.
%[H,w]=freqz( ud.filter.b, ud.filter.a, 256 );
% Square since filtfilt is used.
%H=abs(H).^2;
%hold on;
%semilogx(w*ud.daq.out.samplerate/(2*pi), H,'b-');
%hold off;

% Reset the axes.
%axlims=axis;
%axis([ 0 ud.daq.out.samplerate/2 0 1.5*max(A) ]);

% Show a legend.
legend('Desired Response','Computed Response',0);

hold on;
semilogx( f, AdB, 'b.');
hold off;

title(mytitle);
xlabel('Frequency (Hz)');
ylabel('Gain');

hgsave(mainfig, 'results\cal_computed_filter' );
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PlotFilter : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ComputeTones
%		Compute the specified tones with or without filtering.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function ComputeTones(filtering)

[ud mainfig]=getUserData;

%OutSRate=200*1000;
OutSRate=get_generic('sampling_rate');

status_message('Computing tones.');

f=unique( ud.tones.frequency );
ntones=length(f);

if ( ntones > ud.tones.MaxTones )
    f=logspace( log10(min(ud.tones.frequency)),...
        log10(max(ud.tones.frequency)),...
        ud.tones.MaxTones );
    ntones=ud.tones.MaxTones;
end

% Play 400 ms tone pips.
PipDur=400;

ud.tones.Freqs=f;
ud.tones.Durs=PipDur*ones(size(f));
% Arrange start time so each pip follows the previous one
ud.tones.Starts=( PipDur + PipDur*(0:(length(f)-1)) )';
% Set attenuation appropriately for given filtering.
if strcmp( filtering, 'filtered')
    ud.tones.Attens=-ppval(ud.filter.PP, log10(f));
    ud.tones.Attens=ud.tones.Attens .* ( ud.tones.Attens >= 0 );
else
    % Zero attenuation
    ud.tones.Attens=zeros(size(f));
end

% Create the beeps.
Beeps=MakeBeeps( round(ud.tones.Durs / (1e3) * OutSRate) , ...
    ud.tones.Attens , (ud.tones.Freqs / OutSRate) );

% Make cos^2 edges for the tone pips.
RiseFalls=5;
Edge=MakeEdge( OutSRate , RiseFalls );
LEdge=length(Edge);

% Now compile the beeps into a sample train.
ud.samples=zeros(1, ceil( OutSRate * (ntones + 1) * PipDur/1000 ));
for cnt=1:ntones

    % Put a cos^2 gate on the leading and trailing edges.
    Beeps{cnt}(1:LEdge)=Beeps{cnt}(1:LEdge) .* fliplr(Edge);
    Beeps{cnt}( (end-LEdge+1) : end )=Beeps{cnt}( (end-LEdge+1) : end ) .* Edge;

    % Find the best spot.
    BegInd=round(ud.tones.Starts(cnt)/1000*OutSRate);
    EndInd=BegInd+length(Beeps{cnt})-1;

    % Add the beep to the sound vector in the important range.
    ud.samples( BegInd:EndInd )= Beeps{cnt} + ud.samples( BegInd:EndInd );

end

set( ud.daq.in.obj, 'SamplesAcquiredFcnCount', ...
    ceil( 1.05*length(ud.samples)/OutSRate*ud.daq.in.obj.samplerate ) );

status_message('Done computing tones');

set(mainfig,'UserData',ud);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ComputeTones : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PlayGo
%		Start and send trigger.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function PlayGo

[ud mainfig]=getUserData;

status_message('Starting and triggering');
if strcmp(ud.daq.in.obj.triggertype,'HwDigital')
    start(ud.daq.in.obj);       %start data acquisitioin, wait for digital trigger
    Trigger(ud.RP, 2^0);
    putvalue(ud.daq.dio.obj,1); % trigger using DIO-0
    putvalue(ud.daq.dio.obj,0);
elseif strcmp(ud.daq.in.obj.triggertype,'Immediate')
    Trigger(ud.RP, 2^0);
    start(ud.daq.in.obj);
else
    error('unknown trigger configuration');
end

status_message('Trigger sent. Waiting for stop.');
wait( ud.daq.in.obj, ...
    round(2*ud.daq.in.obj.SamplesAcquiredFcnCount/ud.daq.in.obj.SampleRate) );
status_message('Samples acquired');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PlayGo : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% AnlTones
%		Analyze the tones played with or without filtering.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function AnlTones( filtering )

[ud mainfig]=getUserData;

status_message('Acquiring tones.');

% Loop through the expected tones plucking out parts of interest.
% First get microphone data.
[MicData,time]=getdata( ud.daq.in.obj,ud.daq.in.obj.SamplesAvailable);
% Convert time from s to ms.
time=1000*time;

status_message('Analyzing tones.');

% Store frequencies in shorter name.
f=ud.tones.Freqs;

for cnt=1:length(ud.tones.Starts)

    status_message( sprintf('Analyzing %g Hz %g of %g',f(cnt),cnt,length(f)) );

    % Zoom in on the middle part (60%) of the recorded samples
    BegTime=ud.tones.Starts(cnt)+ud.tones.Durs(cnt)*((1-0.6)/2);
    %BegIndex=round(ud.tones.Starts(cnt) / 1000 * ud.daq.in.obj.samplerate );
    [dum,BegIndex]=min( abs(time-BegTime) );
    % Set length for power of 2 approximately middle half of tone duration (for faster FFT operation).
    windowlength=...
        2^floor( log2( ud.tones.Durs(cnt)*0.6 / 1000 * ud.daq.in.obj.samplerate ) );
    %windowlength=round(ud.tones.Durs(cnt) / 1000 * ud.daq.in.obj.samplerate );
    EndIndex=BegIndex+windowlength-1;
    % Get corresponding indices.
    InterestRegion=BegIndex:EndIndex;

    [MicPSD,f_power]=pwelch( (MicData(InterestRegion) / ud.MicrophoneCal / (2e-5)), ...
        [],[],[],ud.daq.in.obj.samplerate);

    PSD_peak=max(MicPSD( find( (f_power > f(cnt)*0.75) & (f_power < f(cnt)*1.25) ) ) );
    peak_index=find( (MicPSD == PSD_peak) & ...
        (f_power > f(cnt)*0.75) & (f_power < f(cnt)*1.25) );
    Down=[0; ( diff(MicPSD) < 0 )];
    Down( peak_index : end )=zeros(size( Down( peak_index : end ) ));
    MinIntInd=max(find(Down));
    Up=[( diff(MicPSD) > 0 ); 0];
    Up( 1 : peak_index )=zeros(size( Up( 1 : peak_index ) ));
    MaxIntInd=min(find(Up));

    IntInds=MinIntInd:MaxIntInd;
    PP=trapz( f_power(IntInds), MicPSD(IntInds) );
    volume(cnt)=10*log10( PP );

    h=findobj('Type','Figure','Name','Tone Results');
    if isempty(h)
        h=figure('Name','Tone Results');
    end
    set(h,'DoubleBuffer','On');
    LogInds=find( (f_power > 100) & (f_power < 1e5) );
    set( get(h,'Parent'), 'CurrentFigure', h );
    subplot(1,2,1);
    plot( time(InterestRegion), MicData(InterestRegion) );
    title( sprintf('Trace for %g Hz Tone (%g of %g)',f(cnt),cnt,length(f)) );
    xlabel('Time (ms)');
    ylabel('Signal (V)');
    subplot(1,2,2);
    semilogx( f_power(LogInds), 10*log10(MicPSD(LogInds)) , ...
        f_power(IntInds), 10*log10(MicPSD(IntInds)), 'r.');
    %plot( f_power, 10*log10(MicPSD) );
    xlabel('Frequency (Hz)');
    ylabel('Power Density (dB)');
    title( sprintf('PSD for %g Hz Tone (%g of %g)',f(cnt),cnt,length(f)) );
    % 	hgsave(h, sprintf('results\\cal_%s_%g',filtering,cnt));
    saveas(gcf, sprintf('results\\cal_%s_%g',filtering,cnt), 'meta');
    pause(0.08);

end

% Store appropriately.
switch char(filtering)
    case 'filtered'
        ud.filtered.Frequencies=ud.tones.Freqs;
        ud.filtered.Volumes=volume;
    case 'unfiltered'
        ud.unfiltered.Frequencies=ud.tones.Freqs;
        ud.unfiltered.Volumes=volume;
        % Enable option to compute filter since data are available.
        h=findobj(mainfig,'Type','uicontrol',...
            'Style','pushbutton','tag','compute filter');
        set(h,'Enable','on');
end

if strcmp(filtering, 'filtered')
    h=findobj(mainfig,'Type','uicontrol',...
        'Style','pushbutton','Tag','iterate filter');
    set(h,'Enable','on');
end

set(mainfig,'UserData',ud);
status_message('Done analyzing tones.');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% AnlTones : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MakeBeeps
%		Generate the individual tone pips as an accessory to PrepareSweep.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Beeps=MakeBeeps( Durations, Attenuations, Frequencies )

% MakeBeep
% Usage:
% Beeps=MakeBeep( Durations, Attenuations, Frequencies, [RiseFall] )
% Create a sinusoidal beep at frequency Frequency in Hz of duration Duration
% Duration is in samples.
% Attenuation is a scalar.
% Frequency is relative to sampling rate

AmplitudeScaling = 1 * 10.^( -Attenuations / 20 );  %using computer speaker w/o amplifier

for tonecnt=1:length(Durations)

    % Create a time vector.
    t=0:(Durations(tonecnt)-1);

    % Create the frequencies in the beep.
    Beep = AmplitudeScaling(tonecnt) * sin( 2*pi* Frequencies(tonecnt) * t );

    Beeps{tonecnt}=Beep;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MakeBeeps : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MakeEdge
%		Generate the rising/falling edge as an accessory to MakeBeep.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Edge=MakeEdge( SRate, RiseFall )

% Usage:
% Edge=MakeEdge( SRate, RiseFall )
% Calculate a cos^2 gate for the trailing edge that has a 10%-90%
% fall time of RiseFall in milliseconds given sample rate SRate in Hz.

omega=(1e3/RiseFall)*(acos(sqrt(0.1))-acos(sqrt(0.9)));
t=0 : (1/SRate) : pi/2/omega;
t=t(1:(end-1));
Edge=( ( cos(omega*t) ).^2 );
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MakeEdge : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PlotTones
%		Plot the results of playing.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function PlotTones(filtering)

[ud mainfig]=getUserData;
set( get(mainfig,'Parent'), 'CurrentFigure', mainfig );

% Find the axes and make them current.
curaxes=findobj(mainfig,'Type','axes','Tag','');
%axes(curaxes);
set( mainfig, 'CurrentAxes', curaxes );

% Store appropriately.
switch char(filtering)
    case 'filtered'
        titlestring='Filtered';
        f=ud.filtered.Frequencies;
        v=ud.filtered.Volumes;
        %semilogx(ud.filtered.Frequencies,ud.filtered.Volumes,'bo');
        %semilogx(ud.filtered.Frequencies,ud.filtered.Volumes,'bo',...
        %	ud.filtered.Frequencies,ud.filtered.Volumes2,'r.');
    case 'unfiltered'
        titlestring='Unfiltered';
        f=ud.unfiltered.Frequencies;
        v=ud.unfiltered.Volumes;
        %semilogx(ud.unfiltered.Frequencies,ud.unfiltered.Volumes,'bo');
        %semilogx(ud.unfiltered.Frequencies,ud.unfiltered.Volumes,'bo',...
	%	ud.unfiltered.Frequencies,ud.unfiltered.Volumes2,'r.');
end
semilogx(f,v,f,v,'.');
title(titlestring);
xlabel('Frequency (Hz)');
ylabel('Volume (dB SPL)');

hgsave(mainfig, sprintf('results\\cal_%s_summary',filtering) );
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PlotTones : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Terminate
%		Close and delete.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Terminate

[ud mainfig]=getUserData;

stop(ud.daq.in.obj);

delete(ud.daq.in.obj);
if isfield(ud.daq,'dio')
    delete(ud.daq.dio.obj);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Terminate : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% InitializeRPS
%		Load the RPS buffer program.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function InitializeRPS
global fake_rp_box sound_machine_server state_machine_server
[ud mainfig]=getUserData;

if ~isfield(ud,'RP')
    if fake_rp_box == 2, % RT-Linux State Machine
        ud.RP = RTLSM(state_machine_server);
    elseif fake_rp_box == 3, % SoftSMMarkII
        ud.RP = SoftSMMarkII;
    end
    output_routing = { struct('type', 'dout', ...
        'data', '0-30') ; ...
        struct('type', 'sound', ...
        'data', sprintf('%d',0)) };
    ud.RP = SetOutputRouting(ud.RP, output_routing);
    ud.RP = SetStateMatrix(ud.RP, [0 0 0 0 0 0 0 0 0 0]);
else
    ud.RP = Initialize(ud.RP);
    ud.RP = SetStateMatrix(ud.RP, [0 0 0 0 0 0 0 0 0 0]);
end

% Instantiate RPS control.
if ~isfield(ud,'RPS')
    if fake_rp_box == 2
        ud.RPS = RTLSoundMachine(sound_machine_server);
        ud.RPS = SetSampleRate(ud.RPS, 200000);
    elseif fake_rp_box == 3
        ud.RPS = softsound;
        ud.RPS = SetSampleRate(ud.RPS, 44100);
        % in SoftSMMarkII we allow all trigs in the range
        % [-127,127]
        ud.RPS = SetAllowedTrigs(ud.RPS, [ -127:127 ]);
        SetTrigoutCallback(ud.RP,@playsound,ud.RPS);
    else
        error('no RTLSoundMachine');
    end;
else
    ud.RPS = Initialize(ud.RPS);
end

% Begin running.
% invokeWrapper(RPS,'Run');

% Send software trigger to reset.
% invoke(ud.RPS,'SoftTrg',2);

% Save the ActiveX handle.
set(mainfig,'UserData',ud);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% InitializeRPS : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% StopRPS
%		Pause the RPS buffer program.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function StopRPS
[ud mainfig]=getUserData;

% Send software trigger 2 to reset the buffer.
% invoke(ud.RPS,'SoftTrg',2);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% StopRPS : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PassToRPS
%		Send samples to the RPS buffer program.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function PassToRPS

status_message('Loading RPS');

% Get the RPS object.
[ud mainfig]=getUserData;

% Send to the RPS.
ud.RPS = LoadSound(ud.RPS, 1, ud.samples, ud.Speaker);
ud.samples=[];   % to conserve memory
set(mainfig,'UserData',ud);
status_message('Loaded RPS');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PassToRPS : End of function
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function Choose_left_speaker
[ud mainfig]=getUserData;
left_h =findobj('tag','left speaker status');
right_h=findobj('tag','right speaker status');
set(left_h,'FontWeight','bold','String','Full Volume');
set(right_h,'FontWeight','normal','String','Mute');
ud.Speaker='left';
set(mainfig,'UserData',ud);

function Choose_right_speaker
[ud mainfig]=getUserData;
left_h =findobj('tag','left speaker status');
right_h=findobj('tag','right speaker status');
set(right_h,'FontWeight','bold','String','Full Volume');
set(left_h,'FontWeight','normal','String','Mute');
ud.Speaker='right';
set(mainfig,'UserData',ud);

function [ud mainfig ]=getUserData
mainfig=findobj('Type','figure','tag','Calibrate_Speaker');
ud=get(mainfig,'UserData');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function out=me
out=lower(mfilename);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function status_message( msg )

mainfig=findobj('Type','figure','tag','Calibrate_Speaker');

statush=findobj(mainfig,'Type','uicontrol','Style','text','tag','status');
set(statush,'tag','status','String', msg);