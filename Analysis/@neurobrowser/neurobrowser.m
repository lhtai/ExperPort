% neurobrowser(varargin)
% This is the GUI for technicians in the lab to use for day to day running
% of rats.  The logic of the code follows that of dispatcher.


function obj=neurobrowser(varargin)


obj = class(struct, mfilename, pokesplot);
if nargin==0 || nargin==1 && ischar(varargin{1}) && strcmp(varargin{1}, 'empty'),
    return;
end;


GetSoloFunctionArgs(obj);


%% Contruct the module
% this syntax means that only a single neurobrowser module can exist in a instantiaion of matlab
% This is the desired behavior, since matlab is very serial in its processing, and we do not
% want to end up waiting.

if ischar(varargin{1}) && strcmp(varargin{1}, 'init'),
	if exist('myfig', 'var'),
		if isa(myfig, 'SoloParamHandle') && ishandle(value(myfig))
			close(myfig)
		end
	end;


    % Start and hide the dispatcher.

    % The main window
    if nargin==2
        pos=varargin{2};
    else
        pos=[100 100];
    end
    wh=[650 650];  % width x height
    SoloParamHandle(obj, 'myfig', 'value',...
        figure('Position',[pos wh], ...
        'MenuBar','none', ...
        'ToolBar','none', ...
        'NumberTitle', 'off',...
        'Name','neurobrowser v 0.2',...
        'Resize','on',...
        'closerequestfcn', 'neurobrowser(''Close'')') ...
        );
    

    
	
    % Create 2 non-GUI SoloParams, that will be useful.

    SoloParamHandle(obj, 'rat', 'value', '');  %Current Protocol
    SoloParamHandle(obj, 'sessids', 'value',[]); % This increments with each 'END action'
	SoloParamHandle(obj, 'sessid', 'value',0); % This increments with each 'END action'
	SoloParamHandle(obj, 'cellid', 'value',0); % This increments with each 'END action'
	SoloParamHandle(obj, 'protocol', 'value',''); % This increments with each 'END action'
	SoloParamHandle(obj, 'pd', 'value',[]); % This increments with each 'END action'
	SoloParamHandle(obj, 'peh', 'value',[]); % This increments with each 'END action'
	
	
	
  

    % Then the experimenter menu
    MenuParam(obj, 'ExprmtrMenu', {''}, 1 , 5, 100, 'label', 'Experimenter', ...
        'TooltipString', sprintf('\nPick an experimenter.  Or pick none to\n select a rat using the old system.') ...
        );
    mh= get_ghandle(ExprmtrMenu);  %#ok<NODEF>
    lh=get_glhandle(ExprmtrMenu);
    set(mh,'ButtonDownFcn','');  % This prevents the auto_set dialog from accidentaly popping up.
    set(lh(2), 'Position', [160 620 100 20]);
    set(mh, 'FontSize', 14);
    set(lh(2), 'FontSize', 14);
    set(lh(2), 'BackgroundColor', [.8 .8 .8]);
    ph=get(mh,'Parent');
    set(ph, 'BorderType','none');
    set(mh, 'Position', [5 620 150 20]);
    set_callback(ExprmtrMenu , {mfilename, 'fillRatMenu'});
	
	% QUICKVIEW BUTTON
	ToggleParam(obj, 'only_phys', 1 , 270, 620,'OnString','Only showing recording sessions',...
		'OffString','Showing all sessions');
	set_callback(only_phys,{mfilename,'fillExprmtrMenu'});
	

    % The Rat List
    ListboxParam(obj, 'RatMenu', {'Rats'}, 1 , 5, 5, 'label', 'Rat', ...
        'TooltipString', sprintf('\nSelect a rat') ...
        );
    set_callback(RatMenu,{mfilename,'fillSessList'});
    mh= get_ghandle(RatMenu);
    set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
    set(mh, 'FontSize', 13);
    set(mh, 'Position', [5 200 100 400]);

	%The Session List

    ListboxParam(obj, 'SessList', {'Sessions'}, 1 , 5, 5, 'label', 'Rat', ...
        'TooltipString', sprintf('\nSelect a session.\nEach row is:\nSession Date, n_done_trials, %% correct') ...
        );
    set_callback(SessList,{mfilename,'showSessInfo'});
    mh= get_ghandle(SessList);
    set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
    set(mh, 'FontSize', 13);
    set(mh, 'Position', [110 200 245 400]);

	
	%The Cell List
   
    ListboxParam(obj, 'CellList', {'Cells'}, 1 , 5, 5, 'label', 'Rat', ...
        'TooltipString', sprintf('\nSelect a cell.') ...
        );
    set_callback(CellList,{mfilename,'showCellInfo'});
    mh= get_ghandle(CellList);
    set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
    set(mh, 'FontSize', 13);
    set(mh, 'Position', [360 200 75 400]);
	set(mh, 'Max' , 5);
	

	%The Sessions info Box
	
	SubheaderParam(obj, 'SessInfo', sprintf('Session Info'),5,5);
    mh= get_ghandle(SessInfo);
    set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
    set(mh, 'FontSize', 13);
    set(mh, 'Position', [5 5 430 190]);
	set(mh, 'HorizontalAlignment', 'Left');

	
	%The Cell info Box
	SubheaderParam(obj, 'CellInfo', 'Cell Info',  5, 5  );
    mh= get_ghandle(CellInfo);
    set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
    set(mh, 'FontSize', 13);
    set(mh, 'Position', [440 380 210 220]);
	set(mh, 'HorizontalAlignment', 'Left');
	
	% Plot Buttons
	
	PushbuttonParam(obj, 'SendToPokesPlot', 450, 20, 'label','Send Data to PokesPlot');
	set_callback(SendToPokesPlot, {mfilename, 'sendToPokesPlot'});
	
	PushbuttonParam(obj, 'SessPlot', 450, 40, 'label','Load Session Data');
	set_callback(SessPlot, {mfilename, 'plotSess'});
	
	PushbuttonParam(obj, 'CellPlot', 450, 60, 'label','Plot Cell Data');
	set_callback(CellPlot, {mfilename, 'plotCell'});
	
	PushbuttonParam(obj, 'CutPlot', 450, 80, 'label','View cutting notes');
	set_callback(CutPlot, {mfilename, 'plotCutting'});
	
	PushbuttonParam(obj, 'psthPlot', 450, 100, 'label','plot PSTH');
    ToggleParam(obj, 'plotMean', 0, 630, 100, ...
        'OnString', 'M', 'OffString', 'R', ...
        'position', [630, 100, 20, 20], ...
        'TooltipString', sprintf('\nBlack: plot mean PSTH only \nBrown: plot mean and range of PSTH'));
	set_callback(psthPlot, {mfilename, 'plotPSTH'});
	
	ToggleParam(obj, 'plotSides', 0, 630, 100, ...
        'OnString', 'M', 'OffString', 'R', ...
        'position', [630, 100, 20, 20], ...
        'TooltipString', sprintf('\nBlack: plot mean PSTH only \nBrown: plot mean and range of PSTH'));
	
	
