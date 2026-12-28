%% 1_卷积程序开发
%{
实验要求：  
1、智能音响抑制房间混响：卷积模型  y(n)=x(n)\*h(n)+v(n)，h(n) 为房间冲激响应，程序生成语音与h(n) 卷积得到混响语音，通过设计逆滤波器对含混响语音做反卷积；
2、变声实验：基带信号与载波频谱搬移等价于时域卷积，程序生成语音，搬移后听声，然后原语音与搬移后语音混合形成混响；
3：匹配滤波器设计（时域）：通信、导航、雷达都有匹配滤波，匹配滤波器 h(t)=s\*(-t)；
作者：2系实验课改小组
日期：2025-08-09
%}

clear; clc; close all;

%% ======================== 实验1：智能音响抑制房间混响 ========================
% 工程背景：室内声学中，混响由声波在墙壁多次反射形成，可用房间冲激响应(RIR)建模。
% 目标：设计逆滤波器抑制混响，提升语音清晰度。
fs = 16000; % 采样率16kHz

% 1.1 生成测试语音
t = (0:fs*1) / fs; % 1秒时长
x = sin(2*pi*500*t) .* exp(-2*t); % 衰减正弦波模拟语音片段

% 1.2 模拟房间冲激响应(RIR)
rir_len = round(0.9 * fs); % 700ms混响
h = zeros(1, rir_len);
h(1) = 1; % 直达声
for i = 2:100:rir_len
    h(i) = 0.7 * rand() * exp(-15*i/fs); % 指数衰减的反射声
end
h = h / norm(h); % 归一化
figure; plot((0:length(h)-1)/fs, h);
title('房间冲激响应(RIR)'); xlabel('时间(s)'); grid on;

% 1.3 生成混响语音 (卷积模型 y = x * h + v)
y_conv = conv(x, h); % 卷积结果长度 = len(x)+len(h)-1
v = 0.01 * randn(1, length(y_conv)); % 生成与混响语音相同长度的噪声
y = y_conv+ v; % 取卷积结果前段与噪声相加

% 1.4 设计逆滤波器 (频域除法)
N = 2^nextpow2(length(x) + length(h) - 1); % 优化FFT长度
X = fft(x, N);
H = fft(h, N);
H_inv = 1 ./ (H + eps); % 加eps避免除零错误
H_inv(abs(H) < 0.1) = 0; % 避免噪声放大

% 1.5 反卷积处理
Y = fft(y, N);
X_est = Y .* H_inv; % 频域反卷积
x_est = real(ifft(X_est)); % 时域重建
x_est = x_est(1:length(x)); % 截断到原始长度
x_est = x_est / max(abs(x_est)); % 归一化

% 1.6 结果可视化
% 可以看出混响语音和原始语音有明显区别，进行逆滤波去混响后基本恢复了原始语音信号（保留加性噪声）
figure;
subplot(3,1,1); plot(x); title('原始语音');
subplot(3,1,2); plot(y); title('混响语音');
subplot(3,1,3); plot(x_est); title('去混响语音');
% 可以看到混响信号频谱展宽，出现波纹；而原始和去混响频谱则是比较干净的尖锐曲线
figure;
subplot(3,1,1); plot(abs(X)); title('原始频谱');xlim([850 1200]);
subplot(3,1,2); plot(abs(Y)); title('混响频谱');xlim([850 1200]);
subplot(3,1,3); plot(abs(X_est)); title('去混响频谱');xlim([850 1200]);

% 1.7 播放音频
fprintf('========== 实验1：智能音响抑制房间混响 ==========\n');
disp('播放原始音频...');
sound(x, fs); pause(2);
disp('播放混响音频...');
sound(y, fs); pause(2);
disp('播放去混响音频...');
sound(x_est, fs);pause(3);

%% ======================== 实验2：变声实验 ========================
% 工程背景：通过卷积实现频谱搬移，模拟声音频移效果（如"机器人音"）
% 原理：时域卷积等价于频域乘法，载波信号实现频谱搬移
clear; clc;
fs = 16000;

% 2.1 生成基带语音
[x, fs] = audioread('exp1_2_sample.wav'); % 读取语音文件
x = resample(x, fs, 16000); % 重采样到16kHz

