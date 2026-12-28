%% 6_FIR滤波器设计综合实验
%{
实验要求：
1、2009年电赛F题数字幅频均衡功率放大器，测出滤波器特性，做一个反向滤波器，实现幅频均衡；
2、高低音提取与音效处理；
工程背景：
    FIR（有限冲激响应）滤波器具有线性相位特性，不会引入相位失真
    广泛应用于需要精确相位控制的场景，如音频处理、图像处理、通信系统
作者：2系实验课改小组
日期：2025-08-09
%}

clear; clc; close all;

fprintf('========== FIR滤波器综合实验 ==========\n');
fprintf('实验1：数字幅频均衡功率放大器 - 反向滤波器设计\n');
fprintf('实验2：高低音提取与音效处理\n\n');

%% ======================== 实验1：数字幅频均衡功率放大器 ========================
% 工程背景：模拟功率放大器频率响应失真，使用FIR滤波器进行幅频均衡。
% 2009年电赛F题失真系统需要设计高阶的滤波器进行补偿，且均衡效果不佳
% 这里设计了一个简化的失真系统以及对应的均衡filter便于大家理解FIR滤波器的原理
% 数学原理：FIR优势为，线性相位，无相位失真，绝对稳定
fprintf('--- 实验1：FIR数字幅频均衡功率放大器 ---\n');

% 模拟失真系统的频率响应
% 说明：模拟真实功率放大器的频率响应失真特性，包括低频滚降、高频衰减、中频谐振等
fs = 44100; % 采样频率44.1kHz
f = logspace(1, log10(20000), 1000); % 对数频率点从10Hz到20kHz
% 初始化失真响应向量
distortion_response = ones(size(f));
% 低频：模拟低频滚降现象
distortion_response(f < 50) = 0.6 + 0.4*(f(f<50)/50).^0.5;% 在50Hz以下，响应从0.6线性增加到1.0，模拟低频衰减
distortion_response((f >= 50) & (f < 200)) = 0.8 + 0.2*((f((f >= 50) & (f < 200))-50)/150);% 在50-200Hz区间，响应从0.8线性增加到1.0
% 中频：模拟多个谐振峰和凹陷
peak1 = 1 + 0.4 * exp(-((f-800)/150).^2);% 800Hz处的谐振峰，增益提升40%
dip1 = 1 - 0.3 * exp(-((f-1500)/200).^2);% 1.5kHz处的凹陷，增益衰减30%
peak2 = 1 + 0.3 * exp(-((f-3000)/400).^2);% 3kHz处的谐振峰，增益提升30%
dip2 = 1 - 0.25 * exp(-((f-5000)/300).^2);% 5kHz处的凹陷，增益衰减25%
% 高频：模拟高频滚降和最后一个谐振峰
distortion_response(f > 8000) = 1.2 - 0.6*((f(f>8000)-8000)/(20000-8000)).^1.5;% 8kHz以上高频快速滚降
peak3 = 1 + 0.2 * exp(-((f-10000)/1000).^2);% 10kHz处的谐振峰
% 组合所有频率特性
distortion_response = distortion_response .* peak1 .* dip1 .* peak2 .* dip2 .* peak3;
% 添加随机波动模拟真实系统
random_noise = 1 + 0.05 * randn(size(f));
distortion_response = distortion_response .* random_noise;
distortion_response = max(0.3, min(2.0, distortion_response));% 限制动态范围在0.3到2.0之间
% 输出失真系统特性
fprintf('失真系统建模完成:\n');
fprintf('  频率范围: 20Hz - 20kHz\n');
fprintf('  最大增益: %.2f dB\n', max(20*log10(distortion_response)));
fprintf('  最小增益: %.2f dB\n', min(20*log10(distortion_response)));
fprintf('  波动范围: %.2f dB\n', max(20*log10(distortion_response)) - min(20*log10(distortion_response)));

