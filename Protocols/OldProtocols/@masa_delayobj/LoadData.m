function [] = LoadData(obj);

    GetSoloFunctionArgs;
    
    load_soloparamvalues(RatName);
    
    ChordSection(obj,      'make_upload');
    ChordSection(obj,      'make_upload_othersounds');
    PokeDuration(obj,      'update');
    
