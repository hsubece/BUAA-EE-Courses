%load coefficient
load('iir_coef.mat');
a_coef=a;
c_coef=c;

%read audio
[x,Fs]=audioread('AudioSig.wav');

n=0:length(x)-1;
figure;
plot(n,x);
xlabel('n');
ylabel('Amptiutde');
title('x in time domain');
grid on;

%y
y=filter(c_coef,a_coef,x);

n=0:length(y)-1;
figure;
plot(y,n);
xlabel('n');
ylabel('Amptitude');
title('y in time domain');
grid on;

audiowrite('IIRFilteredAudio.wav',y,Fs);


