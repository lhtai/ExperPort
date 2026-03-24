function [] = LoadSettings(obj);

    GetSoloFunctionArgs;
    
    load_solouiparamvalues(RatName);
    
    VpdsSection(obj, 'change');
    