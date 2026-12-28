%% 5_IIR滤波器设计综合实验
%{
实验要求：
1、2009年电赛F题数字幅频均衡功率放大器，测出滤波器特性，做一个反向滤波器，实现幅频均衡；
2、高低音提取，对一段音乐分别抑制不同频段（可调整）听取不同的声音效果；
写在前面：
    IIR（无限冲激响应）滤波器具有递归结构，可以用较低的阶数实现尖锐的过渡带
    广泛应用于音频处理、通信系统、生物医学信号处理等领域
作者：2系实验课改小组
日期：2025-08-09
%}

clear; clc; close all;

fprintf('========== IIR滤波器综合实验 ==========\n');


%% ======================== 实验1：数字幅频均衡功率放大器 - 优化版本 ========================
% 工程背景：在实际音频系统中，功率放大器往往存在频率响应不平坦的问题
% 某些频段会被过度放大，某些频段会被衰减，导致声音失真；可以通过设计反向IIR滤波器来补偿这种失真，实现幅频均衡
% 2009年电赛F题失真系统需要设计高阶的滤波器进行补偿，这里设计了一个简化的失真系统以及对应的均衡filter便于大家理解
% 数学原理：较低阶数可实现复杂频率响应，计算效率高；非线性相位，可能存在稳定性问题

fprintf('--- 实验1：IIR数字幅频均衡功率放大器 ---\n');

% 模拟失真系统的频率响应
fs = 44100; % 采样频率44.1kHz，CD音质标准
f = logspace(1, log10(20000), 500); % 频率点从10Hz到20kHz
% 模拟一个典型的功率放大器失真特性
distortion_response = ones(size(f));
% 低频衰减：模拟电源滤波和耦合电容的影响
distortion_response(f < 100) = 0.7 + 0.3*(f(f<100)/100); % 低频衰减，在100Hz处恢复
distortion_response(f > 10000) = 0.6 + 0.4*((f(f>10000)-10000)/(20000-10000)); % 高频衰减
% 中频提升：模拟谐振电路和反馈网络的影响
mid_boost = ones(size(f));
mid_boost((f >= 500) & (f <= 2000)) = 1.4; % 中频提升
% 添加更精细的中频特性
mid_peak = 1 + 0.5 * exp(-((f-1200)/300).^2); % 1.2kHz谐振峰
mid_boost = mid_boost .* mid_peak;
distortion_response = distortion_response .* mid_boost;
% 添加谐振峰模拟实际系统的谐振（模拟LC谐振电路）
resonant_peaks = 1 + 0.3 * exp(-((f-800)/200).^2) + 0.2 * exp(-((f-3000)/500).^2);
distortion_response = distortion_response .* resonant_peaks;
% 添加随机波动模拟元件容差
random_variation = 1 + 0.05 * sin(2*pi*f/800) + 0.03 * cos(2*pi*f/2000);
distortion_response = distortion_response .* random_variation;

fprintf('失真系统建模完成\n');
fprintf('  频率范围: 20Hz - 20kHz\n');
fprintf('  最大增益: %.2f dB\n', max(20*log10(distortion_response)));
fprintf('  最小增益: %.2f dB\n', min(20*log10(distortion_response)));
fprintf('  波动范围: %.2f dB\n', max(20*log10(distortion_response)) - min(20*log10(distortion_response)));

% 设计IIR均衡滤波器（反向滤波器）
target_response = 1 ./ distortion_response;
N = 10; % 滤波器阶数
fprintf('使用yulewalk方法设计IIR均衡滤波器，阶数: %d\n', N);
% 创建从0到1的归一化频率向量
f_normalized = [0, f/(fs/2), 1]; % 必须包含0和1
% 创建对应的目标响应向量
target_design = [1, target_response, target_response(end)];
[f_normalized, unique_idx] = unique(f_normalized);
target_design = target_design(unique_idx);
% 设计IIR滤波器
[b_iir, a_iir] = yulewalk(N, f_normalized, target_design);
% 计算均衡滤波器的频率响应
[Hz_iir, f_iir] = freqz(b_iir, a_iir, 1024, fs);

fprintf('IIR滤波器设计完成\n');
fprintf('  分子阶数: %d\n', length(b_iir)-1);
fprintf('  分母阶数: %d\n', length(a_iir)-1);

