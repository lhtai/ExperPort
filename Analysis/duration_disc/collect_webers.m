function [] = collect_webers()
  
  v_ghazni = psychometric_graphall('ghazni','duration_discobj','from', ...
                                   '060911','to','060918');
  v_timur = psychometric_graphall('timur_lang','duration_discobj','from', ...
                                   '060911','to','060918');
  v_babur = psychometric_graphall('Babur','duration_discobj','from', ...
                                  '061020','to','061030');
  v_akbar = psychometric_graphall('Akbar','duration_discobj','from', ...
                                  '061023','to','061026');
  
  mega_weber = [ v_ghazni(:,1) v_timur(:,1) v_babur(:,1) v_akbar(:,1)];
  
  figure;
  set(gcf,'Menubar','none','Toolbar','none');
  errorbar(1:4, mean(mega_weber), std(mega_weber), std(mega_weber));
  set(gca,'XTicks', 1:1:4);
  title('Discriminability measure shown on rat-by-rat basis');
