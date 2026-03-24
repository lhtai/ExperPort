function SavePos(user,module)
global exper

    h = findobj('type','figure','tag',module,'parent',0);
    if isempty(h)
        h = findobj('type','figure','tag',lower(module),'parent',0);
    end
    pos = get(h,'position');
    prefstr = sprintf('%s_pos',lower(module));
    setpref(user,prefstr,pos);
    
    
    