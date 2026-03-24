function [] = sandbox2(b)
  
  x = b(1:50); y = x-5;
  figure;
  plot(1:50, x, '-b', 1:50, y, '-r');
  hold on;
  line([1 50], [mean(x) mean(x)], 'Color', 'r');
  line([1 50], [mean(y) mean(y)], 'Color','b');
  
  xv = x - mean(x); yv = y - mean(y);
  mxv = mean(xv .^2); myv = mean(yv .^2);
  covr = (xv' * yv)/length(x);
  
  corr = covr/sqrt(mxv * myv);
  