function cvsup(sd)
% cvsup(direc)
% runs 'cvs up -d' in the directory specified by 'direc'.
% if no arguments are passed in then it runs cvs up in the currect
% directory.

if nargin==0
    sd='.'
end


olddir=cd;

try

    cd(sd);

    [croot] = Settings('get','CVS','CVSROOT_STRING');
    if isnan(croot)
        system(['cvs up -d']);
    else
        system(['cvs -d ' croot ' up -d -P']);
    end
catch
    display(lasterr)
end

cd(olddir);