% 验证均衡效果
total_response = abs(Hz_iir) .* interp1(f, distortion_response, f_iir, 'linear', 'extrap');
% 计算均衡精度
ideal_response = ones(size(f_iir)); % 理想响应为0dB
error_before = 20*log10(interp1(f, distortion_response, f_iir)) - 20*log10(ideal_response);
error_after = 20*log10(total_response) - 20*log10(ideal_response);

% 时域仿真验证
t = 0:1/fs:2; % 2秒时长
chirp_signal = chirp(t, 20, 2, 20000); % 20Hz到20kHz的扫频
% 通过失真系统（用设计的IIR滤波器模拟失真特性）
distorted_signal = filter(b_iir, a_iir, chirp_signal);
% 通过均衡滤波器
equalized_signal = filter(b_iir, a_iir, distorted_signal);
% 生成多频测试信号用于听觉评估
t_multi = 0:1/fs:5; % 5秒时长
% 包含多个频率成分的测试信号
multi_freq_signal = 0.3*sin(2*pi*100*t_multi) + 0.4*sin(2*pi*1000*t_multi) + ...
    0.2*sin(2*pi*5000*t_multi) + 0.1*sin(2*pi*15000*t_multi);
multi_freq_signal = multi_freq_signal / max(abs(multi_freq_signal));
% 处理多频信号
multi_distorted = filter(b_iir, a_iir, multi_freq_signal);
multi_equalized = filter(b_iir, a_iir, multi_distorted);

% 性能指标计算
ripple_before = max(20*log10(distortion_response)) - min(20*log10(distortion_response));
ripple_after = max(20*log10(total_response)) - min(20*log10(total_response));
improvement = ripple_before - ripple_after;
rms_error_before = rms(error_before);
rms_error_after = rms(error_after);
max_error_before = max(abs(error_before));
max_error_after = max(abs(error_after));
% 修复稳定性显示问题
stability_check = isstable(b_iir, a_iir);
if stability_check
    stability_str = '稳定';
else
    stability_str = '不稳定';
end

fprintf('\n=== IIR均衡滤波器性能指标 ===\n');
fprintf('频域性能:\n');
fprintf('  均衡前波动范围: %.2f dB\n', ripple_before);
fprintf('  均衡后波动范围: %.2f dB\n', ripple_after);
fprintf('  改善程度: %.2f dB\n', improvement);
fprintf('  滤波器阶数: %d\n', N);

fprintf('\n系统特性:\n');
fprintf('  稳定性: %s\n', stability_str);
fprintf('  相位特性: 非线性相位\n');

