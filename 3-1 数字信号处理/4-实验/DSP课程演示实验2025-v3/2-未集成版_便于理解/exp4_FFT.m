%% 4_FFT信号处理综合实验
%{
实验要求：  
1、编写基2-FFT算法，按照蝶形图结构实现，对比DFT计算效率；
2、模拟2025年电赛G题：通过频率响应IFFT得到时域h[n]；
3、对比直接卷积与FFT卷积的计算时间； 
写在前面：
   快速傅里叶变换(FFT)是数字信号处理的核心算法，广泛应用于通信、雷达、音频处理、图像处理等领域；
   FFT将DFT的O(N²)复杂度降低到O(NlogN)，极大提高了计算效率；
   至于卷积和FFT的性能比较，取决于卷积核的大小或者说是滤波器的长度。卷积核较小（滤波器较短）时，FFT的性能可能不如直接卷积。
作者：2系实验课改小组
日期：2025-08-09 
%}

clear; clc; close all;

%% ======================== 实验1：FFT算法实现与性能分析 ========================
% 工程背景：FFT是数字信号处理的核心算法，广泛应用于频谱分析、滤波器设计、通信系统等领域
% 数学原理：FFT通过分治策略将DFT分解为多个小规模DFT，利用旋转因子对称性减少计算量

% 参数设置
N = 1024;               % 信号长度（2的幂次）
fs = 2000;              % 采样率2kHz
t = (0:N-1)/fs;         % 时间向量
f = (0:N-1)*(fs/N);     % 频率向量

% 1. 生成测试信号
% 包含多个频率成分的合成信号
f1 = 50;f2 = 120;f3 = 300;f4 = 450;
signal = 0.7*sin(2*pi*f1*t) + sin(2*pi*f2*t) + 0.5*sin(2*pi*f3*t) + 0.3*sin(2*pi*f4*t);

% 添加噪声
noise = 0.8*randn(size(signal)); % 增加噪声强度
noisy_signal = signal + noise;

% 可视化原始信号
figure('Name', '实验1: 信号与频谱分析', 'Position', [100, 100, 1200, 800]);

% 子图1：时域信号对比
subplot(2,2,1);
plot(t, signal, 'b', 'LineWidth', 1.5);
hold on;
plot(t, noisy_signal, 'r', 'LineWidth', 0.8);
title('时域信号对比');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, 0.1]); % 只显示前0.1秒，使信号更清晰
grid on;
legend('纯净信号', '含噪信号');

% 2. DFT实现
fprintf('========== 实验1：FFT算法实现与性能分析 ==========\n');
fprintf('正在进行DFT计算...\n');
dft_start = tic;
X_dft = myDFT(noisy_signal, N);
dft_time = toc(dft_start);
fprintf('DFT计算完成，耗时: %.4f 秒\n', dft_time);

% 3. FFT实现（基2算法，按蝶形图结构）
fprintf('正在进行FFT计算...\n');
fft_start = tic;
X_fft = myFFT(noisy_signal, N);
fft_time = toc(fft_start);
fprintf('FFT计算完成，耗时: %.4f 秒\n', fft_time);

% 子图2：DFT和FFT频谱对比
subplot(2,2,2);
plot(f(1:N/2), abs(X_dft(1:N/2)), 'g-', 'LineWidth', 1.5);
hold on;
plot(f(1:N/2), abs(X_fft(1:N/2)), 'm--', 'LineWidth', 1.2);
title('DFT与FFT频谱对比');
xlabel('频率 (Hz)'); ylabel('幅度');
xlim([0, 600]); % 限制频率范围，使主要频率成分更明显
grid on;