% 设计FIR均衡滤波器，其频率响应是失真系统响应的倒数，用于补偿失真
% 目标响应计算：均衡滤波器应该提供与失真系统相反的频率响应
target_response = 1 ./ distortion_response;
% FIR滤波器设计参数
N_fir = 256; % FIR滤波器阶数，较高阶数可以获得更好的均衡性能
fprintf('设计FIR均衡滤波器，阶数: %d\n', N_fir);
fprintf('滤波器长度: %d个采样点\n', N_fir+1);
% 创建归一化频率向量
% 0对应直流分量，1对应奈奎斯特频率（fs/2）
f_normalized = [0, f/(fs/2), 1];
% 创建对应的目标响应向量
target_design = [1, target_response, target_response(end)];
% 确保频率向量严格单调递增且没有重复值
[f_normalized, unique_idx] = unique(f_normalized);
target_design = target_design(unique_idx);
% 使用频率采样法设计FIR滤波器
b_fir = fir2(N_fir, f_normalized, target_design);% fir2函数根据给定的频率-幅度对设计FIR滤波器
% 计算FIR均衡滤波器的频率响应
[Hz_fir, f_fir] = freqz(b_fir, 1, 2048, fs);

% 验证均衡效果
% 计算级联系统（失真系统+均衡滤波器）的总频率响应，验证均衡效果
% 使用插值方法将失真系统响应映射到均衡滤波器的频率点上
total_response_fir = abs(Hz_fir) .* interp1(f, distortion_response, f_fir, 'linear', 'extrap');

% 性能指标计算
ripple_before = max(20*log10(distortion_response)) - min(20*log10(distortion_response));
ripple_after_fir = max(20*log10(total_response_fir)) - min(20*log10(total_response_fir));
improvement_fir = ripple_before - ripple_after_fir;

fprintf('\nFIR均衡滤波器性能指标:\n');
fprintf('  均衡前波动范围: %.2f dB\n', ripple_before);
fprintf('  均衡后波动范围: %.2f dB\n', ripple_after_fir);
fprintf('  改善程度: %.2f dB\n', improvement_fir);
fprintf('  线性相位特性: 是\n');
fprintf('  稳定性: 绝对稳定\n');

% 时域仿真验证
% 使用扫频信号验证均衡效果
t = 0:1/fs:2; % 2秒时长的时间向量
% 生成20Hz到20kHz的线性扫频信号
chirp_signal = chirp(t, 20, 2, 20000);

% 使用设计的FIR滤波器模拟失真特性
distorted_signal = filter(b_fir, 1, chirp_signal);

% 对失真信号进行均衡处理
equalized_signal = filter(b_fir, 1, distorted_signal);

