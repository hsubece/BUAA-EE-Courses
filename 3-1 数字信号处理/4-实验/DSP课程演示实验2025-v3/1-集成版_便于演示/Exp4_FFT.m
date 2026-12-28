function FFT_signal_processing_ui()
%% 4_FFT信号处理综合实验平台
%{
实验要求：  
1、编写基2-FFT算法，按照蝶形图结构实现，对比DFT计算效率；
2、模拟2025年电赛G题：通过频率响应IFFT得到时域h[n]；
3、对比直接卷积与FFT卷积的计算时间； 
写在前面：
   快速傅里叶变换(FFT)是数字信号处理的核心算法，广泛应用于通信、雷达、音频处理、图像处理等领域；
   FFT将DFT的O(N²)复杂度降低到O(NlogN)，极大提高了计算效率；
   至于卷积和FFT的性能比较，取决于卷积核的大小（或者说是滤波器的长度）以及内存分配等多个因素。
   一般来说，卷积核较小（滤波器较短）时，FFT的性能可能不如直接卷积。
作者：2系实验课改小组
日期：2025-08-09 
%}

% ======================== UI界面初始化 ========================
% 创建主窗口 - 设置窗口名称、位置和大小
fig = uifigure('Name', 'DSP课程演示实验：FFT信号处理综合实验平台', 'Position', [100 50 1400 1000]);

