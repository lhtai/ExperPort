function ModuleInit(name,init)

% MODULEINIT(NAME,INIT)

% INIT parameter is optional name of initialization case

% CDB: Adds in exper.name.param to the exper structure; and

%      then fills that with fields priority, dependents, and open.

%      Finally, calls name('init'); if exper.name.param.sequence exists, 

%      then also calls name('sequence'); and restores the modules window pos

% 



global exper

	

	p.param = [];

	if ~isfield(exper,lower(name))

		exper = setfield(exper,lower(name),p);

	end

	InitParam(lower(name),'priority','value',5,'pref',0);

	InitParam(lower(name),'dependents','list',{},'pref',0);

	InitParam(lower(name),'open','value',1,'pref',0);

		

	% call the module's initialization

    if nargin < 2

        CallModule(name,'init');

    else 

        CallModule(name,init);

    end

    

	% Set the checkbox in control

	set(findobj('tag','modload','user',name),'checked','on');



	% Put me in the control sequence

	if ExistParam('control','sequence')

        CallModule('control','sequence');

        RestorePos(GetParam('control','user'),lower(name));

    end

    

    