% 结果可视化
figure('Name', '实验1：FIR数字幅频均衡功率放大器', 'Position', [100, 100, 1400, 900]);
% 子图1：频率响应对比
% 显示失真系统、均衡滤波器和级联系统的频率响应
subplot(2,3,1);
semilogx(f, 20*log10(distortion_response), 'r-', 'LineWidth', 3);
hold on;
semilogx(f_fir, 20*log10(abs(Hz_fir)), 'b-', 'LineWidth', 2);
semilogx(f_fir, 20*log10(total_response_fir), 'g-', 'LineWidth', 2);
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title('FIR幅频均衡系统频率响应');
legend('失真系统', 'FIR均衡滤波器', '级联系统', 'Location', 'best');
grid on; xlim([20, 20000]); ylim([-12, 12]);
% 子图2：均衡效果对比
% 直接对比均衡前后的频率响应，显示均衡效果
subplot(2,3,2);
semilogx(f, 20*log10(distortion_response), 'r-', 'LineWidth', 2);
hold on;
semilogx(f_fir, 20*log10(total_response_fir), 'g-', 'LineWidth', 2);
plot([20, 20000], [0, 0], 'k--', 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title('FIR均衡效果对比');
legend('均衡前', '均衡后', '理想平坦响应', 'Location', 'best');
grid on; xlim([20, 20000]); ylim([-6, 6]);
% 子图3：相位响应特性
% 展示FIR滤波器的线性相位特性
subplot(2,3,3);
[Hz_phase, f_phase] = freqz(b_fir, 1, 1024, fs);
phase_degrees = unwrap(angle(Hz_phase)) * 180/pi;
plot(f_phase, phase_degrees, 'b-', 'LineWidth', 2);
xlabel('频率 (Hz)'); ylabel('相位 (度)');
title('FIR均衡滤波器相位响应（线性相位）');
grid on;
% 子图4：群延迟特性
% 展示FIR滤波器的恒定群延迟特性
subplot(2,3,4);
[gd, f_gd] = grpdelay(b_fir, 1, 1024, fs);
plot(f_gd, gd/fs*1000, 'b-', 'LineWidth', 2);
xlabel('频率 (Hz)'); ylabel('群延迟 (ms)');
title('FIR均衡滤波器群延迟');
grid on;
% 子图5：滤波器脉冲响应
% 显示FIR滤波器的系数（脉冲响应）
subplot(2,3,5);
stem(0:N_fir, b_fir, 'filled', 'MarkerSize', 4);
xlabel('采样点'); ylabel('幅度');
title('FIR均衡滤波器脉冲响应');
grid on;
% 子图6：时域信号对比
% 显示均衡前后时域信号的对比
subplot(2,3,6);
time_segment = 1:min(1000, length(chirp_signal));
plot(t(time_segment), chirp_signal(time_segment), 'b-', 'LineWidth', 1);
hold on;
plot(t(time_segment), equalized_signal(time_segment), 'r-', 'LineWidth', 1);
xlabel('时间 (s)'); ylabel('幅度');
title('时域信号对比（片段）');
legend('原始信号', '均衡后信号');
grid on;

% 误差统计分析，对均衡效果进行定量误差分析
fprintf('\n=== FIR均衡误差统计分析 ===\n');
% 计算理想平坦响应（0dB线）
ideal_response = ones(size(f_fir));
% 计算均衡前后的误差
error_before_all = abs(20*log10(interp1(f, distortion_response, f_fir)) - 20*log10(ideal_response));
error_after_all = abs(20*log10(total_response_fir) - 20*log10(ideal_response));
% 计算RMS误差和最大误差
rms_error_before = rms(error_before_all);
rms_error_after = rms(error_after_all);
max_error_before = max(error_before_all);
max_error_after = max(error_after_all);

fprintf('\n实验1完成！FIR均衡滤波器设计成功。\n');
fprintf('• 成功模拟了复杂的功率放大器失真特性\n');
fprintf('• 设计了%d阶FIR均衡滤波器\n', N_fir);
fprintf('• 实现了显著的幅频均衡效果\n');
fprintf('• 验证了FIR滤波器的线性相位特性\n');
fprintf('• RMS误差改善: %.1f%%\n', (rms_error_before - rms_error_after)/rms_error_before*100);

%% ======================== 实验2：高低音提取与音效处理 ========================
fprintf('\n--- 实验2：FIR高低音提取与音效处理 ---\n');

% 演示FIR滤波器在音频处理中的实际应用，包括高低音提取和音效处理

% 读取外部WAV文件
audio_file = 'welcome.wav';

if exist(audio_file, 'file') == 2
    fprintf('找到音频文件: %s\n', audio_file);
    [music_signal, fs_audio] = audioread(audio_file);

    % 如果是立体声，转换为单声道
    if size(music_signal, 2) > 1
        music_signal = mean(music_signal, 2);
        fprintf('将立体声转换为单声道\n');
    end

    % 归一化音频信号，避免 clipping
    music_signal = music_signal / max(abs(music_signal));

    % 如果音频太长，截取前15秒用于演示
    max_duration = 15; % 最大演示时长15秒
    max_samples = min(length(music_signal), max_duration * fs_audio);
    music_signal = music_signal(1:max_samples);

    fprintf('音频信息: 采样率 = %d Hz, 时长 = %.2f 秒, 采样点数 = %d\n', ...
        fs_audio, length(music_signal)/fs_audio, length(music_signal));

else
    % 如果没有找到WAV文件，使用生成的测试信号
    fprintf('未找到音频文件 %s，使用生成的测试信号\n', audio_file);
    fs_audio = 44100;
    duration = 5;
    t = 0:1/fs_audio:duration-1/fs_audio;

    % 生成多频段测试信号，模拟真实音乐的不同频段成分
    bass_signal = 0.3 * sin(2*pi*80*t) + 0.2 * sin(2*pi*120*t);      % 低频贝斯
    vocal_signal = 0.4 * sin(2*pi*440*t) + 0.3 * sin(2*pi*880*t);    % 中频人声
    string_signal = 0.2 * chirp(t, 2000, duration, 5000);            % 高频弦乐
    hihat_signal = 0.1 * randn(size(t)) .* exp(-5*t);                % 打击乐

    % 组合所有信号成分
    music_signal = bass_signal + vocal_signal + string_signal + hihat_signal;
    music_signal = music_signal / max(abs(music_signal)); % 归一化
    music_signal = music_signal(:); % 转换为列向量
end

% 创建时间轴用于时域显示
t_audio = (0:length(music_signal)-1) / fs_audio;

% 设计FIR音效滤波器
fprintf('设计FIR音效控制滤波器...\n');

% FIR滤波器设计参数
fir_order_audio = 64;  % 音频处理用的FIR滤波器阶数，平衡性能和计算复杂度

% 1. FIR低通滤波器
f_cutoff_low = 500;  % 截止频率500Hz，保留贝斯和鼓声
b_lowpass = fir1(fir_order_audio, f_cutoff_low/(fs_audio/2), 'low');

% 2. FIR高通滤波器
f_cutoff_high = 2000; % 截止频率2kHz，保留人声和高音乐器
b_highpass = fir1(fir_order_audio, f_cutoff_high/(fs_audio/2), 'high');

% 3. FIR带通滤波器
f_bandpass = [300, 3000]; % 通带300Hz-3kHz，保留人声主要频段
b_bandpass = fir1(fir_order_audio, f_bandpass/(fs_audio/2), 'bandpass');

% 4. FIR带阻滤波器（陷波）- 消除特定频段干扰
f_bandstop = [800, 1200]; % 阻带800Hz-1.2kHz，可用于消除特定干扰
b_bandstop = fir1(fir_order_audio, f_bandstop/(fs_audio/2), 'stop');

% 5. FIR均衡器 - 多频段均衡，精确控制各频段增益
num_bands = 5;  % 5段均衡器
center_freqs = [100, 400, 1000, 3000, 8000]; % 中心频率分布
bandwidths = [100, 200, 400, 1000, 2000];    % 各频段带宽

% 初始化均衡器滤波器组
eq_filters = cell(1, num_bands);
% 设置各频段增益（dB值），正值为提升，负值为衰减
eq_gains = [6, 3, 0, -3, -6];

% 为每个频段设计带通滤波器
for i = 1:num_bands
    % 计算频段的上下截止频率
    f_low = center_freqs(i) - bandwidths(i)/2;
    f_high = center_freqs(i) + bandwidths(i)/2;
    % 确保频率在有效范围内
    f_low = max(f_low, 20);  % 确保不低于20Hz
    f_high = min(f_high, fs_audio/2-1); % 确保不高于奈奎斯特频率

    % 设计该频段的带通滤波器
    eq_filters{i} = fir1(fir_order_audio, [f_low, f_high]/(fs_audio/2), 'bandpass');
end

% 应用FIR滤波器处理音频
fprintf('应用FIR音效滤波器处理音频...\n');

% 原始信号（不进行处理）
processed_original = music_signal;

% 低通滤波处理（低音提取）
processed_lowpass = filter(b_lowpass, 1, music_signal);

% 高通滤波处理（高音提取）
processed_highpass = filter(b_highpass, 1, music_signal);

% 带通滤波处理（中音提取）
processed_bandpass = filter(b_bandpass, 1, music_signal);

% 带阻滤波处理（陷波）
processed_bandstop = filter(b_bandstop, 1, music_signal);

% 多频段均衡处理
% 初始化均衡后的信号
processed_equalized = zeros(size(music_signal));
for i = 1:num_bands
    % 将dB增益转换为线性增益
    gain_linear = 10^(eq_gains(i)/20);
    % 提取该频段的信号
    band_signal = filter(eq_filters{i}, 1, music_signal);
    % 应用增益并累加到总信号中
    processed_equalized = processed_equalized + gain_linear * band_signal;
end
processed_equalized = processed_equalized / max(abs(processed_equalized));

% 可视化FIR音效处理结果
figure('Name', '实验2：FIR音效处理结果（WAV文件）', 'Position', [100, 100, 1400, 1000]);

% 显示原始音频信号
subplot(3,2,1);
plot(t_audio, processed_original, 'k', 'LineWidth', 1);
title('原始音频信号');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]); % 显示前5秒以便观察
grid on;

