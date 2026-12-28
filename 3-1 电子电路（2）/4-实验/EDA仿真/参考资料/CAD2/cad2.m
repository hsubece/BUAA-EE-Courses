clear all;  
close all;  
  
t = 0:0.001:0.6;  
x = sin(2*pi*50*t) + sin(2*pi*120*t);  
y = x + 1.5 * randn(1, length(t));  % 使用 randn 生成正态分布的随机噪声  
Y = fft(y, 512);  
P = Y .* conj(Y) / 512;  
f = 1000 * (0:255) / 512;  
figure;
subplot(3,1,1);
plot(t,x);
xlabel('Time (s)');
ylabel('Amplitude');
title('Time Domain Signal');
subplot(3,1,2);
plot(t,y);
xlabel('Time (s)');  
ylabel('Amplitude');  
title('Time Domain Signal with Noise');  
grid on;
subplot(3,1,3);
plot(f, P(1:256));  
xlabel('Frequency (Hz)');  
ylabel('Power');  
title('Power Spectrum of Signal with Noise');
grid on;
