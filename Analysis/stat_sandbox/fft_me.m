function [] = fft_me(x,varargin)
% Fast fourier transforms any signal provided.
% Shows signal and fourier transformation

pairs = { ...
    'issound', 0 ; ...
    'SRate', 50e6/1024 ; ...
    'min_sound', 0.2 * 1000 ;...
    'max_sound', 10 * 1000 ; ...
    };
parse_knownargs(varargin, pairs);

y = fft(x);


figure;
subplot(2,1,1);
plot(1:length(x), x, '.b', 1:length(x), x, '-b');
ylabel('Function x');
xlabel('the other axis');

title('The function x');

subplot(2,1,2);

xlbl = 0:length(y)-1;

 y2 = y(2:end);
xlbl = xlbl(2:end); 

if isreal(x),
   if mod(x,2) < 1 % even numbers
       y2 = y2(1:length(x)/2);
       xlbl = xlbl(1:length(x)/2);
   else
       y2 = y2(1:(length(x)/2)-1);
       xlbl = xlbl(1:(length(x)/2)-1);
   end;
end;
if issound > 0
    y2 = y2(min_sound:max_sound);
    xlbl = xlbl(min_sound:max_sound);
end;
   
% y2=y;
bar(abs(y2));
if issound > 0, 
    set(gca,'XScale','log','XTick',min(xlbl):1000:max(xlbl),'XLim',[min(xlbl) max(xlbl)]); 
end;
ylabel('Fourier coeffs');
title('Fourier coefficients');
xlabel('Modulus of Fourier coeffs');

%set(gca,'XTick',1:round((1/4)*length(y2)):length(y2));

y3 = y(2:round(SRate));
[min2max idx_min2max] = sort(y3);
max2min = min2max(end:-1:1); 
idx_max2min = idx_min2max(end:-1:1);

topn =10;
fprintf(1,'Top %i frequencies:\n',topn);
fprintf(1,'\t%3.0f\n', idx_max2min(1:topn));