% 	% ConditionalsList
% 	ListboxParam(obj, 'TrialTypesList', {'Trial Types'}, 1 , 5, 5, ...
% 		'TooltipString', sprintf('\nSelect one or more trial types.') ...
% 		);
% 
% 	mh= get_ghandle(TrialTypesList);
% 	set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
% 	set(mh, 'FontSize', 13);
% 	set(mh, 'Position', [440 250 105 125]);
% 	set(mh, 'Max' , 5);
% 
% 	% BehaviorList
% 	ListboxParam(obj, 'BehaviorList', {'Behav. Meas.'}, 1 , 5, 5, ...
% 		'TooltipString', sprintf('\nSelect one or more behavior measures.') ...
% 		);
% 
% 	mh= get_ghandle(BehaviorList);
% 	set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
% 	set(mh, 'FontSize', 13);
% 	set(mh, 'Position', [550 250 105 125]);
% 	set(mh, 'Max' , 5);
% 
% 	% EventList
% 	
% 	ListboxParam(obj, 'EventList', {'poke1sound','poke2','poke2sound','poke3','reward'}, 1 , 5, 5, ...
% 		'TooltipString', sprintf('\nSelect one or more behavior measures.') ...
% 		);
% 
% 	mh= get_ghandle(EventList);
% 	set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
% 	set(mh, 'FontSize', 13);
% 	set(mh, 'Position', [440 125 210 120]);
% 	set(mh, 'Max' , 1);
% 	
% 	str={'poke1sound','poke2','poke2sound','poke3','reward'};
% 	set(mh,'String',str);
% 	
% 
%     % The Status Bar
%     SubheaderParam(obj,'StatusBar','Ready',5,5);
%     mh= get_ghandle(StatusBar); %#ok<NODEF>
%     set(mh,'ButtonDownFcn','');   % This prevents the auto_set dialog from accidentaly popping up.
%     set(mh, 'Position', [0 0 650 45]);
%     set(mh, 'FontName','Arial');
%     set(mh, 'FontSize',14);
%     set(mh, 'BackgroundColor', [.9 1 1])

    neurobrowser('fillExprmtrMenu');
  
  
    return;
    % init
