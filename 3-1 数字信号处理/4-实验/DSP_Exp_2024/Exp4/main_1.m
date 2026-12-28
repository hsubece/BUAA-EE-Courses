clear;
load("C:\Users\86134\Desktop\DSP\Exp4\实验四所需数据文件\实验四所需数据文件\SimSig1.mat");

N1=2048;
N2=512;
X_fft=fft(x,N1);

% 计算频率范围 [0, pi]
Fs = 30;  % 采样频率 30 Hz
f1 = (0:N1-1) * (Fs / N1);  % 计算频率范围
f2 = (0:N2-1) * (Fs / N2);

% 只取正频率部分 [0, pi]
half_N1 = floor(N1/2);  % 取N/2个频率点
f1 = f1(1:half_N1);  % 频率范围 [0, Fs/2]
half_N2 = floor(N2/2);  % 取N/2个频率点
f2 = f2(1:half_N2);  % 频率范围 [0, Fs/2]

% 计算幅度谱
magnitude_spectrum = abs(X_fft(1:half_N1));

% 绘制幅度谱图
figure;
plot(f1, magnitude_spectrum);
title('Magnitude Spectrum of X_{2048}^{rect2000}[k]');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

L=30;
w=hamming(L);
x_windowed=x(1:L);
x_windowed_hamming=x_windowed.*w;



X_windowed_fft512=fft(x_windowed,512);
magnitude_spectrum_windowed_512 = abs(X_windowed_fft512(1:half_N2));
% 绘制幅度谱图
figure;
plot(f2, magnitude_spectrum_windowed_512);
title('Magnitude Spectrum of X_{512}^{rectNmin}[k]');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;


X_windowed_fft2048=fft(x_windowed,2048);
magnitude_spectrum_windowed_2048 = abs(X_windowed_fft2048(1:half_N1));
% 绘制幅度谱图
figure;
plot(f1, magnitude_spectrum_windowed_2048);
title('Magnitude Spectrum of X_{2048}^{rectNmin}[k]');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

X_windowed_hamming_fft2048=fft(x_windowed_hamming,2048);
magnitude_spectrum_windowed_hamming_2048=abs(X_windowed_hamming_fft2048(1:half_N1));
figure;
plot(f1, magnitude_spectrum_windowed_hamming_2048);
title('Magnitude Spectrum of X_{2048}^{HammNmin}[k]');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

