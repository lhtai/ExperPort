function [m_left m_right m_bias m_clen] = rxn_time(rat, task, date)
  
  % STEP 1 - get dem pokes ---
  % I'm using the valid poke length per length (i.e. cin length from
  % basestate till wait_for_apoke or the end of the 'GO' chord)
  load_datafile(rat, task, date);
  
  evs = eval(['saved_history.' task '_LastTrialEvents;']);
  rts = eval(['saved_history.' task '_RealTimeStates;']);
  
  rts = rts(1:end-1);
  p = parse_trial(evs, rts);
 
  clen = zeros(rows(p),1);
  rxn_time = zeros(rows(p),1);
  ss = zeros(rows(p),1);
  for k = 1:rows(p)
    basestate = p{k}.wait_for_cpoke(end, 1);          
    lastgo_1 = p{k}.chord(end,1) + 0.03;
    lastgo_2 = p{k}.chord(end,2);
    wp1 = p{k}.wait_for_apoke(end,1);
    
    cond = {'in', 'after', basestate; 'in', 'before', wp1; ...
            'out', 'after', lastgo_1; ...
            'out', 'before', lastgo_2};
    
    cpokes = get_pokes_fancy(p{k}, 'center', cond, 'all');
    if rows(cpokes) < 1
      cpokes = get_pokes_fancy(p{k}, 'center', ...
           {'in', 'after', basestate; ...
            'in', 'before', wp1 ; ...
            'out', 'after', wp1}, ...
            'all');
    end;
    
    if rows(cpokes) > 1, 
      error(['There should only be one long valid poke ' ...
                          'per trial']);
    end;
      
    smallest_left = min(p{k}.left1(p{k}.left1(:,1) > cpokes(1,2),1));
    smallest_right = min(p{k}.right1(p{k}.right1(:,1) > cpokes(1,2),1));
    
    if isempty(smallest_left), smallest_side = smallest_right;
    elseif isempty(smallest_right), smallest_side = smallest_left;
    else
    smallest_side = min(smallest_left, smallest_right);
    end;
        
    rxn_time(k) = smallest_side - cpokes(1,2);
    ss(k) = smallest_side;
    clen(k) = cpokes(1,2) - cpokes(1,1);
  end;
  
  %%% STEP 2: Play with stat tools
  figure;
  subplot(1,2,1);
  hist(clen);
  subplot(1,2,2);
  
  sides = saved.SidesSection_side_list; sides = sides(1:k);
   rx_left = rxn_time(find(sides == 1)); 
   rx_right = rxn_time(find(sides == 0));
     m_left = mean(rx_left);
  m_right = mean(rx_right);
  l = sum(saved.RewardsSection_LeftRewards); 
  r= sum(saved.RewardsSection_RightRewards);
  m_bias = (l-r) / (l+r);
  m_clen = mean(clen);
  plot(find(sides==1), rx_left, '.b'); hold on;
  plot(find(sides==0), rx_right, '.r'); 
  plot(1:length(clen), clen, '.g');
  legend({'Left', 'Right'},'Location', 'NorthEast');
  
  fprintf(1,'Left total = %i, Right total = %i', ...
           sum(saved.RewardsSection_LeftRewards), ...
          sum(saved.RewardsSection_RightRewards));
  

  
  %m = mean(clen);
  %sk = clen - m;
 
  %fprintf(1, 'Expected value of clen is %1.2f\n', mean(clen));
  %fprintf(1, 'Expected value of clen-sq. is %1.2f\n', mean(clen .^2));
  %fprintf(1, 'Square exp. value of clen is %1.2f\n\n', mean(clen) .^2);
  %fprintf(1, 'Var(X) is %1.5f; calc is %1.5f\n\n', var(clen), mean(sk.^2));
  
  
  