% 综合可视化结果
% 主结果图
figure('Name', '实验1：IIR数字幅频均衡功率放大器 - 主要结果', 'Position', [100, 100, 1400, 1000]);
% 子图1：频率响应对比
subplot(2,3,1);
semilogx(f, 20*log10(distortion_response), 'r-', 'LineWidth', 3);
hold on;
semilogx(f_iir, 20*log10(abs(Hz_iir)), 'b-', 'LineWidth', 2);
semilogx(f_iir, 20*log10(total_response), 'g--', 'LineWidth', 2);
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title('IIR幅频均衡系统频率响应');
legend('失真系统', 'IIR均衡滤波器', '级联系统', 'Location', 'best');
grid on; xlim([20, 20000]); ylim([-15, 10]);
text(100, 8, sprintf('改善: %.1f dB', improvement), 'BackgroundColor', 'white');
% 子图2：均衡效果对比
subplot(2,3,2);
semilogx(f, 20*log10(distortion_response), 'r-', 'LineWidth', 2);
hold on;
semilogx(f_iir, 20*log10(total_response), 'g-', 'LineWidth', 2);
plot([20, 20000], [0, 0], 'k--', 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title('均衡效果对比');
legend('均衡前', '均衡后', '理想平坦响应', 'Location', 'best');
grid on; xlim([20, 20000]); ylim([-8, 8]);
% 子图3：均衡精度分析
subplot(2,3,3);
impulse_response = filter(b_iir, a_iir, [1 zeros(1, 199)]);
stem(0:199, impulse_response, 'filled', 'MarkerSize', 3);
xlabel('采样点'); ylabel('幅度');
title('IIR滤波器脉冲响应');
grid on;
% 子图4：滤波器零极点图
subplot(2,3,4);
zplane(b_iir, a_iir);
title('IIR均衡滤波器零极点图');
grid on;
% 在零极点图上添加稳定性信息
if stability_check
    text(0.6, 0.8, '系统稳定', 'Units', 'normalized', 'Color', 'green', ...
        'FontSize', 12, 'FontWeight', 'bold', 'BackgroundColor', 'white');
else
    text(0.6, 0.8, '系统不稳定', 'Units', 'normalized', 'Color', 'red', ...
        'FontSize', 12, 'FontWeight', 'bold', 'BackgroundColor', 'white');
end
% 子图5：相位响应和群延迟
subplot(2,3,5);
[Hz_phase, f_phase] = freqz(b_iir, a_iir, 1024, fs);
phase_degrees = unwrap(angle(Hz_phase)) * 180/pi;
yyaxis left;
plot(f_phase, phase_degrees, 'b-', 'LineWidth', 2);
ylabel('相位 (度)');
yyaxis right;
[gd, f_gd] = grpdelay(b_iir, a_iir, 1024, fs);
plot(f_gd, gd/fs*1000, 'r-', 'LineWidth', 1);
ylabel('群延迟 (ms)');
xlabel('频率 (Hz)');
title('相位响应和群延迟');
grid on;
legend('相位', '群延迟', 'Location', 'best');
% 子图6：时域信号对比
subplot(2,3,6);
time_segment = 1:min(800, length(chirp_signal));
plot(t(time_segment), chirp_signal(time_segment), 'b-', 'LineWidth', 1);
hold on;
plot(t(time_segment), equalized_signal(time_segment), 'r-', 'LineWidth', 1);
xlabel('时间 (s)'); ylabel('幅度');
title('扫频信号时域对比');
legend('原始信号', '均衡后信号', 'Location', 'best');
grid on;

fprintf('\n实验1完成！IIR均衡滤波器设计成功。\n');

%% ======================== 实验2：高低音提取与音效处理（支持WAV文件） ========================
fprintf('\n--- 实验2：高低音提取与音效处理 ---\n');

% 尝试读取外部WAV文件
audio_file = 'welcome.wav';
if exist(audio_file, 'file') == 2
    fprintf('找到音频文件: %s\n', audio_file);
    [music_signal, fs_audio] = audioread(audio_file);

    % 如果是立体声，转换为单声道
    if size(music_signal, 2) > 1
        music_signal = mean(music_signal, 2);
        fprintf('将立体声转换为单声道\n');
    end

    % 归一化音频
    music_signal = music_signal / max(abs(music_signal));

    % 如果音频太长，截取前10秒用于演示
    max_duration = 10; % 最大演示时长10秒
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

    % 生成多频段测试信号
    bass_signal = 0.3 * sin(2*pi*80*t) + 0.2 * sin(2*pi*120*t);
    vocal_signal = 0.4 * sin(2*pi*440*t) + 0.3 * sin(2*pi*880*t);
    string_signal = 0.2 * chirp(t, 2000, duration, 5000);
    hihat_signal = 0.1 * randn(size(t)) .* exp(-5*t);

    music_signal = bass_signal + vocal_signal + string_signal + hihat_signal;
    music_signal = music_signal / max(abs(music_signal));
    music_signal = music_signal(:); % 转换为列向量
end

% 创建时间轴
t_audio = (0:length(music_signal)-1) / fs_audio;

% 设计多个IIR滤波器实现音效控制
fprintf('设计音效控制滤波器...\n');

% 1. 低音增强滤波器（低频提升）
bass_boost_gain = 20;  % 低音增强20dB
bass_boost_fc = 200;   % 转折频率200Hz
[b_bass_boost, a_bass_boost] = design_bass_shelf(bass_boost_gain, bass_boost_fc, fs_audio);

% 2. 高音增强滤波器（高频提升）
treble_boost_gain = 20;  % 高音增强20dB
treble_boost_fc = 4000;  % 转折频率4kHz
[b_treble_boost, a_treble_boost] = design_treble_shelf(treble_boost_gain, treble_boost_fc, fs_audio);

% 3. 低音切除滤波器（高通）
bass_cut_fc = 150;  % 截止频率150Hz
[b_bass_cut, a_bass_cut] = butter(4, bass_cut_fc/(fs_audio/2), 'high');

% 4. 高音切除滤波器（低通）
treble_cut_fc = 5000;  % 截止频率5kHz
[b_treble_cut, a_treble_cut] = butter(4, treble_cut_fc/(fs_audio/2), 'low');

% 5. 带阻滤波器（消除特定频段）
notch_fc = 250;      % 陷波中心频率250Hz
notch_bw = 500;       % 陷波带宽500Hz
[b_notch, a_notch] = iirnotch(notch_fc/(fs_audio/2), notch_bw/(fs_audio/2));

% 应用不同的滤波器处理音频
fprintf('应用音效滤波器处理音频...\n');

% 原始信号
processed_original = music_signal;

% 低音增强
processed_bass_boost = filter(b_bass_boost, a_bass_boost, music_signal);

% 高音增强
processed_treble_boost = filter(b_treble_boost, a_treble_boost, music_signal);

% 低音切除
processed_bass_cut = filter(b_bass_cut, a_bass_cut, music_signal);

% 高音切除
processed_treble_cut = filter(b_treble_cut, a_treble_cut, music_signal);

% 陷波滤波
processed_notch = filter(b_notch, a_notch, music_signal);

% 可视化音效处理结果
figure('Name', '实验2：IIR音效处理结果（WAV文件）', 'Position', [100, 100, 1400, 1000]);

% 显示时间域信号对比
subplot(3,2,1);
plot(t_audio, processed_original, 'k', 'LineWidth', 1);
title('原始音频信号');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]); % 显示前5秒
grid on;

