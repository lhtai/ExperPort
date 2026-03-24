function [] = LoadSettings(obj);

    GetSoloFunctionArgs;
    
    load_solouiparamvalues(RatName);
    
    StageSection(obj, 'change');
    DelaySection(obj, 'check_changeflag');
    ScheduleSection(obj, 'check_changeflag');
    DisplaySection(obj, 'check_changeflag');
    ChordSection(obj, 'make_upload');
    ChordSection(obj, 'make_upload_othersounds');
    make_and_upload_state_matrix(obj, 'reinit');
    