% [outflag] = load_solouiparamvalues(ratname, varargin)
% Loads a 'settings' file, containing the value of all UI Solo params
% for a particular object. The object is determined either through
% determine_owner.m (which usually returns the class of the calling
% object), or, if the optional parameter 'child_protocol', is passed
% in, by the class of the value of the passed child_protocol.
%   
% All the settings files are stored in Solo_datadir/Settings, where
% Solo_datadir is a global variable containing the pathname of the
% relevant directory.
%
% RETURNS: outflag=1 if the settings were loaded, outflag=0 if they were
% not loaded (e.g., user hit cancel, or file not found, or any other
% reason).


%     Modified slightly to use better directory hierarchy
%       (.../SoloData/Settings/experimentername/ratname/).
%     Protocols should now pass in arguments of the form
%       'experimenter','mr.biggles'
%       in addition to other arguments in order to specify the experimenter
%       name.
%     When experimenter is not specified, we default to old behavior
%       (which is .../SoloData/Settings/ratname).

% New techinician GUI automatically loads most recent settings for a
% rat.  added a second possible output , which returns the file used.

% <~> Code has been changed slightly to default to loading settings files
%       dates (within filename) no later than today's date. This allows us
%       to commit settings files for multiple dates in the future at once,
%       and not load the file for e.g. the 29th on the 25th. Any files can
%       still be selected manually from the pop-up window, of course, but
%       the default won't go beyond the last setting file for today's date.
%           Oct 25, 2007 (commit may be slightly later)

function [outflag, varargout] = load_solouiparamvalues(ratname, varargin)
global Solo_datadir;



pairs = { ...
    'child_protocol', [] ; ...
    'owner',          '' ; ...
    'experimenter'  , '' ; ...  % added for new directory hierarchy
    'interactive',     1 ; ...  % added for compatibility with new techinicial GUI , jerlich 6/27/07
    };
parse_knownargs(varargin, pairs);

% <~> There was a hole in the case handling before that resulted in
%       owner and child_protocol being treated differently.
%     I've shuffled things around and made small changes such that
%       child_protocol overrides owner, THEN checking is done.
%     All files will now be saved and loaded with '@' included;
%       @protocolobj-inherited saving/loading is no longer different.
%     Please be careful in the future when adding code.     

if      ~isempty(child_protocol), owner = class(value(child_protocol)); end; % the child protocol owns all vars

if      isempty(owner), owner = determine_owner;
elseif  ~ischar(owner), error('optional param owner must be a string');
end;

if      owner(1) ~= '@', owner = ['@' owner]; end;


% <~> added experimenter
if ~isempty(experimenter) && ~ischar(experimenter),  error('optional param experimenter must be a string'); end;
% <~> end added experimenter


% ---  DEFINE THE SETTINGS DIRECTORY  ---------
if isempty(Solo_datadir),
    Solo_datadir=Settings('get','GENERAL','Main_Data_Directory');
    if isnan(Solo_datadir) || isempty(Solo_datadir)
        Solo_datadir=[pwd filesep '..' filesep 'SoloData'];
    end