% 标记峰值频率
[peaks_dft, locs_dft] = findpeaks(abs(X_dft(1:N/2)), 'MinPeakHeight', max(abs(X_dft(1:N/2)))/10);
[peaks_fft, locs_fft] = findpeaks(abs(X_fft(1:N/2)), 'MinPeakHeight', max(abs(X_fft(1:N/2)))/10);
plot(f(locs_dft), peaks_dft, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
plot(f(locs_fft), peaks_fft, 'bd', 'MarkerSize', 8, 'LineWidth', 2);
legend('DFT频谱', 'FFT频谱', 'DFT峰值', 'FFT峰值');

% 子图3：DFT与FFT差异
subplot(2,2,3);
diff = abs(X_dft - X_fft);
semilogy(f(1:N/2), diff(1:N/2), 'k', 'LineWidth', 1.5);
title('DFT与FFT差异（对数坐标）');
xlabel('频率 (Hz)'); ylabel('差异幅度');
xlim([0, 600]);
grid on;

% 子图4：性能对比
subplot(2,2,4);
bar([dft_time, fft_time]);
set(gca, 'XTickLabel', {'DFT', 'FFT'});
ylabel('计算时间 (秒)');
title('计算时间对比');
grid on;

% 计算DFT与FFT结果的差异
fprintf('\nDFT与FFT最大差异: %.4e\n', max(diff));
fprintf('DFT计算时间: %.4f 秒\n', dft_time);
fprintf('FFT计算时间: %.4f 秒\n', fft_time);
fprintf('FFT加速比: %.2f 倍\n', dft_time/fft_time);

%% ======================== 实验2：模拟电赛G题 - 频率响应IFFT得到时域h[n] ========================
% 工程背景：在系统辨识中，经常通过频率响应获取系统的时域冲激响应
% 2025年电赛G题发挥部分第二问涉及通过幅频特性反演时域特性，后续自动控制原理课程中会学到

% 这里只做一个简单演示，创建一个理想低通滤波器的频率响应
cutoff_freq = 200; % 截止频率200Hz
H_freq = zeros(1, N);
H_freq(1:ceil(cutoff_freq*N/fs)+1) = 1;
H_freq(end-ceil(cutoff_freq*N/fs)+1:end) = 1; % 对称部分

% 通过IFFT获取时域冲激响应
h_time = myIFFT(H_freq, N);
h_time = real(h_time); % 取实部（理论上应该是实数）

% 可视化频率响应和时域冲激响应
figure('Name', '实验2: 频率响应与时域冲激响应', 'Position', [100, 100, 1200, 500]);
subplot(1,2,1);
plot(f, abs(H_freq), 'b', 'LineWidth', 2);
title('理想低通滤波器频率响应');
xlabel('频率 (Hz)'); ylabel('幅度');
grid on;
xlim([0, fs/2]);
line([cutoff_freq, cutoff_freq], [0, 1.2], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);
legend('频率响应', '截止频率');

subplot(1,2,2);
plot(t, fftshift(h_time), 'r', 'LineWidth', 1.5); % fftshift将零频分量移到中心
title('时域冲激响应 h[n]');
xlabel('时间 (s)'); ylabel('幅度');
grid on;

%% ======================== 实验3：卷积计算时间对比 - 模式识别与性能分析 ========================
% 工程背景：卷积运算在模式识别和信号匹配中有重要应用，在这个场景下我们分析基于FFT的卷积和直接卷积的性能差别
% 数学原理：互相关运算（卷积的特殊形式，不需要反褶）可用于寻找信号中的特定模式
% 应用场景：雷达信号检测、语音识别、生物特征识别等

% 实际上基于FFT的卷积和直接卷积的运算速度取决于卷积核的大小和输入信号的尺寸，没有绝对的快慢关系
% 直接卷积计算复杂度O(N*M)，N为信号长度，M为模板长度，适合小卷积核
% 基于FFT的卷积计算复杂度O(LlogL)，L=M+N-1（2的幂次），适合长信号

fprintf('\n========== 实验3：卷积计算时间对比（模式识别场景） ==========\n');

% 设置采样参数
fs = 1000;  % 采样率1kHz
t = 0:1/fs:2-1/fs;  % 2000个采样点
N_total = length(t); % 总采样点数

% 生成主信号：包含多个频率成分的复杂信号，模拟实际信号
f1 = 30;    
f2 = 120;
f3 = 250;
main_signal = sin(2*pi*f1*t) + 0.8*sin(2*pi*f2*t) + 0.5*sin(2*pi*f3*t);

% 生成要匹配的模式（使用衰减正弦波，具有明显特征）
pattern_start = 800;      % 模式起始位置（第800个采样点）
pattern_length = 300;     % 模式长度

% 创建特征明显的模式：衰减正弦波（80Hz正弦波乘以指数衰减）
pattern_time_local = (0:pattern_length-1)/fs;
pattern = sin(2*pi*80*pattern_time_local) .* exp(-pattern_time_local*10);

% 将模式嵌入到主信号中（增强模式特征）
main_signal(pattern_start:pattern_start+pattern_length-1) = ...
    main_signal(pattern_start:pattern_start+pattern_length-1) + 2*pattern;

% 添加噪声模拟实际环境
noise_level = 0.5;
noisy_signal = main_signal + noise_level*randn(size(main_signal));

% 可视化信号和模式
figure('Name', '实验3: 模式识别场景', 'Position', [100, 100, 1200, 800]);

% 子图1：原始信号
subplot(3,3,1);
plot(t, main_signal, 'b', 'LineWidth', 1.5);
title('原始信号（包含模式）');
xlabel('时间 (s)'); ylabel('幅度');
grid on;
xline(t(pattern_start), 'r--', 'LineWidth', 1.5, 'Label', '模式开始');
xline(t(pattern_start+pattern_length-1), 'r--', 'LineWidth', 1.5, 'Label', '模式结束');

% 子图2：含噪信号
subplot(3,3,2);
plot(t, noisy_signal, 'r', 'LineWidth', 1.5);
title('含噪声信号');
xlabel('时间 (s)'); ylabel('幅度');
grid on;
xline(t(pattern_start), 'r--', 'LineWidth', 1.5);
xline(t(pattern_start+pattern_length-1), 'r--', 'LineWidth', 1.5);

% 子图3：要匹配的模式模板
subplot(3,3,3);
pattern_time = t(pattern_start:pattern_start+pattern_length-1);
plot(pattern_time, pattern, 'g', 'LineWidth', 2);
title('要匹配的模式');
xlabel('时间 (s)'); ylabel('幅度');
grid on;

% ======================== 直接卷积方法（时域相关计算） ========================
% 原理：滑动窗口计算信号段与模板的相似度（点积），实现简单，适合短模板
fprintf('正在进行直接卷积模式匹配计算...\n');
direct_start = tic;

corr_direct = zeros(1, length(noisy_signal) - pattern_length + 1);

for n = 1:length(corr_direct)
    % 提取当前窗口的信号段
    signal_segment = noisy_signal(n:n+pattern_length-1);
    
    % 计算互相关值（点积衡量相似度）
    corr_direct(n) = sum(signal_segment .* pattern);
    
    % 局部归一化（提高鲁棒性，消除幅度影响）
    energy_signal = sum(signal_segment.^2);   % 信号段能量
    energy_pattern = sum(pattern.^2);         % 模板能量
    
    if energy_signal > 0 && energy_pattern > 0
        % 归一化互相关：消除信号幅度影响，使相关值在[-1,1]范围内
        corr_direct(n) = corr_direct(n) / sqrt(energy_signal * energy_pattern);
    end
end

direct_time = toc(direct_start);
fprintf('直接卷积模式匹配计算完成，耗时: %.4f 秒\n', direct_time);

% ======================== FFT卷积方法（频域相关计算） ========================
% 原理：利用卷积定理 - 时域卷积等于频域乘积
% 公式：x * y = IFFT(FFT(x) · conj(FFT(y)))
% 适合长信号，需要FFT计算，有边缘效应
fprintf('正在进行FFT模式匹配计算...\n');
fft_start = tic;

% 选择适当的FFT长度（避免循环卷积，使用线性卷积）
N_fft = 2^nextpow2(length(noisy_signal) + pattern_length - 1); % 最小2的幂次长度

% 对信号和模式进行补零（满足线性卷积要求）
signal_padded = [noisy_signal, zeros(1, N_fft - length(noisy_signal))];
pattern_padded = [pattern, zeros(1, N_fft - pattern_length)];

% 计算FFT
X_signal = fft(signal_padded);
X_pattern = fft(pattern_padded);

% 使用共轭进行互相关
% 互相关定理：R_xy(t) = IFFT(FFT(x) · conj(FFT(y)))
corr_fft_full = ifft(X_signal .* conj(X_pattern));

% 提取有效部分（去除补零带来的无效结果）
corr_fft = corr_fft_full(1:length(noisy_signal) - pattern_length + 1);

% 归一化FFT互相关结果
for n = 1:length(corr_fft)
    signal_segment = noisy_signal(n:n+pattern_length-1);
    energy_signal = sum(signal_segment.^2);
    energy_pattern = sum(pattern.^2);
    
    if energy_signal > 0 && energy_pattern > 0
        corr_fft(n) = corr_fft(n) / sqrt(energy_signal * energy_pattern);
    end
end

fft_time = toc(fft_start);
fprintf('FFT模式匹配计算完成，耗时: %.4f 秒\n', fft_time);

% ======================== 结果分析与性能评估 ========================
% 寻找最大相关位置（峰值位置即为模式匹配位置）
[~, max_idx_direct] = max(abs(corr_direct));  % 直接卷积找到的峰值位置
[~, max_idx_fft] = max(abs(corr_fft));        % FFT卷积找到的峰值位置

estimated_pos_direct = max_idx_direct;  % 直接卷积估计的位置
estimated_pos_fft = max_idx_fft;        % FFT估计的位置

fprintf('直接卷积找到的匹配位置: %d\n', estimated_pos_direct);
fprintf('FFT找到的匹配位置: %d\n', estimated_pos_fft);
fprintf('实际模式开始位置: %d\n', pattern_start);
fprintf('直接卷积时间: %.4f 秒\n', direct_time);
fprintf('FFT时间: %.4f 秒\n', fft_time);
fprintf('FFT加速比: %.2f 倍\n', direct_time/fft_time);

% 计算匹配误差（评估算法准确性）
error_direct = abs(estimated_pos_direct - pattern_start);
error_fft = abs(estimated_pos_fft - pattern_start);

fprintf('\n匹配误差分析:\n');
fprintf('直接卷积匹配误差: %d 个采样点\n', error_direct);
fprintf('FFT匹配误差: %d 个采样点\n', error_fft);

% ======================== 结果可视化 ========================
% 子图4：互相关结果对比
subplot(3,3,4);
plot(1:length(corr_direct), abs(corr_direct), 'b', 'LineWidth', 1.5);  % 直接卷积结果
hold on;
plot(1:length(corr_fft), abs(corr_fft), 'r--', 'LineWidth', 1.2);     % FFT结果
title('互相关结果 (归一化)');
xlabel('采样点位置'); ylabel('相关值');
xlim([pattern_start-200, pattern_start+200]); % 在模式位置附近显示
grid on;

% 标记峰值位置和实际位置
plot(max_idx_direct, max(abs(corr_direct)), 'bo', 'MarkerSize', 10, 'LineWidth', 2);
plot(max_idx_fft, max(abs(corr_fft)), 'ro', 'MarkerSize', 10, 'LineWidth', 2);
xline(pattern_start, 'g--', 'LineWidth', 2, 'Label', '实际位置');
legend('直接卷积', 'FFT');

% 计算匹配结果的结束位置
end_pos_direct = min(length(noisy_signal), estimated_pos_direct + pattern_length - 1);
end_pos_fft = min(length(noisy_signal), estimated_pos_fft + pattern_length - 1);

% 确定可视化时间范围
x_lower = max(t(1), min([t(pattern_start), t(estimated_pos_direct), t(estimated_pos_fft)]) - 0.1);
x_upper = min(t(end), max([t(pattern_start+pattern_length-1), t(end_pos_direct), t(end_pos_fft)]) + 0.1);

% 确保时间范围有效
if x_lower >= x_upper
    x_lower = t(pattern_start) - 0.2;
    x_upper = t(pattern_start+pattern_length-1) + 0.2;
end

% 子图5：直接卷积匹配结果可视化
subplot(3,3,5);
plot(t, noisy_signal, 'Color', [0.7, 0.7, 0.7], 'LineWidth', 1);  % 背景信号
hold on;
% 绘制实际模式位置
plot(t(pattern_start:pattern_start+pattern_length-1), ...
     noisy_signal(pattern_start:pattern_start+pattern_length-1), ...
     'g', 'LineWidth', 2);
% 绘制检测到的模式位置
if end_pos_direct >= estimated_pos_direct
    plot(t(estimated_pos_direct:end_pos_direct), ...
         noisy_signal(estimated_pos_direct:end_pos_direct), ...
         'b--', 'LineWidth', 2);
end
title('直接卷积匹配结果');
xlabel('时间 (s)'); ylabel('幅度');
xlim([x_lower, x_upper]);
legend('含噪信号', '实际模式', '检测到的模式');
grid on;

% 子图6：FFT匹配结果可视化
subplot(3,3,6);
plot(t, noisy_signal, 'Color', [0.7, 0.7, 0.7], 'LineWidth', 1);
hold on;
% 绘制实际模式位置
plot(t(pattern_start:pattern_start+pattern_length-1), ...
     noisy_signal(pattern_start:pattern_start+pattern_length-1), ...
     'g', 'LineWidth', 2);
% 绘制检测到的模式位置
if end_pos_fft >= estimated_pos_fft
    plot(t(estimated_pos_fft:end_pos_fft), ...
         noisy_signal(estimated_pos_fft:end_pos_fft), ...
         'r--', 'LineWidth', 2);
end
title('FFT匹配结果');
xlabel('时间 (s)'); ylabel('幅度');
xlim([x_lower, x_upper]);
legend('含噪信号', '实际模式', '检测到的模式');
grid on;

% 匹配质量分析
fprintf('\n===== 匹配质量详细分析 =====\n');
fprintf('直接卷积最大相关系数: %.4f\n', max(abs(corr_direct)));
fprintf('FFT最大相关系数: %.4f\n', max(abs(corr_fft)));
fprintf('理想匹配系数应接近1.0\n');

% 匹配成功性判断
if error_direct <= 5 && error_fft <= 5
    fprintf('✓ 匹配成功！两种方法都准确找到了模式位置。\n');
elseif error_direct <= 10 || error_fft <= 10
    fprintf('○ 匹配基本成功，存在较小误差。\n');
else
    fprintf('✗ 匹配效果不理想，建议调整模式特征或噪声水平。\n');
end

%% ======================== 不同卷积核长度性能对比 ========================
fprintf('\n========== 不同卷积核长度性能对比分析 ==========\n');

% 定义不同卷积核长度进行测试
pattern_lengths = [16, 32, 64, 128, 256, 512, 1024]; % 测试的卷积核长度
n_lengths = length(pattern_lengths);

% 预分配结果存储数组
direct_times = zeros(1, n_lengths);  % 直接卷积时间
fft_times = zeros(1, n_lengths);     % FFT卷积时间
speed_ratios = zeros(1, n_lengths);  % 加速比

fprintf('开始性能对比测试...\n');
fprintf('信号长度: %d\n', N_total);
fprintf('测试卷积核长度: %s\n', mat2str(pattern_lengths));
fprintf('%-10s %-12s %-12s %-10s\n', '核长度', '直接卷积(s)', 'FFT卷积(s)', '加速比');

% 对每个卷积核长度进行测试
for i = 1:n_lengths
    pattern_length_test = pattern_lengths(i);
    
    % 生成当前长度的卷积核（衰减正弦波）
    pattern_time_local = (0:pattern_length_test-1)/fs;
    pattern_test = sin(2*pi*80*pattern_time_local) .* exp(-pattern_time_local*5);
    
    % ======================== 直接卷积计时 ========================
    direct_start = tic;
    
    corr_direct_test = zeros(1, N_total - pattern_length_test + 1);
    for n = 1:length(corr_direct_test)
        signal_segment = noisy_signal(n:n+pattern_length_test-1);
        corr_direct_test(n) = sum(signal_segment .* pattern_test);
        
        % 归一化
        energy_signal = sum(signal_segment.^2);
        energy_pattern = sum(pattern_test.^2);
        if energy_signal > 0 && energy_pattern > 0
            corr_direct_test(n) = corr_direct_test(n) / sqrt(energy_signal * energy_pattern);
        end
    end
    
    direct_times(i) = toc(direct_start);
    
    % ======================== FFT卷积计时 ========================
    fft_start = tic;
    
    N_fft = 2^nextpow2(N_total + pattern_length_test - 1);
    signal_padded = [noisy_signal, zeros(1, N_fft - N_total)];
    pattern_padded = [pattern_test, zeros(1, N_fft - pattern_length_test)];
    
    X_signal = fft(signal_padded);
    X_pattern = fft(pattern_padded);
    corr_fft_full = ifft(X_signal .* conj(X_pattern));
    corr_fft_test = corr_fft_full(1:N_total - pattern_length_test + 1);
    
    % 归一化
    for n = 1:length(corr_fft_test)
        signal_segment = noisy_signal(n:n+pattern_length_test-1);
        energy_signal = sum(signal_segment.^2);
        energy_pattern = sum(pattern_test.^2);
        if energy_signal > 0 && energy_pattern > 0
            corr_fft_test(n) = corr_fft_test(n) / sqrt(energy_signal * energy_pattern);
        end
    end
    
    fft_times(i) = toc(fft_start);
    
    % 计算加速比
    if fft_times(i) > 0
        speed_ratios(i) = direct_times(i) / fft_times(i);
    else
        speed_ratios(i) = Inf;
    end
    
    fprintf('%-10d %-12.4f %-12.4f %-10.2f\n', ...
            pattern_length_test, direct_times(i), fft_times(i), speed_ratios(i));
end

% 性能对比可视化
% 子图7：计算时间对比（对数坐标）
subplot(3,3,7);
semilogy(pattern_lengths, direct_times, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
semilogy(pattern_lengths, fft_times, 'r-s', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('卷积核长度');
ylabel('计算时间 (秒) - 对数坐标');
title('计算时间对比');
grid on;

% 标记当前使用的卷积核长度（500）
current_idx = find(pattern_lengths >= 500, 1);
if ~isempty(current_idx)
    plot(pattern_lengths(current_idx), direct_times(current_idx), 'bo', 'MarkerSize', 12, 'LineWidth', 3);
    plot(pattern_lengths(current_idx), fft_times(current_idx), 'ro', 'MarkerSize', 12, 'LineWidth', 3);
end

xlabel('卷积核长度');
ylabel('计算时间 (秒) - 对数坐标');
title('计算时间对比');
legend('直接卷积', 'FFT卷积', '当前案例', 'Location', 'northwest');
grid on;

% 子图8：加速比分析
subplot(3,3,8);
plot(pattern_lengths, speed_ratios, 'g-^', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('卷积核长度');
ylabel('加速比 (直接卷积/FFT卷积)');
title('FFT加速比分析');
yline(1, 'k--', 'LineWidth', 2, 'Label', '性能相等线');
grid on;

% 子图9：计算复杂度理论曲线
subplot(3,3,9);
% 理论复杂度计算
N_signal = N_total;
theory_direct = pattern_lengths * N_signal / 1e6;  % O(M*N) 归一化
theory_fft = (N_signal + pattern_lengths) .* log2(N_signal + pattern_lengths) / 1e4; % O(LlogL) 归一化

plot(pattern_lengths, theory_direct, 'b--', 'LineWidth', 2);
hold on;
plot(pattern_lengths, theory_fft, 'r--', 'LineWidth', 2);
xlabel('卷积核长度 M');
ylabel('归一化计算复杂度');
title('理论计算复杂度对比');
legend('直接卷积 O(MN)', 'FFT卷积 O(LlogL)', 'Location', 'northwest');
grid on;


% ======================== 临界点详细分析 ========================
fprintf('\n===== 性能改善分析 =====\n');

% 找到性能交叉点
crossover_points = find(speed_ratios > 1);
if ~isempty(crossover_points)
    critical_length = pattern_lengths(crossover_points(1));   
else
    % fprintf('在测试范围内未找到明显临界点\n');
end

% 计算性能改善程度
if length(pattern_lengths) >= 2
    short_improvement = (direct_times(1) - fft_times(1)) / direct_times(1) * 100;
    long_improvement = (direct_times(end) - fft_times(end)) / direct_times(end) * 100;
    
    % fprintf('\n性能改善分析:\n');
    fprintf('最短卷积核(M=%d): 直接卷积%s%.1f%%\n', ...
            pattern_lengths(1), iff(short_improvement>0,'快','慢'), abs(short_improvement));
    fprintf('最长卷积核(M=%d): FFT卷积%s%.1f%%\n', ...
            pattern_lengths(end), iff(long_improvement>0,'快','慢'), abs(long_improvement));
end

%% ======================== 辅助函数 ========================
function result = iff(condition, true_val, false_val)
% 简化的条件判断函数
    if condition
        result = true_val;
    else
        result = false_val;
    end
end

%% ======================== 自定义函数 ========================
function X = myDFT(x, N)
% 自定义DFT实现
% 输入: x - 时域信号
%       N - DFT点数
% 输出: X - 频域信号

X = zeros(1, N);
for k = 0:N-1
    for n = 0:N-1
        X(k+1) = X(k+1) + x(n+1) * exp(-1j*2*pi*k*n/N);
    end
end
end

function X = myFFT(x, N)
% 基2-FFT算法实现（迭代版本）
% 输入: x - 时域信号（长度必须是2的幂次）
%       N - FFT点数
% 输出: X - 频域信号

% 确保输入长度为2的幂次
if log2(N) ~= floor(log2(N))
    error('FFT点数必须是2的幂次');
end

% 位反转置换
x = bit_reversal(x, N);

% 迭代计算FFT（按蝶形图结构）
for stage = 1:log2(N)
    span = 2^stage;
    half_span = span/2;

    for k = 0:span:N-1
        for n = 0:half_span-1
            % 计算旋转因子
            W = exp(-1j*2*pi*n/span);

            % 蝶形运算
            top = x(k+n+1) + W * x(k+n+half_span+1);
            bottom = x(k+n+1) - W * x(k+n+half_span+1);

            x(k+n+1) = top;
            x(k+n+half_span+1) = bottom;
        end
    end
end

X = x;
end

function x = myIFFT(X, N)
% 自定义IFFT实现
% 输入: X - 频域信号
%       N - IFFT点数
% 输出: x - 时域信号

% 对频域信号取共轭
X_conj = conj(X);

% 计算FFT
x_conj = myFFT(X_conj, N);

% 取共轭并除以N
x = conj(x_conj) / N;
end

function x = bit_reversal(x, N)
% 位反转置换函数
% 输入: x - 原始序列
%       N - 序列长度
% 输出: x - 位反转后的序列

% 计算需要的位数
n_bits = log2(N);

% 生成位反转索引
indices = 0:N-1;
rev_indices = bin2dec(fliplr(dec2bin(indices, n_bits)));

% 应用位反转置换
x = x(rev_indices+1);
end

function y = fft_conv(x, h, L)
% 使用FFT实现快速卷积（重叠保留法）
% 输入: x - 长信号
%       h - 短滤波器
%       L - 信号长度
% 输出: y - 卷积结果

M = length(h);
N = 2^nextpow2(L + M - 1); % 选择适当的FFT长度

% 对信号和滤波器补零
x_padded = [x, zeros(1, N - L)];
h_padded = [h, zeros(1, N - M)];

% 计算FFT
X = fft(x_padded);
H = fft(h_padded);

% 频域相乘
Y = X .* H;

% IFFT回到时域
y_full = ifft(Y);

% 取中间部分（避免循环卷积）
y = y_full(1:L);
end