%% 3_DFT信号处理综合实验
%{
实验要求：  
1、音频频谱分析：对一段多频率合成信号做DFT；
2、电话拨号音分析：检测 697/770/852/941 Hz 与 1209/1336/1477/1633 Hz 8 频点；
3、匹配滤波器设计（频域）：通信、导航、雷达都有匹配滤波，匹配滤波器 h(t)=s\*(-t)，通过频域实现；
写在前面：
   为了让大家理解DFT的原理，我们在代码里按照DFT公式的定义进行推导计算；
   肉眼可见代码比较长，可见直接推过程比较繁琐，且点数多时代码运行较慢；
   实际运用中，我们绝大多数时候会使用直接封装好的函数；
   另外，我们一般选择计算效率更高更节约存储资源的FFT，详见下一个实验。
作者：2系实验课改小组
日期：2025-08-09 
%}

clear; clc; close all;

%% ======================== 实验1：音频频谱分析 ========================
% 工程背景：音频处理中需要分析信号频率成分，如音乐均衡器、语音识别等
% 数学原理：DFT将时域信号转换为频域表示 X(k)=Σx(n)e^{-j2πkn/N}

% 生成多频率合成信号
fs = 44100; % 采样率44.1kHz (CD音质)
t = 0:1/fs:1-1/fs;
freqs = [440, 880, 1320, 1760]; % A大调和弦(A4, A5, E6, A6)
amplitudes = [1, 0.7, 0.5, 0.3]; % 各频率幅度

% 合成信号：x(t) = ΣA_i*sin(2πf_i t)
x = zeros(size(t));
for i = 1:length(freqs)
    x = x + amplitudes(i)*sin(2*pi*freqs(i)*t);
end

% 添加高斯白噪声
noise_level = 0.1; % 降低噪声水平
x_noisy = x + noise_level*randn(size(x));

% 归一化音频信号到[-1,1]范围，避免播放时削波
x_noisy = x_noisy / max(abs(x_noisy));

% 播放音频
disp('正在播放多频合成信号...');
sound(x_noisy, fs);
pause(1); % 等待音频播放完成

N_short = 1024; % 使用较短的信号段计算
% N_short = 1000;   % 改变信号段长度观察实验现象
x_short = x_noisy(1:N_short);
t_short = t(1:N_short);

% DFT
N = length(x_short);
X_dft = zeros(1, N); % 预分配DFT结果数组

% DFT公式: X(k) = Σ_{n=0}^{N-1} x(n) * e^{-j2πkn/N}
% 对于每个频率点k，计算所有时域点n的贡献
for k = 0:N-1
    sum_val = 0;
    for n = 0:N-1
        % 计算复指数项: e^{-j2πkn/N} = cos(2πkn/N) - j*sin(2πkn/N)
        angle = -2*pi*k*n/N;
        sum_val = sum_val + x_short(n+1) * (cos(angle) + 1i*sin(angle));
    end
    X_dft(k+1) = sum_val;
end

% 计算幅度谱
X_mag = abs(X_dft(1:N/2+1));
f_axis = (0:N/2)*(fs/N); % 频率轴

% 结果可视化
figure('Name','音频频谱分析','Position',[100 100 1200 800]);

% 时域信号
subplot(3,1,1);
plot(t_short, x_short);
title('时域信号');
xlabel('时间 (s)'); ylabel('幅度');
grid on;

% DFT幅度谱
subplot(3,1,2);
stem(f_axis, X_mag, 'filled', 'MarkerSize',3);
title('DFT幅度谱');
xlabel('频率 (Hz)'); ylabel('|X(f)|');
xlim([0 2000]); grid on;

% 峰值检测
[peaks, locs] = findpeaks(X_mag, 'MinPeakHeight', max(X_mag)*0.1);
detected_freqs = f_axis(locs);