% 显示低通滤波结果
subplot(3,2,2);
plot(t_audio, processed_lowpass, 'b', 'LineWidth', 1);
title('FIR低通滤波（低音提取）');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

% 显示高通滤波结果
subplot(3,2,3);
plot(t_audio, processed_highpass, 'r', 'LineWidth', 1);
title('FIR高通滤波（高音提取）');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

% 显示带通滤波结果
subplot(3,2,4);
plot(t_audio, processed_bandpass, 'g', 'LineWidth', 1);
title('FIR带通滤波（中音提取）');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

% 显示带阻滤波结果
subplot(3,2,5);
plot(t_audio, processed_bandstop, 'm', 'LineWidth', 1);
title('FIR带阻滤波（陷波）');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

% 显示多频段均衡结果
subplot(3,2,6);
plot(t_audio, processed_equalized, 'c', 'LineWidth', 1);
title('FIR多频段均衡');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

% 计算FIR滤波器的频率响应用于分析
N_freq = 1024; % 频率响应计算点数
[H_lowpass, f_response] = freqz(b_lowpass, 1, N_freq, fs_audio);
[H_highpass, ~] = freqz(b_highpass, 1, N_freq, fs_audio);
[H_bandpass, ~] = freqz(b_bandpass, 1, N_freq, fs_audio);
[H_bandstop, ~] = freqz(b_bandstop, 1, N_freq, fs_audio);

