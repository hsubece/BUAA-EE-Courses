clear;
x=audioread("C:\Users\86134\Desktop\DSP\Exp4\实验四所需数据文件\实验四所需数据文件\AudioSig.wav");
N = length(x);  % FFT点数
Fs=22050;

X = fft(x, N);  % 计算FFT
X_mag = abs(X);  % 取幅度谱
f = (0:N-1) * (Fs / N);  % 计算对应的频率


figure;
plot(f(1:N/2), X_mag(1:N/2))% 绘制频谱图，显示前半部分频谱
title('Magnitude Spectrum of AudioSignal');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

