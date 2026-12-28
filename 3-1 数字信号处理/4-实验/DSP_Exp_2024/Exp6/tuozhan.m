% 1. 加载语音信号
[AudioSig, fs] = audioread('AudioSig.wav');  % 读取.wav语音文件
AudioSig = AudioSig(:, 1);  % 如果是立体声，选择单声道

% 2. 设计滤波器
% -- 直接I型IIR滤波器 (双精度浮点数)
[b, a] = butter(4, 0.1, 'low');  % 4阶低通滤波器，截止频率为采样频率的10%

% -- 级联结构IIR滤波器 (双精度浮点数)
[b1, a1] = butter(2, 0.1, 'low');  % 2阶低通滤波器
[b2, a2] = butter(2, 0.1, 'low');  % 另一个2阶低通滤波器

% -- FIR滤波器 (双精度浮点数)
N = 40;  % FIR滤波器的阶数
h = fir1(N, 0.1);  % 使用Hamming窗设计低通FIR滤波器

% 3. 定点数滤波器实现（8位定点数）
% 量化系数为8位定点数
b_fixed = round(b * 128);  % 8位定点数量化，乘以128，模拟8-bit精度
a_fixed = round(a * 128);  % 同上

b1_fixed = round(b1 * 128);
a1_fixed = round(a1 * 128);

b2_fixed = round(b2 * 128);
a2_fixed = round(a2 * 128);

h_fixed = round(h * 128);  % FIR滤波器系数量化

% 4. 使用FFT分析滤波前后的频谱
N_fft = 1024;
f = linspace(0, fs/2, N_fft/2+1);

% 计算滤波前频谱
X = fft(AudioSig, N_fft);
X = X(1:N_fft/2+1);
figure;
subplot(2, 1, 1);
plot(f, abs(X));
title('Original Signal Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

% 5. 滤波处理（浮点数和定点数）
% -- 直接I型IIR滤波器（浮点数）
AudioSig_iir_direct_float = filter(b, a, AudioSig);

% -- 级联IIR滤波器（浮点数）
AudioSig_iir_cascade_float = filter(b1, a1, AudioSig);
AudioSig_iir_cascade_float = filter(b2, a2, AudioSig_iir_cascade_float);

% -- FIR滤波器（浮点数）
AudioSig_fir_float = filter(h, 1, AudioSig);

% -- 定点数IIR滤波器（8-bit）
AudioSig_iir_direct_fixed = filter(b_fixed, a_fixed, AudioSig);
AudioSig_iir_cascade_fixed = filter(b1_fixed, a1_fixed, AudioSig);
AudioSig_iir_cascade_fixed = filter(b2_fixed, a2_fixed, AudioSig_iir_cascade_fixed);

% -- 定点数FIR滤波器（8-bit）
AudioSig_fir_fixed = filter(h_fixed, 1, AudioSig);

% 6. 使用FFT分析滤波后的频谱
% 计算滤波后的频谱
X_iir_direct_float = fft(AudioSig_iir_direct_float, N_fft);
X_iir_direct_float = X_iir_direct_float(1:N_fft/2+1);

X_iir_cascade_float = fft(AudioSig_iir_cascade_float, N_fft);
X_iir_cascade_float = X_iir_cascade_float(1:N_fft/2+1);

X_fir_float = fft(AudioSig_fir_float, N_fft);
X_fir_float = X_fir_float(1:N_fft/2+1);

X_iir_direct_fixed = fft(AudioSig_iir_direct_fixed, N_fft);
X_iir_direct_fixed = X_iir_direct_fixed(1:N_fft/2+1);

X_iir_cascade_fixed = fft(AudioSig_iir_cascade_fixed, N_fft);
X_iir_cascade_fixed = X_iir_cascade_fixed(1:N_fft/2+1);

X_fir_fixed = fft(AudioSig_fir_fixed, N_fft);
X_fir_fixed = X_fir_fixed(1:N_fft/2+1);

% 绘制滤波后频谱图
subplot(2, 1, 2);
plot(f, abs(X_iir_direct_float), 'b', 'DisplayName', 'IIR Direct (float)');
hold on;
plot(f, abs(X_iir_cascade_float), 'r', 'DisplayName', 'IIR Cascade (float)');
plot(f, abs(X_fir_float), 'g', 'DisplayName', 'FIR (float)');
plot(f, abs(X_iir_direct_fixed), 'b--', 'DisplayName', 'IIR Direct (fixed)');
plot(f, abs(X_iir_cascade_fixed), 'r--', 'DisplayName', 'IIR Cascade (fixed)');
plot(f, abs(X_fir_fixed), 'g--', 'DisplayName', 'FIR (fixed)');
title('Filtered Signal Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
legend('show');

% 7. 播放滤波前后语音信号
disp('播放原始语音信号...');
sound(AudioSig, fs);
pause(length(AudioSig) / fs + 1);

disp('播放IIR Direct滤波后的语音信号...');
sound(AudioSig_iir_direct_float, fs);
pause(length(AudioSig_iir_direct_float) / fs + 1);

disp('播放IIR Cascade滤波后的语音信号...');
sound(AudioSig_iir_cascade_float, fs);
pause(length(AudioSig_iir_cascade_float) / fs + 1);

disp('播放FIR滤波后的语音信号...');
sound(AudioSig_fir_float, fs);
pause(length(AudioSig_fir_float) / fs + 1);

disp('播放定点IIR Direct滤波后的语音信号...');
sound(AudioSig_iir_direct_fixed, fs);
pause(length(AudioSig_iir_direct_fixed) / fs + 1);

disp('播放定点IIR Cascade滤波后的语音信号...');
sound(AudioSig_iir_cascade_fixed, fs);
pause(length(AudioSig_iir_cascade_fixed) / fs + 1);

disp('播放定点FIR滤波后的语音信号...');
sound(AudioSig_fir_fixed, fs);