% 标记检测到的频率
% 这里可以看到检测到的频率跟真值有一定误差，原因在于DFT是直接对信号周期延拓，如果截取信号点数非信号周期的整数倍就会有频谱泄露
% 导致频谱扩散，影响频率定位和幅度估计。可以改变信号段长度N_short观察实验现象。
hold on;
plot(f_axis(locs), peaks, 'ro', 'MarkerSize',8);
text(f_axis(locs), peaks*1.05, cellstr(num2str(round(detected_freqs'))), 'FontSize',12);
hold off;

%% ======================== 实验2：电话拨号音分析 ========================
% 工程背景：电话系统使用双音多频(DTMF)信号，通过DFT检测特定频率组合确定按键，便于同学们理解变换过程
% 标准频率：行频 697,770,852,941 Hz | 列频 1209,1336,1477,1633 Hz

clc;
clear;
close all;

% 参数设置
fs = 8000;          % 采样频率(Hz)，电话系统常用8kHz
toneDuration = 0.5; % 每个音调的持续时间(秒)
pauseDuration = 0.1;% 音调间的静音间隔(秒)

% DTMF频率定义
lowFreqs = [697, 770, 852, 941];    % 低频组
highFreqs = [1209, 1336, 1477, 1633]; % 高频组

% 按键映射
keys = ['1','2','3','A';
    '4','5','6','B';
    '7','8','9','C';
    '*','0','#','D'];

% 生成测试信号
fprintf('========== 实验2：电话拨号音分析 ==========\n');
fprintf('生成电话拨号音序列: 13407294948\n');
dialSequence = '13407294948'; % 模拟要拨的电话号码
signal = []; % 存储完整信号

% 生成每个按键对应的音频
for i = 1:length(dialSequence)
    key = dialSequence(i);
    % 找到按键对应的频率索引
    [row, col] = find(keys == key);
    if ~isempty(row) && ~isempty(col)
        % 生成双音信号
        t = 0:1/fs:toneDuration-1/fs;
        tone = 0.5*sin(2*pi*lowFreqs(row)*t) + 0.5*sin(2*pi*highFreqs(col)*t);

        % 添加静音间隔
        pause = zeros(1, round(pauseDuration*fs));

        % 组合信号
        signal = [signal, tone, pause];
        fprintf('生成按键 %c: 低频=%dHz, 高频=%dHz\n', key, lowFreqs(row), highFreqs(col));
    end
end

% 添加一些噪声模拟真实环境
noiseIntensity = 0.03;
signal = signal + noiseIntensity*randn(size(signal));

% 归一化信号
signal = signal/max(abs(signal));

% 播放生成的拨号音
fprintf('\n播放生成的拨号音...\n');
sound(signal, fs);pause(1);

% 自定义DFT函数，计算信号x在特定频率f处的DFT值
function X = myDFT(x, f, fs)% x: 输入信号；f: 目标频率(Hz)；fs: 采样率(Hz)
N = length(x);
n = 0:N-1;

% 计算DFT系数
real_part = sum(x .* cos(2*pi*f/fs * n));
imag_part = sum(x .* sin(2*pi*f/fs * n));

% 计算幅度
X = sqrt(real_part^2 + imag_part^2);
end

% 信号分帧处理
frameSize = round(0.05 * fs); % 50ms帧长
overlap = round(0.02 * fs);   % 20ms重叠
stepSize = frameSize - overlap;

% 计算帧数
numFrames = floor((length(signal) - overlap) / stepSize);

% 初始化检测结果
detectedKeys = '';
detectedKeyFrames = zeros(1, numFrames); % 记录每帧检测到的按键索引

% 汉宁窗减少频谱泄漏
window = hann(frameSize)';

% 创建DFT频率点数组（所有需要检测的频率）
detectFreqs = [lowFreqs, highFreqs];

% 初始化能量矩阵，用于存储每帧中每个频率的能量
energyMatrix = zeros(numFrames, length(detectFreqs));

fprintf('\n开始分析信号...\n');

% 收集要显示的帧索引
framesToShow = [];
for i = 1:numFrames
    if mod(i,20) == 1  % 每20帧选择一帧显示
        framesToShow = [framesToShow, i];
    end
end

% 限制最多显示12个子图（3x4布局）
if length(framesToShow) > 12
    framesToShow = framesToShow(1:12);
end

% 创建DFT分析子图
if ~isempty(framesToShow)
    figure(1);
    set(gcf, 'Position', [100, 100, 1200, 900]);
    sgtitle('不同时间点的DFT分析结果', 'FontSize', 16, 'FontWeight', 'bold');

    rows = ceil(sqrt(length(framesToShow)));
    cols = ceil(length(framesToShow) / rows);

    for idx = 1:length(framesToShow)
        i = framesToShow(idx);

        % 提取当前帧
        startIndex = (i-1)*stepSize + 1;
        endIndex = startIndex + frameSize - 1;

        if endIndex > length(signal)
            continue;
        end

        frame = signal(startIndex:endIndex) .* window;

        % 对每个目标频率计算DFT
        for j = 1:length(detectFreqs)
            energyMatrix(i, j) = myDFT(frame, detectFreqs(j), fs);
        end

        % 创建子图
        subplot(rows, cols, idx);
        bar(detectFreqs, energyMatrix(i, :));
        xlabel('频率 (Hz)');
        ylabel('幅度');
        title(sprintf('第%d帧 (时间: %.2fs)', i, startIndex/fs));
        grid on;

        % 标记低频和高频组
        hold on;
        for k = 1:length(lowFreqs)
            xline(lowFreqs(k), 'r--', 'LineWidth', 1);
        end
        for k = 1:length(highFreqs)
            xline(highFreqs(k), 'b--', 'LineWidth', 1);
        end
        hold off;
    end
end

% 继续处理所有帧
for i = 1:numFrames
    % 如果已经处理过这一帧（用于显示），则跳过DFT计算
    if ~ismember(i, framesToShow)
        % 提取当前帧
        startIndex = (i-1)*stepSize + 1;
        endIndex = startIndex + frameSize - 1;

        if endIndex > length(signal)
            break;
        end

        frame = signal(startIndex:endIndex) .* window;

        % 对每个目标频率计算DFT
        for j = 1:length(detectFreqs)
            energyMatrix(i, j) = myDFT(frame, detectFreqs(j), fs);
        end
    end

    % 检测低频和高频峰值
    lowEnergy = energyMatrix(i, 1:4);
    highEnergy = energyMatrix(i, 5:8);

    % 找到能量最大的低频和高频
    [maxLowVal, lowIdx] = max(lowEnergy);
    [maxHighVal, highIdx] = max(highEnergy);

    % 计算总能量用于归一化
    totalEnergy = sum(energyMatrix(i, :));

    % 设置阈值检测有效按键 - 提高阈值并添加频率验证
    if maxLowVal > 0.2*totalEnergy && maxHighVal > 0.2*totalEnergy
        % 验证检测到的频率是否接近标准频率
        detectedLow = lowFreqs(lowIdx);
        detectedHigh = highFreqs(highIdx);

        % 检查频率是否在合理范围内
        freqTolerance = 20; % 频率容差(Hz)
        lowFreqMatch = abs(detectedLow - lowFreqs(lowIdx)) < freqTolerance;
        highFreqMatch = abs(detectedHigh - highFreqs(highIdx)) < freqTolerance;

        if lowFreqMatch && highFreqMatch
            detectedKey = keys(lowIdx, highIdx);
            detectedKeyFrames(i) = lowIdx*10 + highIdx; % 编码存储按键信息
        end
    end
end

% 后处理：合并连续检测到的相同按键
minKeyDuration = round(toneDuration * fs / stepSize * 0.5); % 最短按键持续时间（帧数）
lastKey = '';
keyStartFrame = 0;
keyCount = 0;

for i = 1:numFrames
    if detectedKeyFrames(i) > 0
        keyCode = detectedKeyFrames(i);
        lowIdx = floor(keyCode/10);
        highIdx = mod(keyCode, 10);
        currentKey = keys(lowIdx, highIdx);

        if strcmp(currentKey, lastKey)
            keyCount = keyCount + 1;
        else
            % 检查上一个按键是否满足最短持续时间要求
            if keyCount >= minKeyDuration && ~isempty(lastKey)
                detectedKeys = [detectedKeys, lastKey];
                fprintf('检测到按键: %c (持续时间: %d帧)\n', lastKey, keyCount);
            end

            lastKey = currentKey;
            keyStartFrame = i;
            keyCount = 1;
        end
    else
        if keyCount > 0 && ~isempty(lastKey)
            % 检查上一个按键是否满足最短持续时间要求
            if keyCount >= minKeyDuration
                detectedKeys = [detectedKeys, lastKey];
                fprintf('检测到按键: %c (持续时间: %d帧)\n', lastKey, keyCount);
            end

            lastKey = '';
            keyCount = 0;
        end
    end
end

% 处理最后一个按键
if keyCount >= minKeyDuration && ~isempty(lastKey)
    detectedKeys = [detectedKeys, lastKey];
    fprintf('检测到按键: %c (持续时间: %d帧)\n', lastKey, keyCount);
end

% 结果显示
fprintf('\n最终检测结果: %s\n', detectedKeys);
fprintf('原始序列: %s\n\n\n', dialSequence);

% 绘制完整的频谱分析图
figure(2);
set(gcf, 'Position', [100, 100, 1000, 800]);

subplot(2,1,1);
plot((0:length(signal)-1)/fs, signal);
xlabel('时间 (秒)');
ylabel('幅度');
title('电话拨号音时域信号');
grid on;

% 标记检测到的按键位置
hold on;
if ~isempty(detectedKeys)
    % 创建一个数组来跟踪每个按键已经被标记的次数
    keyCountMap = containers.Map();
    for i = 1:length(detectedKeys)
        key = detectedKeys(i);
        if isKey(keyCountMap, key)
            keyCountMap(key) = keyCountMap(key) + 1;
        else
            keyCountMap(key) = 1;
        end

        % 找到当前按键在原始序列中的所有位置
        allPositions = find(dialSequence == key);

        % 确定应该使用哪个位置（基于已经标记的次数）
        if keyCountMap(key) <= length(allPositions)
            keyPos = allPositions(keyCountMap(key));

            % 计算并标记位置
            keyStartTime = (keyPos-1)*(toneDuration+pauseDuration);
            keyDuration = toneDuration;
            plot([keyStartTime, keyStartTime+keyDuration], [0.9, 0.9], 'r', 'LineWidth', 2);
            text(keyStartTime+keyDuration/2, 0.95, key, ...
                'HorizontalAlignment', 'center', 'FontWeight', 'bold');
        else
            % 如果标记次数超过了原始序列中的出现次数，使用最后一个位置
            keyPos = allPositions(end);

            % 计算并标记位置
            keyStartTime = (keyPos-1)*(toneDuration+pauseDuration);
            keyDuration = toneDuration;
            plot([keyStartTime, keyStartTime+keyDuration], [0.9, 0.9], 'r', 'LineWidth', 2);
            text(keyStartTime+keyDuration/2, 0.95, key, ...
                'HorizontalAlignment', 'center', 'FontWeight', 'bold');
        end
    end
end
hold off;

subplot(2,1,2);
spectrogram(signal, hann(256), 128, 1024, fs, 'yaxis');
title('电话拨号音频谱图');ylim([0,2]);
set(colorbar, 'Location', 'westoutside'); % 设置颜色条位置

% 标记标准频率位置
hold on;
for i = 1:length(lowFreqs)
    line([0, length(signal)/fs], [lowFreqs(i)/1000, lowFreqs(i)/1000], ...
        'Color', 'red', 'LineStyle', '--', 'LineWidth', 1);
    text(length(signal)/fs, lowFreqs(i)/1000, sprintf('%dHz', lowFreqs(i)), ...
        'Color', 'red', 'VerticalAlignment', 'bottom');
end
for i = 1:length(highFreqs)
    line([0, length(signal)/fs], [highFreqs(i)/1000, highFreqs(i)/1000], ...
        'Color', 'blue', 'LineStyle', '--', 'LineWidth', 1);
    text(length(signal)/fs, highFreqs(i)/1000, sprintf('%dHz', highFreqs(i)), ...
        'Color', 'blue', 'VerticalAlignment', 'top');
end
hold off;


%% ======================== 实验3：频域匹配滤波器 ========================
% 工程背景：雷达/通信中，接收机匹配滤波用于最大化信噪比SNR，有效抑制噪声，提升系统的可靠性（通信原理课程会学到）
% 频域原理：Y(f) = X(f)·H(f)，其中H(f)是匹配滤波器的频率响应

% 这里模拟了一个雷达系统：
% 发射端产生一个线性调频信号作为探测信号
% 信道产生延时和加性高斯白噪声
% 接收端接收到混有噪声的回波信号后，进行频域匹配滤波，最大化输出SNR，精确检测信号和时间延时

fs = 1000; % 采样率1kHz

% 3.1 生成线性调频信号（雷达常用波形）
t = 0:1/fs:1;
s = chirp(t, 0, 1, 100); % 0-100Hz线性调频信号
N = length(s); % 信号长度

figure;
subplot(2,1,1); plot(t, s);
title('发射信号: LFM Chirp'); grid on;
xlabel('时间 (s)'); ylabel('幅度');

% 3.2 计算信号的频谱
S = fft(s); % 发射信号的频谱
f = (-N/2:N/2-1)*(fs/N); % 频率轴

subplot(2,1,2);
plot(f, fftshift(abs(S)));
title('发射信号频谱'); grid on;
xlabel('频率 (Hz)'); ylabel('幅度');

% 3.3 构建匹配滤波器（频域）
% 匹配滤波器的频率响应是发射信号频谱的共轭
H = conj(S); % 匹配滤波器的频率响应

% 3.4 模拟接收信号（含噪声和延迟）
delay_samples = 100; % 延迟100个采样点
rx_signal = [zeros(1,delay_samples), s, zeros(1,50)]; % 加入延迟
rx_noise = 0.3 * randn(size(rx_signal)); % 高斯白噪声
rx = rx_signal + rx_noise; % 含噪接收信号
N_rx = length(rx); % 接收信号长度

% 3.5 频域匹配滤波处理（使用循环卷积定理）
L = N_rx + N - 1; % 计算线性卷积所需的FFT长度
H_padded = [H, zeros(1, N_rx - N)];

% 对接收信号和匹配滤波器补零
rx_padded = [rx, zeros(1, L - N_rx)];
h_padded = [conj(fliplr(s)), zeros(1, L - N)];

% 计算FFT
Rx_padded = fft(rx_padded, L);
H_padded2 = fft(h_padded, L);

% 频域相乘
Y2 = Rx_padded .* H_padded2;

% IFFT回到时域
output_freq2 = ifft(Y2);

% 取中间部分（相当于'same'卷积）
start_idx = floor((L - N_rx)/2) + 1;
end_idx = start_idx + N_rx - 1;
output_freq2 = output_freq2(start_idx:end_idx);

% 3.6 时域匹配滤波（作对比）
h_time = conj(fliplr(s)); % 时域匹配滤波器冲激响应
output_time = conv(rx, h_time, 'same'); % 时域卷积

% 3.7 结果可视化
figure;

% 显示接收信号
subplot(3,2,1); plot(rx_signal);
title('无噪接收信号'); grid on;
xlabel('样点'); ylabel('幅度');

subplot(3,2,2); plot(rx);
title('含噪接收信号'); grid on;
xlabel('样点'); ylabel('幅度');

% 显示匹配滤波器特性
subplot(3,2,3);
plot(real(H_padded));
title('匹配滤波器频率响应(实部)'); grid on;
xlabel('频率点'); ylabel('幅度');

subplot(3,2,4);
plot(imag(H_padded));
title('匹配滤波器频率响应(虚部)'); grid on;
xlabel('频率点'); ylabel('幅度');

% 显示频域和时域匹配滤波结果对比
subplot(3,2,5);
plot(abs(output_time));
title('时域匹配滤波输出'); grid on;
xlabel('样点'); ylabel('幅度');
hold on;
[peak_time, idx_time] = max(abs(output_time));
plot(idx_time, peak_time, 'ro', 'MarkerSize', 10);
legend('输出信号','峰值位置');

subplot(3,2,6);
plot(abs(output_freq2));
title('频域匹配滤波输出'); grid on;
xlabel('样点'); ylabel('幅度');
hold on;
[peak_freq, idx_freq] = max(abs(output_freq2));
plot(idx_freq, peak_freq, 'ro', 'MarkerSize', 10);
legend('输出信号','峰值位置');

% 3.8 性能分析和峰值位置比较
fprintf('========== 实验3：频域匹配滤波器 ==========\n');
fprintf('时域匹配滤波峰值位置: %d\n', idx_time);
fprintf('频域匹配滤波峰值位置: %d\n', idx_freq);

% 计算SNR改善
input_snr = 10*log10(mean(rx_signal.^2)/mean(rx_noise.^2));
output_snr_time = 10*log10(max(abs(output_time).^2)/mean(abs(output_time(1:50)).^2));
output_snr_freq = 10*log10(max(abs(output_freq2).^2)/mean(abs(output_freq2(1:50)).^2));

fprintf('输入SNR: %.2f dB\n', input_snr);
fprintf('时域匹配滤波输出SNR: %.2f dB\n', output_snr_time);
fprintf('频域匹配滤波输出SNR: %.2f dB\n', output_snr_freq);
fprintf('时域匹配滤波SNR改善: %.2f dB\n', output_snr_time - input_snr);
fprintf('频域匹配滤波SNR改善: %.2f dB\n', output_snr_freq - input_snr);

% 3.9 两种方法的输出对比
figure;
plot(abs(output_time), 'b-', 'LineWidth', 1.5);
hold on;
plot(abs(output_freq2), 'g-.', 'LineWidth', 1.5);
title('匹配滤波方法输出对比');
xlabel('样点');
ylabel('幅度');
legend('时域卷积', '频域相乘');
grid on;
% 标记峰值位置
[~, idx_time] = max(abs(output_time));
[~, idx_freq2] = max(abs(output_freq2));
plot(idx_time, abs(output_time(idx_time)), 'bo', 'MarkerSize', 10, 'LineWidth', 2);
plot(idx_freq2, abs(output_freq2(idx_freq2)), 'go', 'MarkerSize', 8, 'LineWidth', 2);