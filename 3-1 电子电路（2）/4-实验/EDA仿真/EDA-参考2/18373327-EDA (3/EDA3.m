t=0:0.001:0.6;
X=sin(2*pi*50*t)+sin(2*pi*120*t);
y=X+1.5*randn(1,length(t));
Y=fft(y,512);
P=Y .*conj(Y)/512;%≥À…œ∏¥π≤ÈÓ
f=1000*(0:255)/512;

figure
plot(t,y);
title(' ±”Ú')
xlabel('t');ylabel('y');
axis([0,0.6,0,10]);
figure

plot(f,P(1:256));
xlabel('f');ylabel('Y');
title('∆µ”Ú')