% 2.2 生成载波信号 (400Hz搬移)
% 相当于在做DSB调制
t = (0:length(x)-1)/fs;
carrier = cos(2*pi*400*t'); % 载波信号

% 2.3 频谱搬移 (时域乘法实现)
% 时域乘法相当于频域卷积
y = x .* carrier;
y = y(1:length(x)); % 保持长度
y = y / max(abs(y)); % 归一化

% 2.4 混合原始与变声音频（模拟混响效果）
mix = 1.5*x + 0.2*y; % 线性混合

% 2.5 结果可视化
% 绘制时域波形
figure;
subplot(3,1,1);plot(t, x);
title('原始信号时域波形');xlabel('时间 (s)');ylabel('幅度');
subplot(3,1,2);plot(t, y);
title('变声信号时域波形');xlabel('时间 (s)');ylabel('幅度');
subplot(3,1,3);plot(t, mix);
title('混合信号时域波形');xlabel('时间 (s)');ylabel('幅度');

% 绘制频谱图
N = length(x); % 信号长度
f = (0:N-1)*(fs/N); % 频率轴
X = fft(x); X_mag = abs(X(1:floor(N/2)))/N;% 计算FFT，取单边频谱
Y = fft(y); Y_mag = abs(Y(1:floor(N/2)))/N;
M = fft(mix); M_mag = abs(M(1:floor(N/2)))/N;
f_onesided = f(1:floor(N/2));
figure;
% 原始信号频谱
subplot(3,1,1);semilogy(f_onesided, X_mag);
title('原始信号频谱');xlabel('频率 (Hz)');ylabel('幅度');
xlim([0, 2000]); grid on;
% 变声信号频谱
% 可见峰值频率搬移到400Hz
subplot(3,1,2);semilogy(f_onesided, Y_mag);
title('变声信号频谱 (400Hz搬移)');xlabel('频率 (Hz)');ylabel('幅度');
xlim([0, 2000]);grid on;

% 混合信号频谱
% 频谱是原始和变声频谱的线性叠加
subplot(3,1,3);semilogy(f_onesided, M_mag);
title('混合信号频谱');xlabel('频率 (Hz)');ylabel('幅度');
xlim([0, 2000]);grid on;

% 2.6 播放音频
fprintf('========== 实验2：变声实验 ==========\n');
disp('播放原始音频...');
sound(x, fs);pause(2);
disp('播放变声音频...');% 可以听到“机器人音”
sound(y, fs);pause(2);
disp('播放混合音频...');% 有混响效果
sound(mix, fs);pause(2);

%% ======================== 实验3：匹配滤波器设计 ========================
% 工程背景：雷达/通信中，接收机匹配滤波用于最大化信噪比SNR，有效抑制噪声，提升系统的可靠性（通信原理课程会学到）
% 原理：h(t)=s*(-t)，输出信号的自相关函数在t=0处出现峰值
clear; clc;
fs = 1000; % 采样率1kHz

% 3.1 生成线性调频信号（雷达常用波形）
t = 0:1/fs:1;
s = chirp(t, 0, 1, 100); % 0-100Hz线性调频信号
N = length(s);
figure; 
subplot(2,1,1); plot(t, s);
title('发射信号: LFM Chirp'); grid on;
xlabel('时间 (s)'); ylabel('幅度');
S = fft(s); % 发射信号的频谱
f = (-N/2:N/2-1)*(fs/N); % 频率轴
subplot(2,1,2); 
plot(f, fftshift(abs(S)));
title('发射信号频谱'); grid on;
xlabel('频率 (Hz)'); ylabel('幅度');

% 3.2 构建匹配滤波器
h = conj(fliplr(s)); % h(t)=s*(-t)

% 3.3 模拟接收信号（含噪声和多径）
rx_signal = [zeros(1,100), s, zeros(1,50)]; % 加入延迟
rx_noise = 0.3 * randn(size(rx_signal)); % 高斯白噪声
rx = rx_signal + rx_noise; % 含噪接收信号

% 3.4 匹配滤波处理
% 相当于让信号通过匹配滤波器，由于匹配滤波器与信号匹配，会在信号出现的位置输出一个相关峰。
output = conv(rx, h, 'same');% 卷积运算，在数学上表现为自相关运算

% 3.5 结果可视化
figure;
subplot(3,1,1); plot(rx_signal); title('无噪接收信号');
subplot(3,1,2); plot(rx); title('含噪接收信号');
subplot(3,1,3); plot(output);
title('匹配滤波器输出'); xlabel('样点');
hold on;
[~, idx] = max(abs(output)); % 检测峰值
plot(idx, output(idx), 'ro', 'MarkerSize', 10);
legend('输出信号','峰值位置');