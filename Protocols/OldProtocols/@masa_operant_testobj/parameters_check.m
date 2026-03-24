function [] = parameters_check(obj, action)

%SoloFunction('parameters_check', 'rw_args', {'ValveLeft', 'ValveRight', ...
%     'ValidPokeDuration', 'ValidAnswerDelay', 'ITImin', 'ITImax'});

   GetSoloFunctionArgs;

   switch action,
    case 'ValveLeft',
      if ValveLeft > 0.2, 
         ValveLeft.value = 0.2;
         warning('ValveLeft should be shorter than 0.2s!');
      end;
      if ValveLeft < 0.002, 
         ValveLeft.value = 0.002;
         warning('ValveLeft should be longer than 0.002s!');
      end;
      
    case 'ValveRight',
      if ValveRight > 0.2, 
         ValveRight.value = 0.2;
         warning('ValveRight should be shorter than 0.2s!');
      end;
      if ValveRight < 0.002, 
         ValveRight.value = 0.002;
         warning('ValveRight should be longer than 0.002s!');
      end;
      
    case 'ValidPokeDuration',
      if ValidPokeDuration < 0, 
         ValidPokeDuration.value = 0;
         warning('ValidPokeDuration should be positive or 0!');
      end; 
    case 'ValidAnswerDelay',
      if ValidAnswerDelay <= 0,
         ValidAnswerDelay.value = 0;
         warning('There is no timeout for answering. Is that OK?');
      end;
    case 'ITImin',
      if ITImin > ITImax
          ITImin.value=value(ITImax);
          warning('ITImin should be shorter than or equal to ITImax');  
      elseif ITImin <= 0
          ITImin.value = 0.001;
         warning('ITImin should be positive');
      end; 
    case 'ITImax',
      if ITImax < ITImin
          ITImax.value = value(ITImin);
         warning('ITImax should be longer than or equal to ITImin');
      elseif ITImax > 100
         ITImax.value = 100;
         warning('ITImax is too long!');
      end; 
  
    otherwise
      error('Huhnh??? unknown action');
   end; 