end
%% Deal with the other possible behaviors
set(value(myfig),'Pointer','watch')
drawnow
if nargin>=2 && isa(varargin{1}, class(obj)), action = varargin{2}; varargin = varargin(3:end);
else                                          action = varargin{1}; varargin = varargin(2:end);
end;

switch action,

%% fillExprmtrMenu

    case 'fillExprmtrMenu',

        disable(ExprmtrMenu); %#ok<NODEF>
        [xprs]=getExperimenters(value(only_phys));
		
		if isempty(xprs)
			xprs={''};
		end



        mh=get_ghandle(ExprmtrMenu);
        set(mh,'String',xprs);
        ExprmtrMenu.value=1;
        enable(ExprmtrMenu);
        neurobrowser('fillRatMenu');
        
%% fillRatMenu   
    case 'fillRatMenu'

		disable(ExprmtrMenu); %#ok<NODEF>
		disable(RatMenu);

		mh=get_ghandle(RatMenu);

		if isempty(value(ExprmtrMenu))
			set(mh, 'String', {''});
		else
			rats=getRats(value(ExprmtrMenu),value(only_phys));
			set(mh, 'String', rats);
		end
		RatMenu.value=1;
		if isempty(value(RatMenu))
			SessInfo.value=['Sorry, ' value(ExprmtrMenu) ' does not have any rats with settings.'];
		end
		enable(RatMenu);
		enable(ExprmtrMenu);
		neurobrowser('fillSessList');
%% fillSessList   
    case 'fillSessList'

		disable(ExprmtrMenu); %#ok<NODEF>
		disable(RatMenu);
		mh=get_ghandle(SessList);

		if isempty(value(RatMenu))
			set(mh, 'String', {''});
			sessids.value=[];
		else
			[sessid, sessstr]=getSessions(value(RatMenu),value(only_phys));
			set(mh, 'String', sessstr);
			sessids.value=sessid;
		end
		SessList.value=1;
		enable(RatMenu);
		enable(ExprmtrMenu);
		%neurobrowser('fillCellList');
		neurobrowser('showSessInfo');
		
		
%% fillCellList   
    case 'fillCellList'

		mh=get_ghandle(CellList);
		sh=get_ghandle(SessList);
		sind=get(sh,'Value');
		set(mh,'Value',1)  % do this here so the value will not be set to an invalid value

		if isempty(value(SessList))
			set(mh, 'String', {''});
		else
			[cellid]=getCells(sessids(sind));
			set(mh, 'String', cellid);
		end
		%	set(mh,'Value',1)
		CellList.value=1;
		enable(RatMenu);
		enable(ExprmtrMenu);
		neurobrowser('showCellInfo');




