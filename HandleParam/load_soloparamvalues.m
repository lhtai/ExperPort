% function [outflag] = load_soloparamvalues(ratname, varargin)
%
% Loads a 'data' file, containing the value of all Solo params
% for a particular object. The object is determined either through
% determine_owner.m (which usually returns the class of the calling
% object), or, if the optional parameter 'child_protocol', is passed
% in, by the class of the value of the passed child_protocol.
%   
% All the data files are stored in Solo_datadir/Data, where
% Solo_datadir is a global variable containing the pathname of the
% relevant directory.
%

% <~> Modified slightly to use better directory hierarchy
%       (.../SoloData/Data/experimentername/ratname/).
%     Protocols should now pass in arguments of the form
%       'experimenter','mr.biggles'
%       in addition to other arguments in order to specify the experimenter
%       name.
%     When experimenter is not specified, we default to old behavior
%       (which is .../SoloData/Data/ratname).


function [outflag] = load_soloparamvalues(ratname, varargin)
   
   global Solo_datadir;

pairs = { ...
    'interactive'      1 ; ...
    'child_protocol', [] ; ...
    'realign', 0         ; ...
    'owner',   ''        ; ...
    'experimenter', ''   ; ... % <~> added this line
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


   % ---  DEFINE THE DATA DIRECTORY  ---------
 
if isempty(Solo_datadir),
    Solo_datadir=Settings('get','GENERAL','Main_Data_Directory');
    if isnan(Solo_datadir) || isempty(Solo_datadir)
    Solo_datadir=[pwd filesep '..' filesep 'SoloData'];
    end
end;

   data_path = [Solo_datadir filesep 'Data'];
   if ~exist(data_path, 'dir'),
      success = mkdir(Solo_datadir, 'Data');
      if ~success, error(['Couldn''t make directory ' data_path]); end;
   end;
   if data_path(end)~=filesep, data_path=[data_path filesep]; end;

   % <~> Added experimenter here instead of later on to reduce
   %       probability of break.
   %     Note that organization of filesep applications don't always match
   %       for the load and save fns. :P
   if ~isempty(experimenter)
       data_path = [data_path experimenter filesep];
   end;
   % <~> end Added experimenter
   
   % --- DETERMINE THE FULL SET OF HANDLES THAT THE OWNER OBJECT HAS ---
   handles = get_sphandle('owner', owner);
   full_owner_handles = handles;
   % We used to not treat pushbuttons, but now we keep them in case they
   % have callback_on_load set to 1 (see @SoloParamHandle/set_callback_on_load.m)
   % Thus the following commented out.  -Carlos.
   % k = zeros(size(handles));
   %    for i=1:length(handles),
   %       if ~ismember(get_type(handles{i}), {'pushbutton'}), k(i) = 1; end;
   %    end;
   % handles = handles(find(k));
   orig_handles = handles;

    
   % --- FIND FULLNAME, THE LATEST FILENAME THAT MATCHES THE OWNER AND THE RAT 
   
   rat_dir = [data_path ratname];

   if realign, rat_dir = [rat_dir filesep 'Realigned' filesep];end;
       
   if ~exist(rat_dir, 'dir') % <~> added second arg to speed up
       success = mkdir(data_path, ratname);
       if ~success, error(['Couldn''t make directory ' rat_dir]); end;      
   end;    
    if rat_dir(end)~=filesep, rat_dir=[rat_dir filesep]; end;   
    
  % <~> Added conditional handling for new filename format.
  %     When experimenter is non-empty, filenames will be of the form
  %       data_@protocolobj_experimentername_ratname_YYMMDDz
  %     Otherwise (if experimenter is empty), they will be of the old form:
  %       data_@protocolobj_ratname_YYMMDDz
  experimenter_ = '';
  if ~isempty(experimenter), experimenter_ = [experimenter '_']; end;
  % <~> end Added conditional handling for new filename format.
  
   u = dir([rat_dir 'data_' owner '_' experimenter_ ratname '*.mat']); % <~> added experimenter_
   if ~isempty(u),
      [filenames{1:length(u)}] = deal(u.name); filenames = sort(filenames);
      fullname = [rat_dir filenames{end}]; 
   else
      fullname = [rat_dir 'data_' owner '_' experimenter_ ratname '_' yearmonthday 'a']; % <~> added experimenter_
   end;

   % --- USER DIALOG TO CHOOSE FILE TO LOAD; DEFAULT IS FULLNAME
   rn = [experimenter_ ratname]; % <~> added experimenter_
   if interactive,
     [fname, pname] = ...
       uigetfile({['data_' owner '*' rn '*.mat'], ...
                  ['data_' owner ' ' rn ' files (' owner '*' rn '*.mat)'] ; ...
                  ['*' rn '*.mat'], [rn ' files (*' rn '*.mat)'] ; ...
                  ['*' owner '*.mat'], [owner ' files (*' owner '*.mat)'] ; ...
                  '*.mat',  'All .mat files (*.mat)'}, ...
                 'Load data', fullname);
     if fname == 0, outflag = 0; return; end; drawnow;
     load([pname fname]);
   else
     try
       [pathstr, fname, ext] = fileparts(fullname); fname = [fname '.' ext];
       load(fullname);
     catch
       error('Couldn''t load file names "%s"\n', fullname);
     end;
   end;
   fname_old = fname;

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
   myhandles = struct;   % old code: = cell2struct(cell(size(fnames)), fnames, 1);
   updated_handles = {}; % A list of GUI handles that had their values
                         % updated. This will be used below for
                         % calling all the corresponding callbacks. 

   for j=1:length(full_owner_handles),
     this_handle = full_owner_handles{j};
     i = find(strcmp(get_fullname(this_handle), fnames));
     if ~isempty(i),
       myhandles.(fnames{i}) = this_handle;
       try
         oldvalue = value(this_handle);         
         this_handle.value = saved.(fnames{i});
         % --- Following is old code For Shraddha protocols with special
         % SPH named 'prot_title'. This code is deprecated and will be
         % phased out.
         if length(fnames{i}) > 9 && strcmpi(fnames{i}(end-9:end),'prot_title')
           if realign > 0, offset = 17; else offset = 7; end;
           ind=findstr(fname_old,'.mat'); yymmdd = fname_old(ind-offset:ind-offset+6);
           val = [saved.(fnames{i}) ': ' yymmdd ];
           this_handle.value = val;
         end;
         % --- end special code (comment by CDB.)
         if ~isempty(get_type(this_handle)) && ~ismember(get_type(this_handle), {'disp' 'pushbutton'}),
           % This was updateable UI handle; store in a list of updated
           % handles; this will be used for callbacks below.
           if ~isequal(oldvalue, value(this_handle)), updated_handles = [updated_handles ; {this_handle}]; end;
         end;
       catch % In case the handle couldn't be loaded up for some reason:
         warning('LOAD_SOLOPARAMVALUES:FailedToSetVal',['Couldn''t set the value of "%s" while loading:\n' ...
           'you''ll have to set it yourself, manually.\n'], fnames{i});
         if ischar(saved.(fnames{i})),         fprintf(2, '  Intended value was "%s"\n\n', saved.(fnames{i}));
         elseif isnumeric(saved.(fnames{i})),  fprintf(2, '  Intended value was %g\n\n',   saved.(fnames{i}));
         end;
         fprintf(2, 'The error message was "%s"\n\n\n', lasterr);
       end;

       % History can in principle store anything, so let's just load it up.
       set_history(this_handle, saved_history.(fnames{i}));
     end;
   end;
   handles = orig_handles; % Make sure we have original full list
   
   % --- NOW CHECK FOR HANDLES THAT WERE NOT UPDATED BUT HAVE A DEFAULT
   % --- RESET VALUE : Note; the following is wrong. unloaded_handles merely means that they were either unloaded or not (GUI or disp or pushbutton). 

   unloaded_handles = setdiff_sph(handles, updated_handles);
   for i=1:length(unloaded_handles),
      % If there is a defined default reset value for the handle, this
      % function call will now set its value to that:
      restore_default_reset_value(unloaded_handles{i});
   end;

   % Check that we'll do the callback on all SPHs that have
   % callback_on_load set to True; for those that do, put them at the top
   % of the "updated_handles" list, even if they weren't updated or are
   % pushbuttons. Dupplicates will be removed from the ensuing callback
   % list.
   for i=1:length(handles)
     if get_callback_on_load(handles{i}),
       updated_handles = [handles(i) ; updated_handles];
     end;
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
            cback_list = [cback_list emptycell];  %#ok<AGROW>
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
     if strcmp(owner(1),'@'), obj = feval(owner(2:end),  'empty');
     else                     obj = feval(owner, 'empty');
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
      % Note that in the callbacks, some SPHs may have been
      % destroyed or created anew such that the old handle to
      % them is no longer valid. So we refresh our list of handles
      full_owner_handles = get_sphandle('owner', owner);

      for j=1:length(full_owner_handles),
        this_handle = full_owner_handles{j};
        this_name   = get_fullname(this_handle);
        if isfield(saved_autoset, this_name),
          autoset_string = strtrim(saved_autoset.(this_name));

          if is_validhandle(this_handle),
            set_autoset_string(this_handle, autoset_string);
            if isempty(autoset_string), RegisterAutoSetParam(this_handle, 'delete');
            else                        RegisterAutoSetParam(this_handle, 'add');
            end;
          end;
        end;
      end;
   end;
   
   
   outflag = 1;
   return;