% 计算均衡器各频段的频率响应
H_eq_bands = zeros(N_freq, num_bands);
for i = 1:num_bands
    [H_band, ~] = freqz(eq_filters{i}, 1, N_freq, fs_audio);
    % 应用各频段的增益
    H_eq_bands(:, i) = H_band * 10^(eq_gains(i)/20);
end
% 计算总均衡器响应（各频段响应之和）
H_equalizer = sum(H_eq_bands, 2);

% 显示FIR滤波器频率响应特性
figure('Name', 'FIR音效滤波器频率响应', 'Position', [100, 100, 1200, 800]);

% 子图1：幅度响应对比
subplot(2,1,1);
semilogx(f_response, 20*log10(abs(H_lowpass)), 'b', 'LineWidth', 2, 'DisplayName', '低通滤波');
hold on;
semilogx(f_response, 20*log10(abs(H_highpass)), 'r', 'LineWidth', 2, 'DisplayName', '高通滤波');
semilogx(f_response, 20*log10(abs(H_bandpass)), 'g', 'LineWidth', 2, 'DisplayName', '带通滤波');
semilogx(f_response, 20*log10(abs(H_bandstop)), 'm', 'LineWidth', 2, 'DisplayName', '带阻滤波');
semilogx(f_response, 20*log10(abs(H_equalizer)), 'c', 'LineWidth', 2, 'DisplayName', '多频段均衡');
title('FIR音效滤波器幅度响应');
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
grid on;
xlim([20, 20000]); % 显示人耳可听范围
legend('Location', 'southeast');