%%		showSessInfo
	case 'showSessInfo'
		sh=get_ghandle(SessList);
		sind=get(sh,'Value');
		sessid.value=sessids(sind);
		
		protocol.value=char(bdata('select protocol from sessions where sessid="{Si}"',sessid+0));
		sind=bdata('select protocol_data from sessions where sessid="{Si}"',sessid+0);
		pd.value=sind{1};
		
		[tt,bm]=organizePD(value(pd));
	%	popList(TrialTypesList, [{''} tt{:}]);
	%	popList(BehaviorList, [{''} bm{:}]);
		
		
 		ev=bdata('select evnt_strt from events where sessid="{Si}"',sessid+0);
 		if isempty(ev)
			peh.value=[];
		else
		peh.value=ev{1}.peh;
        end
    
		str=getSessInfo(value(sessid));
		mh=get_ghandle(SessInfo);
		set(mh,'String',str);

        if sum(strcmp(value(protocol), {'ProAnti2', 'ProAnti'})),
            evtstr = {'poke1sound','poke2','poke2sound','poke3','reward'};
        elseif strcmp(value(protocol), {'ExtendedStimulus'}),
            evtstr = {'cpoke', 'cpoke2', 'spoke'};
        else
            evtstr = {'no events to display'};
        end;
   %     popList(EventList, evtstr);

		neurobrowser('fillCellList');
%%		showCellInfo
	case 'showCellInfo',
		cellid.value=value(CellList);
		if numel(value(cellid))==1
		str=getCellInfo(cellid+0);
		else
			str='Cannot display info for multiple cells';
		end
		mh=get_ghandle(CellInfo);
		set(mh,'String',str);

    

		% fill event list - this might be ugly.
		
