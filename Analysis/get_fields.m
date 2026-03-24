function [] = get_fields(ratname, varargin)

global output_cell;


pairs = { ...
    'from', '000000'; ...
    'to' , '999999'; ...
    'datafields', {} ; ...
    'trim_first', 1; ...
    };
parse_knownargs(varargin,pairs);

field_fullnames = { ...
    'MinValidPokeDur', 'saved_history.VpdsSection_MinValidPokeDur', 'num' ; ...
    'MaxValidPokeDur', 'saved_history.VpdsSection_MaxValidPokeDur', 'num' ; ...
    'Min_2_GO', 'saved_history.ChordSection_Min_2_GO', 'num' ; ...
    'Max_2_GO', 'saved_history.ChordSection_Min_2_GO', 'num' ; ...
    'dur_short', 'saved.ChordSection_tone1_list', 'num' ; ...
    'dur_long', 'saved.ChordSection_tone2_list', 'array' ; ...
    'logdiff', 'saved_history.ChordSection_logdiff', 'num' ; ...
    'psych', 'saved_history.ChordSection_psych_on' , 'num' ; ...
    'vpd' ,  'saved.VpdsSection_vpds_list', 'num' ; ...
    'prechord', 'saved.ChordSection_prechord_list','num' ; ...
    'sides', 'saved.SidesSection_side_list','num'; ...
    'logflag', 'saved_history.ChordSection_vanilla_on', 'num' ; ...
    'pitch_short', 'saved.ChordSection_pitch1_list', 'num'; ...
    'pitch_long', 'saved.ChordSection_pitch2_list', 'num' ; ...
    'pitch_psych', 'saved_history.ChordSection_pitch_psych', 'num' ; ...
    'host_duration', 'saved.duration_discobj_hostname', 'str'; ...
    'host_pitch', 'saved.dual_discobj_hostname', 'str'; ...
    'events', '', 'array'; ...
    };

ratrow = rat_task_table({ratname});
task = ratrow{1,2};

dates = get_files(ratname, 'fromdate', from, 'todate', to);

start_idx = 1;
if trim_first > 0, start_idx = 2; end;

% return cell
% each row contains data for one field
% first column contains field name
% second column contains an array or cell with field values across days
% The first three rows are special
%   Row 1 always stores # trials per session
%   Row 2 always stores hit history
%   Row 3 always stores the dates for which data was retrieved
output_cell = {};
output_cell{1,1} = 'numtrials'; output_cell{1,2} = [];
output_cell{2,1} = 'hit_history'; output_cell{2,2} = [];
output_cell{3,1} = 'dates'; output_cell{3,2} = dates;


for d = 1:rows(dates)
    load_datafile(ratname, dates{d});
    tr = eval(['saved.' task '_n_done_trials']);
    if trim_first> 0,
        store_output('numtrials', tr-1);
    else
        store_output('numtrials', tr);
    end;

    hit_history = eval(['saved.' task '_hit_history']);
    store_output('hit_history',hit_history(start_idx:tr));

    for f = 1:length(datafields)
        idx = find(strcmpi(field_fullnames(:,1),datafields(f)));
        if isempty(idx), error(sprintf('%s does not exist!', datafields(f))); end;

        if strcmpi(datafields{f},'events')
            rts = eval(['saved_history.' task '_RealTimeStates']);
            evs = eval(['saved_history.' task '_LastTrialEvents']);
            if rows(rts) == rows(evs)+1, rts=rts(1:end-1);end;
            fval = parse_trial(evs, rts);
            fval=fval(start_idx:tr,:);
        else

            fval = eval(field_fullnames{idx,2});
            if iscell(fval) && strcmpi(field_fullnames{idx,3},'num'), fval = cell2mat(fval); end;

            if ~isstr(fval)
                if rows(fval) == 1 && cols(fval) > 1
                    fval = fval';
                end;
                fval = fval(start_idx:tr,:);
            end;
        end;
        store_output(datafields{f},fval);
    end;
end;

total_trials = output_cell{1,2}; total_trials = sum(total_trials);
fprintf(1,'Total # trials: %i\n', total_trials);
% now assign in caller namespace
for r = 1:rows(output_cell)
    if strcmpi(output_cell{r,1}, 'host_duration') || ...
            strcmpi(output_cell{r,1},'host_pitch') || ...
            strcmpi(output_cell{r,1},'dates')
        if (length(output_cell{r,2}) ~= length(dates))
            error('Data for %s does not match # sessions', output_cell{r,1});
        end;
    elseif r > 1 && (length(output_cell{r,2}) ~= total_trials),
        error('Data for %s does not match # trials', output_cell{r,1});
    end;
    assignin('caller', output_cell{r,1}, output_cell{r,2});
end;

% stores field value in appropriate place in output_cell
function [] = store_output(fname, fval)
global output_cell;
idx = find(strcmpi(output_cell(:,1),fname));
if isempty(idx)
    output_cell{rows(output_cell)+1,1} = fname;
    if isstr(fval),
        output_cell{rows(output_cell), 2} = {fval};
        return;
    end;
    output_cell{rows(output_cell),2} = [];
    idx = rows(output_cell);
end;

if ~iscell(fval) && rows(fval) > 1,
    fval = fval';
end;

if iscell(fval)% all cells should be rx1. Not 1xc cell matrices.
    if iscell(fval(1)) % a cell of cells
        tmp = output_cell{idx,2}; % get back an empty array or a cell array
        tmp = vertcat(tmp, fval); % append cell array to cell array, getting a cell array
        output_cell{idx,2} = tmp;
    else
        output_cell(idx,2) = vertcat(output_cell(idx,2),fval);
    end;
elseif isstr(fval)
    tmp = output_cell{idx,2};
    tmp{end+1,1} = fval;
    output_cell{idx,2} = tmp;
else    % is array
    output_cell{idx,2} = [output_cell{idx,2} fval];
end;

