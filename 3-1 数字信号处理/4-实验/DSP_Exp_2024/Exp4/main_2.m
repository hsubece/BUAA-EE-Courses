clear;
load("C:\Users\86134\Desktop\DSP\Exp4\实验四所需数据文件\实验四所需数据文件\SimSig2.mat");

% 加载数据文件

% 参数设置
N1 = 128;  % FFT点数1
N2 = 1024; % FFT点数2
L = 512;   % 窗口长度
Fs = 60;   % 采样频率

% 时间向量
n = 0:length(x)-1;
t = n / Fs;

% 矩形窗（长度为128）
rect_window = ones(1, L);  % 矩形窗

% 生成Blackman窗（长度为512）
blackman_window = blackman(L);

% 截断信号并与Blackman窗相乘
x_truncated = x(1:L) .* blackman_window;

% 截断信号
%x_truncated = x(1:L) .* rect_window;

% 计算FFT（128点）
X128 = fft(x_truncated, N1);
f1 = (0:N1-1) * (Fs / N1);  % 频率向量（128点）

% 计算FFT（1024点）
X1024 = fft(x_truncated, N2);
f2 = (0:N2-1) * (Fs / N2);  % 频率向量（1024点）

% 计算幅度谱
mag_X128 = abs(X128);
mag_X1024 = abs(X1024);

% % 对数幅度谱
% log_mag_X128 = 20*log10(mag_X128);
% log_mag_X1024 = 20*log10(mag_X1024);

% 绘制幅度谱
figure;

% subplot(2, 1, 1);
% plot(f1, mag_X128);
% title('Magnitude Spectrum of X128');
% xlabel('Frequency (Hz)');
% ylabel('Magnitude');
% %xlim([0 30]);

% subplot(2, 1, 2);
plot(f2, mag_X1024);
title('Magnitude Spectrum of X1024');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
%xlim([0 30]);
