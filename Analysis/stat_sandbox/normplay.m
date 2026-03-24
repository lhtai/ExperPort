function []  = normplay()

n= 2000;
r = randn(1,n);



figure; 
subplot(2,1,1);
hist(r);

title('Normal');
subplot(2,1,2);

logn = exp(r);
title('Log normal');
hist(logn);