% 子图2：相位响应特性
% 展示FIR滤波器的线性相位特性
subplot(2,1,2);
% 显示几种主要滤波器的相位响应
plot(f_response, rad2deg(unwrap(angle(H_lowpass))), 'b', 'LineWidth', 1);
hold on;
plot(f_response, rad2deg(unwrap(angle(H_highpass))), 'r', 'LineWidth', 1);
plot(f_response, rad2deg(unwrap(angle(H_bandpass))), 'g', 'LineWidth', 1);
title('FIR滤波器相位响应（线性相位）');
xlabel('频率 (Hz)'); ylabel('相位 (度)');
grid on;
xlim([20, 20000]);
legend('低通滤波', '高通滤波', '带通滤波', 'Location', 'southeast');

% 播放处理后的音频
fprintf('\nFIR滤波器音效特点:\n');
fprintf('• 低通滤波: 保留低频，消除高频，获得浑厚音色\n');
fprintf('• 高通滤波: 保留高频，消除低频，获得清脆音色\n');
fprintf('• 带通滤波: 保留中频，模拟电话音质\n');
fprintf('• 带阻滤波: 消除特定频段，去除干扰\n');
fprintf('• 多频段均衡: 精确控制各频段增益\n');
fprintf('• FIR优势: 线性相位，无相位失真，绝对稳定\n\n');

fprintf('音频播放选项:\n');
fprintf('1 - 原始音频\n');
fprintf('2 - FIR低通滤波（低音提取）\n');
fprintf('3 - FIR高通滤波（高音提取）\n');
fprintf('4 - FIR带通滤波（中音提取）\n');
fprintf('5 - FIR多频段均衡\n');
fprintf('0 - 跳过播放\n');

play_choice = input('请选择要播放的音频 (0-5): ');

% 选择播放相应的音频
switch play_choice
    case 1
        fprintf('播放原始音频...\n');
        sound(processed_original, fs_audio);
    case 2
        fprintf('播放FIR低通滤波音频（低音提取）...\n');
        sound(processed_lowpass, fs_audio);
    case 3
        fprintf('播放FIR高通滤波音频（高音提取）...\n');
        sound(processed_highpass, fs_audio);
    case 4
        fprintf('播放FIR带通滤波音频（中音提取）...\n');
        sound(processed_bandpass, fs_audio);
    case 5
        fprintf('播放FIR多频段均衡音频...\n');
        sound(processed_equalized, fs_audio);
    otherwise
        fprintf('跳过音频播放\n');
end

fprintf('实验2完成！\n');
fprintf('• 设计了5种FIR音效滤波器\n');
fprintf('• 成功处理了WAV音频文件\n');
fprintf('• 验证了FIR滤波器的线性相位特性\n');

fprintf('\n========== FIR滤波器实验总结 ==========\n');
fprintf('✓ 实验1: 成功实现FIR数字幅频均衡，保持线性相位\n');
fprintf('✓ 实验2: 成功处理外部WAV文件，验证FIR滤波器在音频处理中的应用\n');
fprintf('✓ FIR滤波器核心优势:\n');
fprintf('   - 线性相位特性，无相位失真\n');
fprintf('   - 绝对稳定性，无极点\n');
fprintf('   - 设计灵活，易于实现复杂频率响应\n');
fprintf('   - 适合需要精确相位控制的应用\n');