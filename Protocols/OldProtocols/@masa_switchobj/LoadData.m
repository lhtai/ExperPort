function [] = LoadData(obj);

    GetSoloFunctionArgs;
    
    load_soloparamvalues(RatName);
    
    CurrentTrialPokesSubsection(obj, 'redraw');
    ChordSection(obj,        'make_upload');
    ChordSection(obj,        'make_upload_othersounds');
    DisplaySection(obj,      'change');
    DisplaySection(obj,      'redraw_results');