% 创建标题标签
uilabel(fig, 'Text', 'FFT信号处理综合实验平台', ...
    'Position', [450 950 500 40], ...
    'FontSize', 24, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

% 创建实验选择按钮 - 三个按钮对应三个实验
btn1 = uibutton(fig, 'Text', '实验1：FFT算法实现与性能分析', ...
    'Position', [50 900 300 35], 'FontSize', 12);
btn2 = uibutton(fig, 'Text', '实验2：频率响应IFFT得到时域h[n]', ...
    'Position', [370 900 300 35], 'FontSize', 12);
btn3 = uibutton(fig, 'Text', '实验3：卷积计算时间对比分析', ...
    'Position', [690 900 300 35], 'FontSize', 12);

% 状态显示标签 - 显示当前实验运行状态
statusLabel = uilabel(fig, 'Text', '请选择实验开始', ...
    'Position', [50 860 1300 30], ...
    'FontSize', 14, 'FontColor', [0 0.5 0]);

% ======================== 图形显示区域创建 ========================
panel1 = uipanel(fig, 'Title', '实验1：FFT算法实现与性能分析结果', 'Position', [50 390 1300 500], 'Visible', 'off');

ax11 = uiaxes(panel1, 'Position', [30 250 600 220]);  % 时域信号对比
ax12 = uiaxes(panel1, 'Position', [670 250 600 220]); % DFT与FFT频谱对比
ax13 = uiaxes(panel1, 'Position', [30 10 600 220]);   % DFT与FFT差异分析
ax14 = uiaxes(panel1, 'Position', [670 10 600 220]);  % 计算性能对比

% 实验2图形区域
panel2 = uipanel(fig, 'Title', '实验2：频率响应IFFT得到时域h[n]结果', 'Position', [50 390 1300 500], 'Visible', 'off');

ax21 = uiaxes(panel2, 'Position', [30 50 600 400]);  % 滤波器频率响应
ax22 = uiaxes(panel2, 'Position', [670 50 600 400]); % 时域冲激响应

% 实验3图形区域
panel3 = uipanel(fig, 'Title', '实验3：卷积计算时间对比分析结果', 'Position', [50 390 1300 500], 'Visible', 'off');

% 实验3的9个子图
ax31 = uiaxes(panel3, 'Position', [30 340 400 140]);   % 原始信号（包含嵌入模式）
ax32 = uiaxes(panel3, 'Position', [460 340 400 140]);  % 含噪信号（实际处理对象）
ax33 = uiaxes(panel3, 'Position', [890 340 400 140]);  % 要匹配的模式模板
ax34 = uiaxes(panel3, 'Position', [30 180 400 140]);   % 互相关结果对比
ax35 = uiaxes(panel3, 'Position', [460 180 400 140]);  % 直接卷积匹配结果
ax36 = uiaxes(panel3, 'Position', [890 180 400 140]);  % FFT卷积匹配结果
ax37 = uiaxes(panel3, 'Position', [30 20 400 140]);    % 计算时间对比（不同卷积核长度）
ax38 = uiaxes(panel3, 'Position', [460 20 400 140]);   % FFT加速比分析
ax39 = uiaxes(panel3, 'Position', [890 20 400 140]);   % 理论计算复杂度对比

% ======================== 信息显示区域 ========================
% 性能分析区域
performancePanel = uipanel(fig, 'Title', '性能分析', 'Position', [50 320 1300 50]);
performanceLabel = uilabel(performancePanel, 'Position', [20 5 1260 20], ...
    'FontSize', 11, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

% 实验说明区域
infoPanel = uipanel(fig, 'Title', '实验说明', 'Position', [50 50 1300 250]);
infoText = uitextarea(infoPanel, 'Position', [20 20 1260 200], ...
    'Value', {'请选择上方的实验按钮开始...'});

% ======================== 数据存储和句柄管理 ========================
% 存储实验数据（音频、采样率等）
exp_data = struct();

% 创建图形句柄结构体
handles = struct();
handles.ax11 = ax11; handles.ax12 = ax12; handles.ax13 = ax13; handles.ax14 = ax14;
handles.ax21 = ax21; handles.ax22 = ax22;
handles.ax31 = ax31; handles.ax32 = ax32; handles.ax33 = ax33;
handles.ax34 = ax34; handles.ax35 = ax35; handles.ax36 = ax36;
handles.ax37 = ax37; handles.ax38 = ax38; handles.ax39 = ax39;
handles.panel1 = panel1; handles.panel2 = panel2; handles.panel3 = panel3;
handles.performanceLabel = performanceLabel;
handles.statusLabel = statusLabel; handles.infoText = infoText;

setappdata(fig, 'exp_data', exp_data);% 使用应用数据存储exp_data

% ======================== 回调函数设置 ========================
% 按钮回调函数
btn1.ButtonPushedFcn = @(src,event) run_experiment1(handles, fig);
btn2.ButtonPushedFcn = @(src,event) run_experiment2(handles, fig);
btn3.ButtonPushedFcn = @(src,event) run_experiment3(handles, fig);

%% ======================== 实验1：FFT算法实现与性能分析 ========================
    function run_experiment1(h, fig_handle)
        % 隐藏其他面板，显示实验1面板
        h.panel2.Visible = 'off';
        h.panel3.Visible = 'off';
        h.panel1.Visible = 'on';

        h.statusLabel.Text = '正在运行实验1：FFT算法实现与性能分析...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验1：FFT算法实现与性能分析';
            '工程背景：FFT是数字信号处理的核心算法，广泛应用于频谱分析、滤波器设计、通信系统等领域';
            '数学原理：FFT通过分治策略将DFT分解为多个小规模DFT，利用旋转因子对称性减少计算量';
            ' ';
            '实验内容：';
            '1. 生成多频率合成信号（50, 120, 300, 450 Hz）并添加噪声';
            '2. 实现自定义DFT算法（O(N²)复杂度）';
            '3. 实现基2-FFT算法（O(NlogN)复杂度，按蝶形图结构）';
            '4. 对比两种算法的计算时间和频谱结果';
            '5. 分析FFT相对于DFT的性能加速比'
            };

        % ======================== 参数设置 ========================
        N = 1024;               % 信号长度（2的幂次）
        fs = 2000;              % 采样率2kHz
        t = (0:N-1)/fs;         % 时间向量
        f = (0:N-1)*(fs/N);     % 频率向量

        % ======================== 信号生成 ========================
        % 1. 生成多频率测试信号
        f1 = 50; f2 = 120; f3 = 300; f4 = 450; % 四个不同频率成分
        signal = 0.7*sin(2*pi*f1*t) + sin(2*pi*f2*t) + 0.5*sin(2*pi*f3*t) + 0.3*sin(2*pi*f4*t);

        % 添加高斯白噪声
        noise = 0.8*randn(size(signal)); % 高斯分布随机噪声
        noisy_signal = signal + noise;   % 含噪信号

        % ======================== DFT计算 ========================
        % 2. DFT实现
        h.performanceLabel.Text = '正在进行DFT计算...';
        drawnow; % 更新性能标签显示计算进度
        dft_start = tic; % 开始计时
        X_dft = myDFT(noisy_signal, N); % 调用自定义DFT函数
        dft_time = toc(dft_start); % 计算DFT耗时

        % ======================== FFT计算 ========================
        % 3. FFT实现 - 基2算法，按蝶形图结构，复杂度O(NlogN)
        h.performanceLabel.Text = '正在进行FFT计算...';
        drawnow;
        fft_start = tic;
        X_fft = myFFT(noisy_signal, N); % 调用自定义FFT函数
        fft_time = toc(fft_start);

        % ======================== 结果分析 ========================
        % 计算DFT与FFT结果的差异
        diff = abs(X_dft - X_fft);

        % ======================== 图形更新 ========================
        % 子图1：时域信号对比
        plot(h.ax11, t, signal, 'b', 'LineWidth', 1.5);
        hold(h.ax11, 'on');
        plot(h.ax11, t, noisy_signal, 'r', 'LineWidth', 0.8);
        title(h.ax11, '时域信号对比');
        xlabel(h.ax11, '时间 (s)'); ylabel(h.ax11, '幅度');
        xlim(h.ax11, [0, 0.1]); % 只显示前0.1秒，使信号更清晰
        grid(h.ax11, 'on');
        legend(h.ax11, '纯净信号', '含噪信号', 'Location', 'northeast');
        hold(h.ax11, 'off');

        % 子图2：DFT和FFT频谱对比
        plot(h.ax12, f(1:N/2), abs(X_dft(1:N/2)), 'g-', 'LineWidth', 1.5);
        hold(h.ax12, 'on');
        plot(h.ax12, f(1:N/2), abs(X_fft(1:N/2)), 'm--', 'LineWidth', 1.2);

        % 标记峰值频率
        [peaks_dft, locs_dft] = findpeaks(abs(X_dft(1:N/2)), 'MinPeakHeight', max(abs(X_dft(1:N/2)))/10);
        [peaks_fft, locs_fft] = findpeaks(abs(X_fft(1:N/2)), 'MinPeakHeight', max(abs(X_fft(1:N/2)))/10);
        plot(h.ax12, f(locs_dft), peaks_dft, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        plot(h.ax12, f(locs_fft), peaks_fft, 'bd', 'MarkerSize', 8, 'LineWidth', 2);

        title(h.ax12, 'DFT与FFT频谱对比');
        xlabel(h.ax12, '频率 (Hz)'); ylabel(h.ax12, '幅度');
        xlim(h.ax12, [0, 600]); % 限制频率范围，突出主要频率成分
        grid(h.ax12, 'on');
        legend(h.ax12, 'DFT频谱', 'FFT频谱', 'DFT峰值', 'FFT峰值', 'Location', 'northeast');
        hold(h.ax12, 'off');

        % 子图3：DFT与FFT差异
        semilogy(h.ax13, f(1:N/2), diff(1:N/2), 'k', 'LineWidth', 1.5);
        title(h.ax13, 'DFT与FFT差异（对数坐标）');
        xlabel(h.ax13, '频率 (Hz)'); ylabel(h.ax13, '差异幅度');
        xlim(h.ax13, [0, 600]);
        grid(h.ax13, 'on');

        % 子图4：性能对比
        bar(h.ax14, [dft_time, fft_time]);
        set(h.ax14, 'XTickLabel', {'DFT', 'FFT'});
        ylabel(h.ax14, '计算时间 (秒)');
        title(h.ax14, '计算时间对比');
        grid(h.ax14, 'on');

        % ======================== 性能结果显示 ========================
        % 计算加速比并更新性能标签
        speed_ratio = dft_time/fft_time;
        perf_text = sprintf('DFT计算时间: %.4f秒 | FFT计算时间: %.4f秒 | FFT加速比: %.2f倍 | 最大差异: %.2e', ...
            dft_time, fft_time, speed_ratio, max(diff));
        h.performanceLabel.Text = perf_text;

        h.statusLabel.Text = sprintf('实验1完成！FFT加速比: %.2f倍', speed_ratio);
    end

%% ======================== 实验2：频率响应IFFT得到时域h[n] ========================
    function run_experiment2(h, fig_handle)
        % 隐藏其他面板，显示实验2面板
        h.panel1.Visible = 'off';
        h.panel3.Visible = 'off';
        h.panel2.Visible = 'on';

        h.statusLabel.Text = '正在运行实验2：频率响应IFFT得到时域h[n]...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验2：频率响应IFFT得到时域h[n]';
            '工程背景：在系统辨识中，经常通过频率响应获取系统的时域冲激响应';
            '2025年电赛G题发挥部分涉及通过幅频特性反演时域特性，这里进行简单的仿真说明';
            ' ';
            '实验内容：';
            '1. 创建理想低通滤波器的频率响应（截止频率200Hz）';
            '2. 通过IFFT从频域转换到时域，得到冲激响应h[n]';
            '3. 验证频率响应与时域冲激响应的对应关系';
            '4. 分析理想滤波器在时域的特性（sinc函数形状）';
            '5. 理解频域和时域之间的傅里叶变换关系'
            };

        % ======================== 参数设置 ========================
        N = 1024;           % FFT点数
        fs = 2000;          % 采样率
        f = (0:N-1)*(fs/N); % 频率轴
        t = (0:N-1)/fs;     % 时间轴

        % ======================== 频率响应设计 ========================
        % 创建理想低通滤波器的频率响应
        cutoff_freq = 200; % 截止频率200Hz
        H_freq = zeros(1, N);
        % 设置通带频率响应为1，阻带为0
        H_freq(1:ceil(cutoff_freq*N/fs)+1) = 1; % 正频率部分
        H_freq(end-ceil(cutoff_freq*N/fs)+1:end) = 1; % 负频率部分（对称）

        % ======================== 时域冲激响应计算 ========================
        % 通过IFFT从频域转换到时域
        h.performanceLabel.Text = '正在进行IFFT计算...';
        drawnow;
        h_time = myIFFT(H_freq, N); % 调用自定义IFFT函数
        h_time = real(h_time); % 取实部（理论上冲激响应应该是实数）

        % ======================== 图形更新 ========================
        % 子图1：频率响应
        plot(h.ax21, f, abs(H_freq), 'b', 'LineWidth', 2);
        title(h.ax21, '理想低通滤波器频率响应');
        xlabel(h.ax21, '频率 (Hz)'); ylabel(h.ax21, '幅度');
        grid(h.ax21, 'on');
        xlim(h.ax21, [0, fs/2]); % 只显示正频率部分
        hold(h.ax21, 'on');
        % 标记截止频率位置
        line(h.ax21, [cutoff_freq, cutoff_freq], [0, 1.2], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);
        legend(h.ax21, '频率响应', '截止频率', 'Location', 'northeast');
        hold(h.ax21, 'off');

        % 子图2：时域冲激响应
        plot(h.ax22, t, fftshift(h_time), 'r', 'LineWidth', 1.5);
        title(h.ax22, '时域冲激响应 h[n]');
        xlabel(h.ax22, '时间 (s)'); ylabel(h.ax22, '幅度');
        grid(h.ax22, 'on');

        % ======================== 性能结果显示 ========================
        h.performanceLabel.Text = sprintf('理想低通滤波器设计完成 | 截止频率: %dHz | 信号长度: %d点', cutoff_freq, N);
        h.statusLabel.Text = '实验2完成！成功从频率响应得到时域冲激响应';
    end

%% ======================== 实验3：卷积计算时间对比分析 ========================
    function run_experiment3(h, fig_handle)
        % 隐藏其他面板，显示实验3面板
        h.panel1.Visible = 'off';
        h.panel2.Visible = 'off';
        h.panel3.Visible = 'on';

        h.statusLabel.Text = '正在运行实验3：卷积计算时间对比分析...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验3：卷积计算时间对比分析（模式识别场景）';
            '工程背景：卷积运算在模式识别和信号匹配中有重要应用，分析基于FFT的卷积和直接卷积的性能差别';
            '数学原理：互相关运算（卷积的特殊形式）可用于寻找信号中的特定模式';
            ' ';
            '实验内容：';
            '1. 生成包含特定模式的主信号（衰减正弦波特征）';
            '2. 在含噪信号中使用直接卷积进行模式匹配';
            '3. 使用FFT卷积方法进行相同的模式匹配';
            '4. 对比两种方法的计算时间和匹配精度';
            '5. 分析不同卷积核长度下的性能临界点，对比理论和仿真结果的差异';
            };

        % ======================== 参数设置和信号生成 ========================
        fs = 1000; % 采样率1kHz
        t_total = 0:1/fs:2-1/fs; % 2秒时间向量
        N_total = length(t_total); % 总采样点数

        % 生成主信号
        f1 = 30; f2 = 120; f3 = 250; % 三个基础频率
        main_signal = sin(2*pi*f1*t_total) + 0.8*sin(2*pi*f2*t_total) + 0.5*sin(2*pi*f3*t_total);

        % 生成要匹配的模式
        % 使用衰减正弦波作为特征明显的模式
        pattern_start = 800;      % 模式在信号中的起始位置
        pattern_length = 300;     % 模式长度（卷积核大小）
        pattern_time_local = (0:pattern_length-1)/fs;
        % 衰减正弦波：80Hz正弦波乘以指数衰减，模拟实际系统中的瞬态响应
        pattern = sin(2*pi*80*pattern_time_local) .* exp(-pattern_time_local*10);

        % 将模式嵌入到主信号中
        % 增强模式特征便于检测
        main_signal(pattern_start:pattern_start+pattern_length-1) = ...
            main_signal(pattern_start:pattern_start+pattern_length-1) + 2*pattern;

        % 添加噪声
        noise_level = 0.5; % 噪声水平
        noisy_signal = main_signal + noise_level*randn(size(main_signal));

        % ======================== 直接卷积方法 ========================
        % 时域滑动窗口相关计算
        h.performanceLabel.Text = '正在进行直接卷积模式匹配计算...';
        drawnow;
        direct_start = tic; % 开始计时

        % 预分配相关结果数组
        corr_direct = zeros(1, length(noisy_signal) - pattern_length + 1);

        % 滑动窗口计算互相关
        for n = 1:length(corr_direct)
            % 提取当前窗口的信号段
            signal_segment = noisy_signal(n:n+pattern_length-1);
            % 计算互相关值（点积衡量相似度）
            corr_direct(n) = sum(signal_segment .* pattern);

            % 归一化处理
            % 消除信号幅度影响，提高鲁棒性
            energy_signal = sum(signal_segment.^2);   % 信号段能量
            energy_pattern = sum(pattern.^2);         % 模板能量

            if energy_signal > 0 && energy_pattern > 0
                % 归一化互相关：使相关值在[-1,1]范围内
                corr_direct(n) = corr_direct(n) / sqrt(energy_signal * energy_pattern);
            end
        end
        direct_time = toc(direct_start); % 记录直接卷积耗时

        % ======================== FFT卷积方法 ========================
        % 频域相关计算
        h.performanceLabel.Text = '正在进行FFT模式匹配计算...';
        drawnow;
        fft_start = tic;

        % 选择适当的FFT长度（避免循环卷积，使用线性卷积）
        N_fft = 2^nextpow2(length(noisy_signal) + pattern_length - 1); % 最小2的幂次长度

        % 对信号和模式进行补零（满足线性卷积要求）
        signal_padded = [noisy_signal, zeros(1, N_fft - length(noisy_signal))];
        pattern_padded = [pattern, zeros(1, N_fft - pattern_length)];

        % 计算FFT，转到频域
        X_signal = fft(signal_padded);
        X_pattern = fft(pattern_padded);

        % 使用共轭进行互相关（根据互相关定理）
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
        fft_time = toc(fft_start); % 记录FFT卷积耗时

        % ======================== 匹配位置检测 ========================
        % 寻找最大相关位置 - 峰值位置即为模式匹配位置
        [~, max_idx_direct] = max(abs(corr_direct));  % 直接卷积找到的峰值位置
        [~, max_idx_fft] = max(abs(corr_fft));        % FFT卷积找到的峰值位置

        % ======================== 不同卷积核长度性能对比 ========================
        h.performanceLabel.Text = '正在进行不同卷积核长度性能测试...';
        drawnow;

        % 定义测试的卷积核长度范围
        pattern_lengths = [16, 32, 64, 128, 256, 512, 1024];
        n_lengths = length(pattern_lengths);

        % 预分配结果存储数组
        direct_times = zeros(1, n_lengths);  % 直接卷积时间
        fft_times = zeros(1, n_lengths);     % FFT卷积时间
        speed_ratios = zeros(1, n_lengths);  % 加速比

        % 对每个卷积核长度进行性能测试
        for i = 1:n_lengths
            pattern_length_test = pattern_lengths(i);

            % 生成当前长度的卷积核（衰减正弦波）
            pattern_time_local = (0:pattern_length_test-1)/fs;
            pattern_test = sin(2*pi*80*pattern_time_local) .* exp(-pattern_time_local*5);

            % 直接卷积计时
            direct_start_test = tic;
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
            direct_times(i) = toc(direct_start_test);

            % FFT卷积计时
            fft_start_test = tic;
            N_fft_test = 2^nextpow2(N_total + pattern_length_test - 1);
            signal_padded_test = [noisy_signal, zeros(1, N_fft_test - N_total)];
            pattern_padded_test = [pattern_test, zeros(1, N_fft_test - pattern_length_test)];

            X_signal_test = fft(signal_padded_test);
            X_pattern_test = fft(pattern_padded_test);
            corr_fft_full_test = ifft(X_signal_test .* conj(X_pattern_test));
            corr_fft_test = corr_fft_full_test(1:N_total - pattern_length_test + 1);

            % 归一化
            for n = 1:length(corr_fft_test)
                signal_segment = noisy_signal(n:n+pattern_length_test-1);
                energy_signal = sum(signal_segment.^2);
                energy_pattern = sum(pattern_test.^2);
                if energy_signal > 0 && energy_pattern > 0
                    corr_fft_test(n) = corr_fft_test(n) / sqrt(energy_signal * energy_pattern);
                end
            end
            fft_times(i) = toc(fft_start_test);

            % 计算加速比
            if fft_times(i) > 0
                speed_ratios(i) = direct_times(i) / fft_times(i);
            else
                speed_ratios(i) = Inf; % 处理除零情况
            end
        end

        % ======================== 理论复杂度计算 ========================
        % 计算理论复杂度曲线用于对比分析
        N_signal = N_total;
        theory_direct = pattern_lengths * N_signal / 1e6;  % O(M*N) 归一化
        theory_fft = (N_signal + pattern_lengths) .* log2(N_signal + pattern_lengths) / 1e4; % O(LlogL) 归一化

        % ======================== 9个子图更新 ========================
        % 子图1：原始信号
        plot(h.ax31, t_total, main_signal, 'b', 'LineWidth', 1.5);
        title(h.ax31, '原始信号（包含模式）');
        xlabel(h.ax31, '时间 (s)'); ylabel(h.ax31, '幅度');
        grid(h.ax31, 'on');
        hold(h.ax31, 'on');
        % 标记模式开始和结束位置
        xline(h.ax31, t_total(pattern_start), 'r--', 'LineWidth', 1.5);
        xline(h.ax31, t_total(pattern_start+pattern_length-1), 'r--', 'LineWidth', 1.5);
        legend(h.ax31, '信号', '模式开始', '模式结束', 'Location', 'northeast', 'FontSize', 8);
        hold(h.ax31, 'off');

        % 子图2：含噪信号
        plot(h.ax32, t_total, noisy_signal, 'r', 'LineWidth', 1);
        title(h.ax32, '含噪声信号');
        xlabel(h.ax32, '时间 (s)'); ylabel(h.ax32, '幅度');
        grid(h.ax32, 'on');

        % 子图3：匹配模式
        pattern_time = t_total(pattern_start:pattern_start+pattern_length-1);
        plot(h.ax33, pattern_time, pattern, 'g', 'LineWidth', 2);
        title(h.ax33, '要匹配的模式');
        xlabel(h.ax33, '时间 (s)'); ylabel(h.ax33, '幅度');
        grid(h.ax33, 'on');

        % 子图4：互相关结果
        plot(h.ax34, 1:length(corr_direct), abs(corr_direct), 'b', 'LineWidth', 1.5);
        hold(h.ax34, 'on');
        plot(h.ax34, 1:length(corr_fft), abs(corr_fft), 'r--', 'LineWidth', 1.2);
        % 标记峰值位置
        plot(h.ax34, max_idx_direct, max(abs(corr_direct)), 'bo', 'MarkerSize', 6, 'LineWidth', 2);
        plot(h.ax34, max_idx_fft, max(abs(corr_fft)), 'ro', 'MarkerSize', 6, 'LineWidth', 2);
        % 标记实际位置
        xline(h.ax34, pattern_start, 'g--', 'LineWidth', 1.5);
        title(h.ax34, '互相关结果对比');
        xlabel(h.ax34, '采样点位置'); ylabel(h.ax34, '相关值');
        xlim(h.ax34, [pattern_start-200, pattern_start+200]); % 在模式位置附近显示
        grid(h.ax34, 'on');
        legend(h.ax34, '直接卷积', 'FFT卷积', '直接峰值', 'FFT峰值', '实际位置', ...
            'Location', 'northeast', 'FontSize', 7);
        hold(h.ax34, 'off');

        % 子图5：直接卷积匹配结果
        plot(h.ax35, t_total, noisy_signal, 'Color', [0.7, 0.7, 0.7], 'LineWidth', 0.5);
        hold(h.ax35, 'on');
        % 绘制实际模式位置
        plot(h.ax35, t_total(pattern_start:pattern_start+pattern_length-1), ...
            noisy_signal(pattern_start:pattern_start+pattern_length-1), 'g', 'LineWidth', 1.5);
        % 绘制检测到的模式位置
        if max_idx_direct + pattern_length - 1 <= length(noisy_signal)
            plot(h.ax35, t_total(max_idx_direct:max_idx_direct+pattern_length-1), ...
                noisy_signal(max_idx_direct:max_idx_direct+pattern_length-1), 'b--', 'LineWidth', 1.5);
        end
        title(h.ax35, '直接卷积匹配结果');
        xlabel(h.ax35, '时间 (s)'); ylabel(h.ax35, '幅度');
        % 限制显示范围，突出匹配区域
        xlim(h.ax35, [t_total(max(1,pattern_start-100)), t_total(min(length(t_total),pattern_start+pattern_length+100))]);
        legend(h.ax35, '含噪信号', '实际模式', '检测模式', 'Location', 'northeast', 'FontSize', 8);
        grid(h.ax35, 'on');
        hold(h.ax35, 'off');

        % 子图6：FFT匹配结果
        plot(h.ax36, t_total, noisy_signal, 'Color', [0.7, 0.7, 0.7], 'LineWidth', 0.5);
        hold(h.ax36, 'on');
        % 绘制实际模式位置
        plot(h.ax36, t_total(pattern_start:pattern_start+pattern_length-1), ...
            noisy_signal(pattern_start:pattern_start+pattern_length-1), 'g', 'LineWidth', 1.5);
        % 绘制检测到的模式位置
        if max_idx_fft + pattern_length - 1 <= length(noisy_signal)
            plot(h.ax36, t_total(max_idx_fft:max_idx_fft+pattern_length-1), ...
                noisy_signal(max_idx_fft:max_idx_fft+pattern_length-1), 'r--', 'LineWidth', 1.5);
        end
        title(h.ax36, 'FFT匹配结果');
        xlabel(h.ax36, '时间 (s)'); ylabel(h.ax36, '幅度');
        xlim(h.ax36, [t_total(max(1,pattern_start-100)), t_total(min(length(t_total),pattern_start+pattern_length+100))]);
        legend(h.ax36, '含噪信号', '实际模式', '检测模式', 'Location', 'northeast', 'FontSize', 8);
        grid(h.ax36, 'on');
        hold(h.ax36, 'off');

        % 子图7：计算时间对比
        semilogy(h.ax37, pattern_lengths, direct_times, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        hold(h.ax37, 'on');
        semilogy(h.ax37, pattern_lengths, fft_times, 'r-s', 'LineWidth', 1.5, 'MarkerSize', 4);

        % 标记当前使用的卷积核长度
        current_idx = find(pattern_lengths >= pattern_length, 1);
        if ~isempty(current_idx)
            plot(h.ax37, pattern_lengths(current_idx), direct_times(current_idx), 'bo', ...
                'MarkerSize', 8, 'LineWidth', 2);
            plot(h.ax37, pattern_lengths(current_idx), fft_times(current_idx), 'ro', ...
                'MarkerSize', 8, 'LineWidth', 2);
        end

        title(h.ax37, '计算时间对比（对数坐标）');
        xlabel(h.ax37, '卷积核长度'); ylabel(h.ax37, '计算时间 (秒)');
        grid(h.ax37, 'on');
        legend(h.ax37, '直接卷积', 'FFT卷积', '当前案例', 'Location', 'northwest', 'FontSize', 8);
        hold(h.ax37, 'off');

        % 子图8：加速比分析
        plot(h.ax38, pattern_lengths, speed_ratios, 'g-^', 'LineWidth', 1.5, 'MarkerSize', 4);
        title(h.ax38, 'FFT加速比分析');
        xlabel(h.ax38, '卷积核长度'); ylabel(h.ax38, '加速比 (直接卷积/FFT卷积)');
        hold(h.ax38, 'on');
        yline(h.ax38, 1, 'k--', 'LineWidth', 1.5, 'Label', '性能相等线'); % 标记性能相等线
        grid(h.ax38, 'on');

        legend(h.ax38, '加速比', '性能相等线',  'Location', 'northwest', 'FontSize', 8);
        hold(h.ax38, 'off');

        % 子图9：理论复杂度对比
        plot(h.ax39, pattern_lengths, theory_direct, 'b--', 'LineWidth', 1.5);
        hold(h.ax39, 'on');
        plot(h.ax39, pattern_lengths, theory_fft, 'r--', 'LineWidth', 1.5);
        title(h.ax39, '理论计算复杂度对比');
        xlabel(h.ax39, '卷积核长度 M'); ylabel(h.ax39, '归一化计算复杂度');
        grid(h.ax39, 'on');
        legend(h.ax39, '直接卷积 O(MN)', 'FFT卷积 O(LlogL)', 'Location', 'northwest', 'FontSize', 8);
        hold(h.ax39, 'off');

        % ======================== 性能分析和结果显示 ========================
        % 计算匹配误差
        error_direct = abs(max_idx_direct - pattern_start);
        error_fft = abs(max_idx_fft - pattern_start);
        speed_ratio = direct_time/fft_time;

        % 临界点分析
        crossover_points = find(speed_ratios > 1);
        if ~isempty(crossover_points)
            critical_length = pattern_lengths(crossover_points(1));
            critical_text = sprintf(' | 性能临界点: M=%d', critical_length);
        else
            critical_text = ' | 未找到明显临界点';
        end

        % 更新性能标签
        perf_text = sprintf(['直接卷积: %.4f秒 | FFT卷积: %.4f秒 | 加速比: %.2f倍 | ', ...
            '匹配误差 - 直接: %d点, FFT: %d点%s'], ...
            direct_time, fft_time, speed_ratio, error_direct, error_fft, critical_text);
        h.performanceLabel.Text = perf_text;

        h.statusLabel.Text = sprintf('实验3完成！FFT加速比: %.2f倍，9个子图显示完整分析结果', speed_ratio);
    end

%% ======================== 辅助函数定义 ========================
% 自定义DFT/FFT算法，便于理解算法原理

    function X = myDFT(x, N)
        % 自定义DFT实现 - 直接按照DFT公式计算
        % 输入: x - 时域信号, N - DFT点数
        % 输出: X - 频域信号（复数）
        % 算法复杂度: O(N²)

        X = zeros(1, N); % 预分配频域结果数组
        for k = 0:N-1    % 遍历每个频率点
            for n = 0:N-1 % 遍历每个时域点
                % DFT公式: X(k) = Σ x(n) * e^{-j2πkn/N}
                % 计算旋转因子并累加
                X(k+1) = X(k+1) + x(n+1) * exp(-1j*2*pi*k*n/N);
            end
        end
    end

    function X = myFFT(x, N)
        % 基2-FFT算法实现（迭代版本）- 按蝶形图结构
        % 输入: x - 时域信号（长度必须是2的幂次）, N - FFT点数
        % 输出: X - 频域信号
        % 算法复杂度: O(NlogN)

        % 输入验证 - 确保FFT点数是2的幂次
        if log2(N) ~= floor(log2(N))
            error('FFT点数必须是2的幂次');
        end

        % 位反转置换 - FFT算法的第一步
        x = bit_reversal(x, N);

        % 迭代计算FFT - 按蝶形图结构分阶段计算
        for stage = 1:log2(N)
            span = 2^stage;        % 当前阶段的蝶形跨度
            half_span = span/2;    % 蝶形的一半跨度

            % 遍历每个蝶形组
            for k = 0:span:N-1
                % 遍历每个蝶形对
                for n = 0:half_span-1
                    % 计算旋转因子
                    W = exp(-1j*2*pi*n/span);

                    % 蝶形运算 - FFT的核心计算
                    top = x(k+n+1) + W * x(k+n+half_span+1);
                    bottom = x(k+n+1) - W * x(k+n+half_span+1);

                    % 更新结果
                    x(k+n+1) = top;
                    x(k+n+half_span+1) = bottom;
                end
            end
        end

        X = x; % 返回FFT结果
    end

    function x = myIFFT(X, N)
        % 自定义IFFT实现 - 利用FFT计算IFFT
        % 输入: X - 频域信号, N - IFFT点数
        % 输出: x - 时域信号
        % 原理: x(n) = (1/N) * Σ X(k) * e^{j2πkn/N}

        % 对频域信号取共轭
        X_conj = conj(X);
        % 计算FFT（使用共轭信号）
        x_conj = myFFT(X_conj, N);
        % 取共轭并除以N得到时域信号
        x = conj(x_conj) / N;
    end

    function x = bit_reversal(x, N)
        % 位反转置换函数 - FFT算法的预处理步骤
        % 输入: x - 原始序列, N - 序列长度
        % 输出: x - 位反转后的序列
        % 功能: 将索引的二进制位反转，实现数据重排

        n_bits = log2(N); % 计算需要的位数
        indices = 0:N-1;  % 原始索引

        % 生成位反转索引
        % 将每个索引的二进制位反转
        rev_indices = bin2dec(fliplr(dec2bin(indices, n_bits)));

        % 应用位反转置换
        x = x(rev_indices+1);
    end

end

%% 运行UI界面
FFT_signal_processing_ui();