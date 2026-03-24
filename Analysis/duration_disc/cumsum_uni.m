function [cdf] = cumsum_uni(distr_x, distr_pdf, point)
  
  % given a discrete pdf, simply add
  idx = find(abs(distr_x-point) < 0.001);
  if point > max(distr_x), cdf = 1;
  else cdf = sum(distr_pdf(1:idx));
    end;