end;
   
   settings_path = [Solo_datadir filesep 'Settings'];
   if ~exist(settings_path, 'dir'),
      success = mkdir(Solo_datadir, 'Settings');
      if ~success, error(['Couldn''t make directory ' settings_path]); end;
   end;
   if settings_path(end)~=filesep, settings_path=[settings_path filesep]; end;

   % <~> Added experimenter here instead of later on to reduce
   %       probability of break.
   %     Note that organization of filesep applications don't always match
   %       for the load and save fns. :P
   if ~isempty(experimenter)
       settings_path = [settings_path experimenter filesep];
   end;
   % <~> end Added experimenter

   
   % --- DETERMINE THE FULL SET OF UI HANDLES THAT THE OWNER OBJECT HAS ---
   handles = get_sphandle('owner', owner);
   k = zeros(size(handles));
   for i=1:length(handles),
      if (~isempty(get_type(handles{i})) || get_save_with_settings(handles{i}))  &&  ...
             ~ismember(get_type(handles{i}), {'disp' 'pushbutton' 'header' 'subheader'}),
         k(i) = 1;
      end;
   end;
   handles = handles(find(k));
   

   % --- FIND FULLNAME, THE LATEST FILENAME THAT MATCHES THE OWNER AND THE RAT
   rat_dir = [settings_path ratname];
   if ~exist(rat_dir, 'dir') % <~> specified 2nd arg to speed command up
       success = mkdir(settings_path, ratname);
       if ~success, error(['Couldn''t make directory ' rat_dir]); end;      
   end;    
  if rat_dir(end)~=filesep, rat_dir=[rat_dir filesep]; end;
  
  % <~> Added conditional handling for new filename format.
  %     When experimenter is non-empty, filenames will be of the form
  %       settings_@protocolobj_experimentername_ratname_YYMMDDz
  %     Otherwise (if experimenter is empty), they will be of the old form:
  %       settings_@protocolobj_ratname_YYMMDDz
  % <*> edited for readability - jerlich 6/27/07
  
  if ~isempty(experimenter), 
      experimenter_ = [experimenter '_']; 
  else
   experimenter_ = '';
  end;
  % <~> end Added conditional handling for new filename format.
  
   %     We search for the settings file (within the proper directory for
   %       this rat) that has the latest date number that does not
   %       correspond to a future date.
   u = dir([rat_dir 'settings_' owner '_' experimenter_ ratname '*.mat']);
   fullname = [rat_dir 'settings_' owner '_' experimenter_ ... % <~> added experimenter_
       ratname '_' yearmonthday 'a'];
   no_settings_flag=1;
   if ~isempty(u),
      [filenames{1:length(u)}] = deal(u.name); filenames = sort(filenames'); %#ok<UDIM> (can't use dimension argument with cell sort)
      for i=length(u):-1:1, %     search from the end back
          file_date_num = textscan(filenames{i},['settings_' owner '_' experimenter_ ratname '_%n%*c.mat']);
          if         ~isempty(file_date_num{1}) ...
                  &&  file_date_num{1} <= str2double(yearmonthday),
              fullname = [rat_dir filenames{i}]; %     We've found it.
              no_settings_flag=0;
              break;
          end;
      end;
   end;
   
   % --- USER DIALOG TO CHOOSE FILE TO LOAD; DEFAULT IS FULLNAME
   rn = [experimenter_ ratname]; % <~> added experimenter_
   
   if interactive
       [fname, pname] = ...
           uigetfile({['settings_' owner '*' rn '*.mat'], ...
           ['settings_' owner ' ' rn ' files (' owner '*' rn '*.mat)'] ; ...
           ['*' rn '*.mat'], [rn ' files (*' rn '*.mat)'] ; ...
           ['*' owner '*.mat'], [owner ' files (*' owner '*.mat)'] ; ...
           '*.mat',  'All .mat files (*.mat)'}, ...
           'Load settings', fullname);
       if fname == 0, outflag = 0; return; end;
       load([pname fname]);
       if nargout==2
           varargout{1}=[pname fname];
       end
   else  % not interactive
       if nargout==2
           varargout{1}=fullname;
       end
       if no_settings_flag
           warnDLG('No Settings for this rat, using protocol defaults','NO SETTINGS!');
           outflag=0;
           return;
       else
           try
               load(fullname)
           catch
               errordlg(lasterr)
               outflag=0;
               return;
           end
       end
   end

   
   % --- SET POSITION OF MAIN FIGURE BELONGING TO THIS PROTOCOL ---
   protocol_name = get_sphandle('owner', owner, 'name', 'protocol_name');
   if ~isempty(protocol_name) && exist('fig_position', 'var') && ...
        ~isempty(fig_position),
      protocol_name = protocol_name{1};
      % Get the main figure for this protocol and set its position
      f = findobj(get(0, 'Children'), 'Name', value(protocol_name));
      set(f, 'Position', fig_position); drawnow;
      % If window is too big, Macs automatically move it after drawnow and
      % can be a little off-screen. Check the position and correct if needed.
      pos = get(f, 'Position');
      if pos(2)<0, % If bottom is below screen make window shorter and move up
         pos(4) = pos(4) + pos(2); pos(2) = 0;
         set(f, 'Position', pos); drawnow;
      end;
   end;

   % --- NOW SET THE VALUES OF THE HANDLES ---
   fnames = fieldnames(saved);
   % Make a place to store all the SPHs that we find, for future use with 
   % autoset. Keys will be fnames, elements will the existing SPHs.
   myhandles = cell2struct(cell(size(fnames)), fnames, 1);   
   updated_handles = {}; % A list of handles that had their values
                         % updated. This will be used below for
                         % calling all the corresponding callbacks. 
   for hi=1:length(handles),
      % For each saved value, use the name to find the corresponding
      % existing handle from within the current owner's handles. 
      % get_sphandle.m is the service to do this with. 
      % However, get_sphandle does regexp's (see regexp.m); so, for an exact
      % match to the full string, we specify '^' (start of string) and '$'
      % (end of string) at the start and end, respectively
      sph_fullname=get_fullname(handles{hi});
      myhandles.(sph_fullname) = handles(hi);
         try
            if get_saveable(handles{hi})
            handles{hi}.value = saved.(sph_fullname);
             
            % Now store the handle in a list of updated handles; this will
            % be used for callbacks below.
            updated_handles = [updated_handles ; handles(hi)];
            end
         catch % In case the handle couldn't be loaded up for some reason:
         last_error=lasterror;
         if isequal(last_error.identifier,'MATLAB:nonExistentField')
            warning('Solo:LoadUI:NewSPH', ['You created a new handle ("%s") since these settings\n' ...
              'were saved, no setting for it can be loaded.'], get_fullname(handles{hi}));
         else
            fprintf(2, '\n\n   *** Warning! ***\n');
            fprintf(2, ['Couldn''t set the value of "%s" while loading:\n' ...
                        'you''ll have to set it yourself, manually.\n'], ...
                    sph_fullname);
            if ischar(saved.(sph_fullname)),
               fprintf(2, '  Intended value was "%s"\n\n', saved.(sph_fullname));
            elseif isnumeric(saved.(sph_fullname)),
               fprintf(2, '  Intended value was %g\n\n', saved.(sph_fullname));
            end;
            fprintf(2, 'The error message was "%s"\n\n\n', lasterr);
         end;
         end
   end;

   
   % --- NOW CHECK FOR HANDLES THAT WERE NOT UPDATED BUT HAVE A DEFAULT
   % --- RESET VALUE 

   unloaded_handles = setdiff_sph(handles, updated_handles);
   for i=1:length(unloaded_handles),
      % If there is a defined default reset value for the handle, this
      % function call will now set its value to that:
      restore_default_reset_value(unloaded_handles{i});
   end;
   
   
   % --- CALL ALL NECESSARY CALLBACKS FROM CHANGES TO HANDLE VALUES
   % First, get a list of all the callbacks. First column is number of
   % callback args.
   cback_list = cell(rows(updated_handles), 2);
   ncalls        = 0;
   for i=1:length(updated_handles), 
      cback = get_callback(updated_handles{i});
      if ~isempty(cback), % We have an explicit callback
         % First make sure cback_list has the requisite number of columns
         if cols(cback) > cols(cback_list)
            emptycell = cell(rows(cback_list), cols(cback)-cols(cback_list));
            emptycell(:) = {''};
            cback_list = [cback_list emptycell];
         end;
         % Now store # of args and actual callback
         cback_list(ncalls+1:ncalls+rows(cback),1) = {cols(cback)-1};
         cback_list(ncalls+1:ncalls+rows(cback), 2:1+cols(cback)) = cback;
         ncalls = ncalls+rows(cback);
      else % Implicit callback for method with same name as SPH
         if exist([owner filesep get_name(updated_handles{i}) '*.m'], 'file'),
            ncalls = ncalls+1;
            cback_list{ncalls,1} = 0;
            cback_list{ncalls,2} = get_name(updated_handles{i});
         end;
      end;
   end;
   cback_list = cback_list(1:ncalls,:);
   if ~isempty(cback_list),
      if iscellstr(cback_list(:,cols(cback_list)))
         cback_list = uniquecell(cback_list);
      else
         cback_list = uniquecell_nonsquare(cback_list);
      end;
   end;
   %
   % Ok, now call all the callbacks...
   % First make an empty object:
   try
       if strcmp(owner(1),'@')
          obj = feval(owner(2:end),  'empty');
       else
           obj = feval(owner, 'empty');
       end;
   catch
      fprintf(2, ['When a SoloParamHandle is owned by an object, ' ...
                  'that object must allow constuction with a single '... 
                  ' (''empty'') argument\n']);
      rethrow(lasterror)
   end;
   % Now call them all:
   for i=1:rows(cback_list),
      parse_and_call_sph_callback(obj, owner, '', ...
                                  cback_list(i,2:cback_list{i,1}+2));
   end;
      

   % --- CHECK FOR AUTOSET STATEMENTS; EXECUTE THEM IF NECESSARY
   if exist('saved_autoset', 'var'),
      fnames = fieldnames(saved_autoset);
      for i=1:length(fnames),
         if isfield(myhandles, fnames{i}),
            this_handle = myhandles.(fnames{i});
         else
            % get_sphandle does regexp's (see regexp.m); for an exact match
            % to the full string, we specify '^' (start of string) and '$'
            % (end of string) at the start and end, respectively:      
            this_handle = get_sphandle('fullname', ['^' fnames{i} '$'], ...
                                                   'handlelist', handles);
         end;
         if ~isempty(this_handle), this_handle = this_handle{1}; end;
         autoset_string = strtrim(saved_autoset.(fnames{i}));
         
         if ~isempty(this_handle), % If there is a target handle to load to 
            set_autoset_string(this_handle, autoset_string);
            if isempty(autoset_string),
               RegisterAutoSetParam(this_handle, 'delete');
            else
               RegisterAutoSetParam(this_handle, 'add');
            end;
         end;
      end;
   end;
   
   
   
   outflag = 1;
   return;
   
