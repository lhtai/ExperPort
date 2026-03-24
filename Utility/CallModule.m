function CallModule(name,action)

% CALLMODULE(NAME,ACTION)

% eval([name '(' action ')']);



%	fcn = [name '(''' action ''');'];

%	evalc(fcn);

if isunix & ~strcmp(computer, 'MAC') & ~strcmp(computer, 'MACI') & ~strcmp(computer, 'GLNX86'),
    
    capitalize(sprintf('%s(''%s'');',name,action)),
    
    eval(capitalize(sprintf('%s(''%s'');',name,action)));
    
else
    name2=which(name);name3=name2(end-length(name)-1:end-2);
    eval(sprintf('%s(''%s'');',name3,action));
    
end;



function [str] = capitalize(str)

str = upper(str);

return;

