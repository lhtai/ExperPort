function varargout=check_sphDB(name, varargin)
% [vals]=check_sphDB(sph_name, varargin)
% Usage: if you want to check the value of a certain sph that is in the
% protocols table for your protocol.
% This will become more flexible but for now you must specify a name that
% matches a single sph name
%
% 
% eg. val=check_sphDB('goodPoke3','ratname','J033','sessiondate','2008-06')
%
% will return the goodPoke3 value from each trial for J033 in June 2008 ordered from earliest to latest.
%
% eg. val=check_sphDB('goodPoke3','protocol','proanti2','sessiondate','2008-06-05')
%
% Will return the goodPoke3 for ALL rats running the proanti2 protocol on
% June 5, 2008.  Note, your query will run much slower if you don't specify
% a rat. (This one took 9 seconds)
%
% if you use a vague name, 
%
% eg. check_sphDB('AntiBias','ratname','J033','sessiondate','2008-06')
% 
% You get a helpful message that shows all the matching names, so you can
% specify which one you like.



pairs={'ratname'        , '*';...
       'protocol'       , '';...
       'experimenter'   , '%';...
       'sessiondate'    , '*';...
       'sph_name'       , '';...
       'regexp_name'    , 0;}; 
parseargs(varargin,pairs);

if nargin==0
    warning('You must specify an SPH name');
end


if isempty(ratname)
    [ans]=inputdlg('this query will take a long time, because you have not specified a rat\n Continue?');
    if ans(1)=='N' || ans(1)=='C'
        return;
    end
end


if isempty(protocol) && ratname(1)=='%'
    warning('You must provide  either a ratname or a protocol')
    return;
elseif isempty(protocol)
    protocol=bdata('select protocol from sessions where ratname="{S}" order by sessiondate desc limit 1', ratname);
    protocol=protocol{1};
end

% get all matching fields
[fullname,b,b,b,b,b]=bdata('show columns from protocol.proanti2 where field regexp "{S}"', name);

if numel(fullname)~=1 
    helpdlg([{'The SPH name matched the following names:'}; fullname ; {'Please be more specific'}])
    
if nargout>0
    varargout{1}=fullname;
end
    %if ans(1)=='N' || ans(1)=='C'
    %    return;
   % end
   return;
end

if ratname=='*'
    rat_clause='';
elseif regexp_name
    rat_clause=[' ratname regexp "' ratname '" '];
else
    rat_clause=[' ratname = "' ratname '" '];
end

if experimenter=='%'
    experimenter_clause='';
elseif strfind(experimenter,'%')
    experimenter_clause=[' experimenter like "' experimenter '" '];
else
    experimenter_clause=[' experimenter = "' experimenter '" '];
end



% make cases based on the inputs to make this more efficient.  
% also i think first make a temp table of sessids based on the
% date/experimenter/ratname.  THEN fetch the rows of the protocol table.
% 

% vals=bdata(['select '  fullname{1} ' from protocol.' protocol ' as p, sessions as s where s.sessid=p.sessid and ratname = "{S}" and experimenter like "{S}" and sessiondate regexp "{S}"'],...
%     ratname, experimenter, sessiondate);

vals=bdata([' select '  fullname{1} ' from protocol.' protocol ' as p where p.sessid in (select sessid from sessions where ' rat_clause experimenter_clause ' and sessiondate regexp "{S}")'], sessiondate);


if nargout==0
    vals
else
    varargout{1}=vals;
end

        
   
   