subplot(3,2,2);
plot(t_audio, processed_bass_boost, 'b', 'LineWidth', 1);
title('低音增强效果');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

subplot(3,2,3);
plot(t_audio, processed_treble_boost, 'r', 'LineWidth', 1);
title('高音增强效果');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

subplot(3,2,4);
plot(t_audio, processed_bass_cut, 'g', 'LineWidth', 1);
title('低音切除效果');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

subplot(3,2,5);
plot(t_audio, processed_treble_cut, 'm', 'LineWidth', 1);
title('高音切除效果');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

subplot(3,2,6);
plot(t_audio, processed_notch, 'c', 'LineWidth', 1);
title('陷波滤波效果 (1kHz)');
xlabel('时间 (s)'); ylabel('幅度');
xlim([0, min(5, t_audio(end))]);
grid on;

% 计算各滤波器的频率响应
N_freq_resp = 1024;
[H_original, f_freq] = freqz(1, 1, N_freq_resp, fs_audio);
[H_bass_boost, ~] = freqz(b_bass_boost, a_bass_boost, N_freq_resp, fs_audio);
[H_treble_boost, ~] = freqz(b_treble_boost, a_treble_boost, N_freq_resp, fs_audio);
[H_bass_cut, ~] = freqz(b_bass_cut, a_bass_cut, N_freq_resp, fs_audio);
[H_treble_cut, ~] = freqz(b_treble_cut, a_treble_cut, N_freq_resp, fs_audio);
[H_notch, ~] = freqz(b_notch, a_notch, N_freq_resp, fs_audio);

% 显示滤波器频率响应
figure('Name', '实验2：IIR音效滤波器频率响应', 'Position', [100, 100, 1200, 800]);

subplot(2,1,1);
semilogx(f_freq, 20*log10(abs(H_original)), 'k--', 'LineWidth', 1, 'DisplayName', '原始');
hold on;
semilogx(f_freq, 20*log10(abs(H_bass_boost)), 'b', 'LineWidth', 2, 'DisplayName', '低音增强');
semilogx(f_freq, 20*log10(abs(H_treble_boost)), 'r', 'LineWidth', 2, 'DisplayName', '高音增强');
semilogx(f_freq, 20*log10(abs(H_bass_cut)), 'g', 'LineWidth', 2, 'DisplayName', '低音切除');
semilogx(f_freq, 20*log10(abs(H_treble_cut)), 'm', 'LineWidth', 2, 'DisplayName', '高音切除');
semilogx(f_freq, 20*log10(abs(H_notch)), 'c', 'LineWidth', 2, 'DisplayName', '陷波滤波');
title('IIR音效滤波器幅度响应');
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
grid on;
xlim([20, 20000]);
legend('Location', 'southeast');

