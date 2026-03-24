function [] = close(obj)

GetSoloFunctionArgs;

ParamsSection(obj, 'delete');
% ChoiceSection(obj, 'delete');
% ChoiceSection(obj, 'delete2');
ChordSection(obj, 'delete');
CurrentTrialPokesSubsection(obj, 'delete');
DisplaySection(obj, 'delete');
DelaySection(obj, 'delete');
ScheduleSection(obj, 'delete');
StageSection(obj, 'delete');
TrialEvents(obj, 'delete');
delete(value(myfig));

