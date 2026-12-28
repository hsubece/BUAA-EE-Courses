t=0:0.01:1000;

X_05=cos(100*t+0.5*sin(10*t));
Y_05=abs(fft(X_05));

X_1=cos(100*t+1*sin(10*t));
Y_1=abs(fft(X_1));

X_3=cos(100*t+3*sin(10*t));
Y_3=abs(fft(X_3));

X_5=cos(100*t+5*sin(10*t));
Y_5=abs(fft(X_5));

figure(1)
plot(Y_05);
title('mF=0.5');

figure(2)
plot(Y_1);
title('mF=1.0');

figure(3)
plot(Y_3);
title('mF=3.0');

figure(4)
plot(Y_5);
title('mF=5.0');