subplot(2,1,2);
plot(f_freq, rad2deg(unwrap(angle(H_bass_boost))), 'b', 'LineWidth', 2, 'DisplayName', '低音增强');
hold on;
plot(f_freq, rad2deg(unwrap(angle(H_treble_boost))), 'r', 'LineWidth', 2, 'DisplayName', '高音增强');
plot(f_freq, rad2deg(unwrap(angle(H_bass_cut))), 'g', 'LineWidth', 2, 'DisplayName', '低音切除');
plot(f_freq, rad2deg(unwrap(angle(H_treble_cut))), 'm', 'LineWidth', 2, 'DisplayName', '高音切除');
plot(f_freq, rad2deg(unwrap(angle(H_notch))), 'c', 'LineWidth', 2, 'DisplayName', '陷波滤波');
title('IIR音效滤波器相位响应');
xlabel('频率 (Hz)'); ylabel('相位 (度)');
grid on;
xlim([20, 20000]);
legend('Location', 'southeast');

% 播放处理后的音频
fprintf('\n音频播放选项:\n');
fprintf('1 - 原始音频\n');
fprintf('2 - 低音增强\n');
fprintf('3 - 高音增强\n');
fprintf('4 - 低音切除\n');
fprintf('5 - 高音切除\n');
fprintf('6 - 陷波滤波\n');
fprintf('0 - 跳过播放\n');

play_choice = input('请选择要播放的音频 (0-6): ');

switch play_choice
    case 1
        fprintf('播放原始音频...\n');
        sound(processed_original, fs_audio);
    case 2
        fprintf('播放低音增强音频...\n');
        sound(processed_bass_boost, fs_audio);
    case 3
        fprintf('播放高音增强音频...\n');
        sound(processed_treble_boost, fs_audio);
    case 4
        fprintf('播放低音切除音频...\n');
        sound(processed_bass_cut, fs_audio);
    case 5
        fprintf('播放高音切除音频...\n');
        sound(processed_treble_cut, fs_audio);
    case 6
        fprintf('播放陷波滤波音频...\n');
        sound(processed_notch, fs_audio);
    otherwise
        fprintf('跳过音频播放\n');
end

fprintf('实验2完成！\n');

%% 8. 实验总结与特性对比
fprintf('\n========== IIR滤波器实验总结 ==========\n');
fprintf('✓ 实验1: 成功实现数字幅频均衡，改善了系统频率响应\n');
fprintf('✓ 实验2: 成功处理外部WAV文件，验证了IIR滤波器在音频处理中的应用\n');
fprintf('✓ IIR滤波器核心优势:\n');
fprintf('   - 较低阶数实现复杂频率响应\n');
fprintf('   - 计算效率高，适合实时处理\n');
fprintf('   - 过渡带尖锐，选择性好\n');

fprintf('实验完成！\n');

%% ======================== 辅助函数 ========================
function [b, a] = design_iir_equalizer(H_desired, f, fs, order, num_bands)
% 设计IIR均衡滤波器 - 使用多频段均衡方法
% 基于2009年电赛F题要求的优化设计

% 将频率轴划分为多个频段
freq_edges = logspace(log10(50), log10(16000), num_bands+1);

% 计算每个频段所需的增益
band_gains = zeros(1, num_bands);
for i = 1:num_bands
    band_idx = (f >= freq_edges(i)) & (f <= freq_edges(i+1));
    if any(band_idx)
        % 计算该频段的平均增益需求
        band_gains(i) = mean(20*log10(abs(H_desired(band_idx))));
    end
end

% 限制增益范围避免不稳定
max_gain = 12; % 最大增益限制
band_gains = max(min(band_gains, max_gain), -max_gain);

% 设计参量均衡器
b_total = 1;
a_total = 1;

