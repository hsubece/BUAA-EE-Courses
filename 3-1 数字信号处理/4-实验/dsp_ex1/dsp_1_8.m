%h[n]
load('fir_coef.mat');
h_coef=h;

n=0:length(h)-1;
figure;
plot(n,h);
xlabel('n');
ylabel('Amptitude');
title('h[n] in time domain');
grid on;

%y_2 conv
[x,Fs]=audioread('AudioSig.wav');
y_2=conv(x,h);
m=length(y_2);
disp(num2str(m));
audiowrite('FIRFilteredAudio.wav',y_2,Fs);

n_2=0:length(y_2)-1;
figure;
plot(n_2,y_2);
xlabel('n');
ylabel('Amptitude');
title('y_2 in time domain');
grid on;

%y_3
y_3=filter(h,1,x);

n_3=0:length(y_3)-1;
figure;
plot(n_3,y_3);
xlabel('n');
ylabel('Amptitude');
title('y_3 in time domain');
grid on;

 p=length(y_3);
disp(num2str(p));

%comparasion