% 		fn=fieldnames(peh{1}
		

%% get_protocol

    case 'get_protocol',
        obj=value(protocol);
%% get_sessid

    case 'get_sessid',
        obj=value(sessid);
%% get_info
	case 'get_info',
		obj=[];
		obj.experimenter= value(ExprmtrMenu);
		[obj.protocol,obj.sessdate,obj.ratname]=bdata('select protocol, sessiondate, ratname from sessions  where sessid = "{S}"',value(sessid));
		obj.protocol=obj.protocol{1};
		obj.sessdate=obj.sessdate{1};
		obj.ratname=obj.ratname{1};
%% plotsess
	case 'plotSess',
try
	
	pd=bdata('select protocol_data from sessions where sessid ="{Si}"',value(sessid));
	assignin('base','pd',pd{1});
catch
	warning('neurobrowser:plotsess',['no session plotting function defined for protocol:' value(protocol)]);
end

%% plotcell
	case 'plotCell',
			tpeh=value(peh);
		switch(value(EventList)),
			case 'poke1sound',
				ref=extract_event(tpeh,'poke1sound');
			case 'poke2',
				ref=extract_event(tpeh,'wait_for_poke2',2);
			case 'poke2sound',
				ref=extract_event(tpeh,'poke2sound');
			case 'poke3',
				ref=extract_event(tpeh,'wait_for_poke3',2);
			case 'reward',
				ref=extract_event(tpeh,'give_reward');

		end
		cs=celllisthelper(CellList);
		[cid,ts]=bdata(['select cellid,ts from spktimes where cellid in (' cs ' )']);
		if isempty(value(TrialTypesList))
			cond=ones(size(ref));
			condstr='Nothing';
		else
			tpd=value(pd);
			[cond,condstr]=procTT(tpd,value(TrialTypesList));
			if isempty(intersect({'gotit','hit'},value(TrialTypesList)))
				gdt=procTT(tpd,'gotit');
				ref=ref(gdt==1);
				cond=cond(gdt==1);
			end
		end
		for tx=1:numel(ts)
			h=rasterC(ref,ts{tx},4e3,4e3,10,cond);
			set(h,'Name',['CellID:' num2str(cid(tx)) ', Ref Event: ' value(EventList) ', Cond. On: ' condstr]);
		end
% 		cs=celllisthelper(CellList);
% 		if isempty(value(TrialTypesList))
% 			action='rasters';
% 		else
% 			action=value(TrialTypesList);
% 		end
% 		
% 		shittyPlot(sessid+0, cs,action);
% 		
% % 
		
% try
% 	sh=get_ghandle(SessList);
%     sind=get(sh,'Value');
% 	sessid=sessids(sind);
%     cellid=value(CellList);
% 	prot=bdata('select protocol from sessions where sessid="{Si}"',sessid);
% 	eval(['cplot' value(protocol) '(' num2str(cellid) ');']);
% catch
% 	warning('neurobrowser:plotsess',['no cell plotting function defined for protocol:' value(protocol)]);
% end
%% plotPSTH
	case 'plotPSTH',
        tpeh=value(peh);
        switch(value(protocol)),
            case {'ProAnti', 'ProAnti2'},
                switch(value(EventList)),
                    case 'poke1sound',
                        ref=extract_event(tpeh,'poke1sound');
                    case 'poke2',
                        ref=extract_event(tpeh,'wait_for_poke2',2);
                    case 'poke2sound',
                        ref=extract_event(tpeh,'poke2sound');
                    case 'poke3',
                        ref=extract_event(tpeh,'wait_for_poke3',2);
                    case 'reward',
                        ref=extract_event(tpeh,'give_reward');
                end
            case 'ExtendedStimulus',
                switch(value(EventList)),
                    case 'cpoke',
                        ref = extract_event(tpeh, 'wait_for_cpoke', 2);
                    case 'cpoke2',
                        ref = extract_event(tpeh, 'wait_for_cpoke2', 2);
                    case 'spoke',
                        ref = extract_event(tpeh, 'wait_for_spoke', 2);
                end;
        end;
		cs=celllisthelper(CellList);
		[cid,ts]=bdata(['select cellid,ts from spktimes where cellid in (' cs ' )']);
		if isempty(value(TrialTypesList))
			cond=ones(size(ref));
			condstr='Nothing';
		else
			tpd=value(pd);
			[cond,condstr]=procTT(tpd,value(TrialTypesList));
			if isempty(intersect({'gotit','hit', 'hits'},value(TrialTypesList)))
				gdt=procTT(tpd,{'gotit', 'hits'});
				ref=ref(gdt>=1);
				cond=cond(gdt>=1);
			end
		end
		for tx=1:numel(ts)
			h=psthC(ref,ts{tx},4e3,4e3,10,cond, value(plotMean));
			set(h,'Name',['CellID:' num2str(cid(tx)) ', Ref Event: ' value(EventList) ', Cond. On: ' condstr]);
		end
%% sendToPokesPlot
	case 'sendToPokesPlot'

    % get the data from MySQL:
    cs=celllisthelper(CellList); %#ok<NODEF>
    if ~isempty(cs), 
      [cid,ts]=bdata(['select cellid,ts from spktimes where cellid in (' cs ' )']);
    end;
    
    sp = get_sphandle('name', 'I_am_PokesPlotSection');
    % If a pokes plot isn't open yet, open one:
    if isempty(sp),
      % We're going to try to get the state colors from the protocol. First
      % we see whether state_colors.m is a method of the protocol object.
      % If that doesn't work, we try the action 'get_state_colors'. If that
      % doesn't work, we use neurobrowser's default state colors (which are
      % the same as ProAnti2's on 2-Apr-08.
      protocol_name = bdata('select protocol from sessions where sessid="{Si}"', sessid+0);
      protocol_obj  = eval(protocol_name{1});
      the_state_colors = [];
      if ismethod(protocol_obj, 'state_colors'),
        the_state_colors = struct('states', state_colors(protocol_obj));
      end;
      if isempty(the_state_colors) || ~isstruct(the_state_colors),
        try
          the_state_colors = struct('states', eval([protocol_name{1} '(''get_state_colors'')']));
        catch
        end;
      end;
      if isempty(the_state_colors) || ~isstruct(the_state_colors),
        the_state_colors = state_colors(obj);
      end;
      
      PokesPlotSection(obj, 'init', -100, -100, the_state_colors);
      sp = get_sphandle('name', 'I_am_PokesPlotSection');
    end;

    % Does the parsed_events SoloParamHandle exist already?
    pe = get_sphandle('fullname', 'ProtocolsSection_parsed_events');
    if isempty(pe), % If not, create it, give it to PokesPlot, and also create 
      % and give all the other globals that PokesPloy expects:
      
      SoloParamHandle(obj, 'parsed_events'); pe = parsed_events;
      SoloParamHandle(obj, 'latest_parsed_events'); 
      SoloParamHandle(obj, 'n_done_trials'); 
      SoloParamHandle(obj, 'n_started_trials'); 
      SoloParamHandle(obj, 'n_completed_trials'); 
      DeclareGlobals(obj, 'ro_args', ...
        {'parsed_events', 'latest_parsed_events', 'n_done_trials', ...
        'n_started_trials', 'n_completed_trials'});      
    else
      pe = pe{1};
    end;

    % Now set the value of parsed_events and its history over trials:
    es = bdata('select evnt_strt from events where sessid="{Si}"', sessid+0);
    if ~isempty(es),
      peh = es{1}.peh;
    else
      pevs = bdata('select ProtocolsSection_parsed_events from protocol.ProAnti2 where sessid="{Si}"', sessid+0);
      for i=1:length(pevs), pevs{i} = pevs{i}{1}; end;
      peh = pevs;
    end;
    if isempty(peh),
      fprintf(1, 'No history of parsed_events, exiting without redrawing\n'); 
    else
      set_history(pe, peh);
      nullstruct1 = struct('starting_state', [], 'ending_state', [], 'state_0', [NaN peh{end}.states.state_0(2,1)]);
      nullstruct2 = struct('starting_state', struct, 'ending_state', struct);
      pe.value                   = struct('states', nullstruct1, 'pokes', nullstruct2);
      latest_parsed_events.value = struct('states', nullstruct1, 'pokes', nullstruct2);
      n_done_trials.value        = length(peh);
      n_completed_trials.value   = length(peh);
      n_started_trials.value     = length(peh)+1;

      % If I can, set the spikes in parsed_events.
      if ~isempty(cs),
        set_spikes_in_parsed_events(pe, ts{1});
      end;
      
      owner = get_owner(sp{1});
      PokesPlotSection(eval(owner(2:end)), 'redraw');
    end;

    
    
%% plotCutting	
	case 'plotCutting',
		cn=bdata('select cutting_notes from phys_sess where sessid="{Si}"',sessid+0');
		if isempty(cn)
			cn{1}='';
		end
		
		h=msgbox(char([cn{1}]'),['Cutting Notes for session ' num2str(sessid+0)]);
		c=get(h,'Children');
		c2=get(c(1),'Children');
		set(c2,'FontSize',11);
		p=get(h,'Position');
		set(h,'Position',[p(1) p(2) p(3) p(4)+20])
	

%% Close

    case  'Close'
        delete(value(myfig));

        delete_sphandle('owner', ['^@', mfilename '$']);
        obj = [];


        
        
        


    otherwise
        warning('Unknown action " %s" !', action);%#ok<WNTAG>
end
set(value(myfig),'Pointer','arrow')
return;


function popList(lp,str)

lp.value=1;
mh=get_ghandle(lp);
set(mh,'String',str);
lp.value=1;

function x=celllisthelper(CL)
tx=value(CL);
x='';
if isnumeric(tx)
	x=num2str(tx);
else
	for xi=1:numel(tx)
		x=[x tx{xi} ','];
	end
	x=x(1:end-1);
end


function [cond,condstr]=procTT(tpd,TTL)
cond=0;
condstr=[];
if ~iscell(TTL)
	TTL={TTL};
end
for lx=1:numel(TTL)
    try,
    	cond=cond+10^(lx-1)*tpd.(TTL{lx});
        condstr=[condstr TTL{lx} ','];
    catch,
        1;
    end;
end
condstr=condstr(1:end-1);