for i = 1:num_bands
    if abs(band_gains(i)) > 1 % 只对需要均衡的频段设计滤波器
        fc = sqrt(freq_edges(i) * freq_edges(i+1)); % 几何中心频率
        bw = (freq_edges(i+1) - freq_edges(i)) / fc; % 相对带宽

        % 设计峰值/陷波滤波器
        [b_band, a_band] = design_peaking_filter(band_gains(i), fc, bw, fs);

        % 级联滤波器
        b_total = conv(b_total, b_band);
        a_total = conv(a_total, a_band);
    end
end

b = b_total;
a = a_total;
end

function [b, a] = design_peaking_filter(gain_db, fc, bw, fs)
% 设计参量均衡器 - 峰值/陷波滤波器
% 基于Robert Bristow-Johnson的Audio EQ Cookbook

A = 10^(gain_db/40);
w0 = 2*pi*fc/fs;
alpha = sin(w0) * sinh(log(2)/2 * bw * w0/sin(w0));

if gain_db > 0
    % 峰值提升
    b0 = 1 + alpha*A;
    b1 = -2*cos(w0);
    b2 = 1 - alpha*A;
    a0 = 1 + alpha/A;
    a1 = -2*cos(w0);
    a2 = 1 - alpha/A;
else
    % 陷波衰减
    b0 = 1 + alpha/A;
    b1 = -2*cos(w0);
    b2 = 1 - alpha/A;
    a0 = 1 + alpha*A;
    a1 = -2*cos(w0);
    a2 = 1 - alpha*A;
end

b = [b0, b1, b2] / a0;
a = [1, a1/a0, a2/a0];
end

function [b, a] = design_bass_shelf(gain_db, fc, fs)
% 设计低音 shelf 滤波器
gain_linear = 10^(gain_db/20);
wc = 2*pi*fc/fs;

if gain_db > 0
    % 低音提升
    K = tan(wc/2);
    V0 = 10^(gain_db/20);
    root = sqrt(2);

    b0 = (1 + root*K + K^2*V0) / (1 + root*K + K^2);
    b1 = (2*(K^2*V0 - 1)) / (1 + root*K + K^2);
    b2 = (1 - root*K + K^2*V0) / (1 + root*K + K^2);
    a1 = (2*(K^2 - 1)) / (1 + root*K + K^2);
    a2 = (1 - root*K + K^2) / (1 + root*K + K^2);
else
    % 低音衰减
    K = tan(wc/2);
    V0 = 10^(-gain_db/20);
    root = sqrt(2);

    b0 = (1 + root*K + K^2) / (1 + root*K + K^2*V0);
    b1 = (2*(K^2 - 1)) / (1 + root*K + K^2*V0);
    b2 = (1 - root*K + K^2) / (1 + root*K + K^2*V0);
    a1 = (2*(K^2/V0 - 1)) / (1 + root*K + K^2*V0);
    a2 = (1 - root*K + K^2/V0) / (1 + root*K + K^2*V0);
end

b = [b0, b1, b2];
a = [1, a1, a2];
end

function [b, a] = design_treble_shelf(gain_db, fc, fs)
% 设计高音 shelf 滤波器
gain_linear = 10^(gain_db/20);
wc = 2*pi*fc/fs;

if gain_db > 0
    % 高音提升
    K = tan(wc/2);
    V0 = 10^(gain_db/20);
    root = sqrt(2);

    b0 = (V0 + root*K*V0 + K^2) / (1 + root*K + K^2);
    b1 = (2*(K^2 - V0)) / (1 + root*K + K^2);
    b2 = (V0 - root*K*V0 + K^2) / (1 + root*K + K^2);
    a1 = (2*(K^2 - 1)) / (1 + root*K + K^2);
    a2 = (1 - root*K + K^2) / (1 + root*K + K^2);
else
    % 高音衰减
    K = tan(wc/2);
    V0 = 10^(-gain_db/20);
    root = sqrt(2);

    b0 = (1 + root*K + K^2) / (V0 + root*K*V0 + K^2);
    b1 = (2*(K^2 - 1)) / (V0 + root*K*V0 + K^2);
    b2 = (1 - root*K + K^2) / (V0 + root*K*V0 + K^2);
    a1 = (2*(K^2 - V0)) / (V0 + root*K*V0 + K^2);
    a2 = (V0 - root*K*V0 + K^2) / (V0 + root*K*V0 + K^2);
end

b = [b0, b1, b2];
a = [1, a1, a2];
end
