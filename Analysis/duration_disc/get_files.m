function [flist] = get_files(rat, varargin)
  
  % Returns the dates and file versions ("a","b", etc.,) for given rat for all dates in specified range
  % (inclusive on both ends)
  pairs = { 'fromdate', '000000' ; 'todate', '999999' }; 
  parse_knownargs(varargin, pairs);
  
ddir = filepath(rat, 'd');
data = dir(ddir);
flist = cell(0,0);

for f = 1:length(data)
   fname = data(f).name;
  if length(fname) > 3 & strcmp(fname(1:4), 'data')
    dt = fname(end-10:end-5);
    if (str2num(dt) >= str2num(fromdate)) & (str2num(dt) <= ...
                                             str2num(todate))
      flist{end+1,1} = [dt fname(end-4)];
    end; 
   end;
end;

flist = sort(flist);