function IIR_Filter_Experiments_Platform()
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

% 创建主窗口
fig = uifigure('Name', 'DSP课程演示实验：IIR滤波器设计综合实验平台', 'Position', [100 50 1400 1000]);

% 标题
uilabel(fig, 'Text', 'IIR滤波器设计综合实验平台', ...
    'Position', [450 950 500 40], ...
    'FontSize', 24, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

% 实验选择按钮
btn1 = uibutton(fig, 'Text', '实验1：数字幅频均衡', ...
    'Position', [300 900 300 35], 'FontSize', 12);
btn2 = uibutton(fig, 'Text', '实验2：音效处理', ...
    'Position', [650 900 300 35], 'FontSize', 12);

% 状态显示
statusLabel = uilabel(fig, 'Text', '请选择实验开始', ...
    'Position', [50 860 1300 30], ...
    'FontSize', 14, 'FontColor', [0 0.5 0]);

% 创建图形显示区域
% 实验1图形区域
panel1 = uipanel(fig, 'Title', '实验1：数字幅频均衡结果', 'Position', [50 390 1300 500], 'Visible', 'off');
ax11 = uiaxes(panel1, 'Position', [50 270 600 200]);  % 频率响应对比
ax12 = uiaxes(panel1, 'Position', [700 270 600 200]); % 均衡效果
ax13 = uiaxes(panel1, 'Position', [50 20 600 200]);   % 零极点图
ax14 = uiaxes(panel1, 'Position', [700 20 600 200]);  % 时域信号

% 实验2图形区域
panel2 = uipanel(fig, 'Title', '实验2：音效处理结果', 'Position', [50 390 1300 500], 'Visible', 'off');
ax21 = uiaxes(panel2, 'Position', [50 270 600 200]);  % 原始音频
ax22 = uiaxes(panel2, 'Position', [700 270 600 200]); % 处理后音频
ax23 = uiaxes(panel2, 'Position', [50 20 600 200]);   % 滤波器频率响应
ax24 = uiaxes(panel2, 'Position', [700 20 600 200]);  % 频谱对比

% 参数控制区域
paramPanel = uipanel(fig, 'Title', '音效参数控制', 'Position', [50 320 1300 50], 'Visible', 'off');

% 实验2参数 - 六个音效按钮（包括原始音频）
originalBtn = uibutton(paramPanel, 'Text', '原始音频', 'Position', [50 5 120 20], 'Visible', 'off');
bassBoostBtn = uibutton(paramPanel, 'Text', '低音增强', 'Position', [190 5 120 20], 'Visible', 'off');
trebleBoostBtn = uibutton(paramPanel, 'Text', '高音增强', 'Position', [330 5 120 20], 'Visible', 'off');
bassCutBtn = uibutton(paramPanel, 'Text', '低音切除', 'Position', [470 5 120 20], 'Visible', 'off');
trebleCutBtn = uibutton(paramPanel, 'Text', '高音切除', 'Position', [610 5 120 20], 'Visible', 'off');
notchBtn = uibutton(paramPanel, 'Text', '带阻滤波', 'Position', [750 5 120 20], 'Visible', 'off');

% 音频控制按钮区域
audioPanel = uipanel(fig, 'Title', '音频控制', 'Position', [50 270 1300 50]);
playBtn = uibutton(audioPanel, 'Text', '播放音频', 'Position', [50 5 120 20], 'Visible', 'off');
fileBtn = uibutton(audioPanel, 'Text', '重新加载音频', 'Position', [200 5 120 20], 'Visible', 'off');

% 实验说明区域
infoPanel = uipanel(fig, 'Title', '实验说明', 'Position', [50 50 1300 200]);
infoText = uitextarea(infoPanel, 'Position', [20 10 1260 160], ...
    'Value', {'请选择上方的实验按钮开始...'});

% 存储实验数据和图形句柄
exp_data = struct();
current_audio_mode = 'original'; % 当前音频模式

% 创建图形句柄结构体
handles = struct();
handles.ax11 = ax11; handles.ax12 = ax12; handles.ax13 = ax13; handles.ax14 = ax14;
handles.ax21 = ax21; handles.ax22 = ax22; handles.ax23 = ax23; handles.ax24 = ax24;
handles.panel1 = panel1; handles.panel2 = panel2;
handles.playBtn = playBtn; handles.fileBtn = fileBtn;
handles.statusLabel = statusLabel; handles.infoText = infoText;
handles.paramPanel = paramPanel;
handles.originalBtn = originalBtn; handles.bassBoostBtn = bassBoostBtn; 
handles.trebleBoostBtn = trebleBoostBtn; handles.bassCutBtn = bassCutBtn; 
handles.trebleCutBtn = trebleCutBtn; handles.notchBtn = notchBtn;

% 使用应用数据存储exp_data
setappdata(fig, 'exp_data', exp_data);
setappdata(fig, 'current_audio_mode', current_audio_mode);

% 按钮回调函数
btn1.ButtonPushedFcn = @(src,event) run_experiment1(handles, fig);
btn2.ButtonPushedFcn = @(src,event) run_experiment2(handles, fig);

% 音效按钮回调
originalBtn.ButtonPushedFcn = @(src,event) apply_fixed_effect(handles, fig, 'original');
bassBoostBtn.ButtonPushedFcn = @(src,event) apply_fixed_effect(handles, fig, 'bass_boost');
trebleBoostBtn.ButtonPushedFcn = @(src,event) apply_fixed_effect(handles, fig, 'treble_boost');
bassCutBtn.ButtonPushedFcn = @(src,event) apply_fixed_effect(handles, fig, 'bass_cut');
trebleCutBtn.ButtonPushedFcn = @(src,event) apply_fixed_effect(handles, fig, 'treble_cut');
notchBtn.ButtonPushedFcn = @(src,event) apply_fixed_effect(handles, fig, 'notch');

% 播放按钮回调
playBtn.ButtonPushedFcn = @(src,event) play_current_audio(fig);
fileBtn.ButtonPushedFcn = @(src,event) load_audio_file(handles, fig);

%% ======================== 实验1：数字幅频均衡 ========================
    function run_experiment1(h, fig_handle)
        % 隐藏其他面板，显示实验1面板
        h.panel2.Visible = 'off';
        h.panel1.Visible = 'on';
        h.paramPanel.Visible = 'off';
        
        % 隐藏实验1的音频播放按钮
        h.playBtn.Visible = 'off';
        h.fileBtn.Visible = 'off';
        
        h.statusLabel.Text = '正在运行实验1：数字幅频均衡...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验1：数字幅频均衡功率放大器';
            '工程背景：实际音频系统中功率放大器存在频率响应不平坦问题，通过设计反向IIR滤波器补偿失真';
            '数学原理：H_eq(f) = 1 / H_distortion(f)，在频域设计均衡滤波器';
            ' ';
            '步骤：';
            '1. 模拟功率放大器的频率失真特性（低频衰减、高频衰减、中频谐振）';
            '2. 使用yulewalk方法设计10阶IIR均衡滤波器';
            '3. 验证均衡效果，分析频域和时域特性';
            '4. 检查滤波器稳定性（零极点分布）';
            '5. 评估均衡前后的性能改善';
            ' ';
            '参数设置：滤波器阶数=10，采样率=44.1kHz'
            };

        % 运行均衡实验
        fs = 44100;
        
        % 模拟失真系统的频率响应
        f = logspace(1, log10(20000), 500);
        distortion_response = ones(size(f));
        
        % 低频衰减：模拟电源滤波和耦合电容的影响
        distortion_response(f < 100) = 0.7 + 0.3*(f(f<100)/100);
        distortion_response(f > 10000) = 0.6 + 0.4*((f(f>10000)-10000)/(20000-10000));
        
        % 中频提升：模拟谐振电路和反馈网络的影响
        mid_boost = ones(size(f));
        mid_boost((f >= 500) & (f <= 2000)) = 1.4;
        mid_peak = 1 + 0.5 * exp(-((f-1200)/300).^2);
        mid_boost = mid_boost .* mid_peak;
        distortion_response = distortion_response .* mid_boost;
        
        % 添加谐振峰模拟实际系统的谐振
        resonant_peaks = 1 + 0.3 * exp(-((f-800)/200).^2) + 0.2 * exp(-((f-3000)/500).^2);
        distortion_response = distortion_response .* resonant_peaks;
        
        % 添加随机波动模拟元件容差
        random_variation = 1 + 0.05 * sin(2*pi*f/800) + 0.03 * cos(2*pi*f/2000);
        distortion_response = distortion_response .* random_variation;

        % 设计IIR均衡滤波器
        target_response = 1 ./ distortion_response;
        N = 10; % 固定阶数
        [b_iir, a_iir] = yulewalk(N, [0, f/(fs/2), 1], [1, target_response, target_response(end)]);
        
        % 计算频率响应
        [Hz_iir, f_iir] = freqz(b_iir, a_iir, 1024, fs);
        total_response = abs(Hz_iir) .* interp1(f, distortion_response, f_iir, 'linear', 'extrap');
        
        % 时域仿真验证
        t = 0:1/fs:0.1;
        % 生成多频测试信号用于听觉评估
        test_signal = 0.3*sin(2*pi*100*t) + 0.4*sin(2*pi*1000*t) + ...
                     0.2*sin(2*pi*5000*t) + 0.1*sin(2*pi*15000*t);
        test_signal = test_signal / max(abs(test_signal));
        
        % 通过失真系统
        distorted_signal = filter(b_iir, a_iir, test_signal);
        % 通过均衡滤波器
        equalized_signal = filter(b_iir, a_iir, distorted_signal);
        
        % 性能指标计算
        ripple_before = max(20*log10(distortion_response)) - min(20*log10(distortion_response));
        ripple_after = max(20*log10(total_response)) - min(20*log10(total_response));
        improvement = ripple_before - ripple_after;
        
        % 更新图形
        % 频率响应对比
        plot(h.ax11, f, 20*log10(distortion_response), 'r-', 'LineWidth', 3);
        hold(h.ax11, 'on');
        plot(h.ax11, f_iir, 20*log10(abs(Hz_iir)), 'b-', 'LineWidth', 2);
        plot(h.ax11, f_iir, 20*log10(total_response), 'g-', 'LineWidth', 2);
        xlabel(h.ax11, '频率 (Hz)'); ylabel(h.ax11, '幅度 (dB)');
        title(h.ax11, 'IIR幅频均衡系统频率响应');
        legend(h.ax11, '失真系统', 'IIR均衡滤波器', '级联系统', 'Location', 'best');
        grid(h.ax11, 'on'); xlim(h.ax11, [20, 20000]); ylim(h.ax11, [-15, 10]);
        text(h.ax11, 100, 8, sprintf('改善: %.1f dB', improvement), 'BackgroundColor', 'white');
        hold(h.ax11, 'off');
        
        % 均衡效果
        plot(h.ax12, f, 20*log10(distortion_response), 'r-', 'LineWidth', 2);
        hold(h.ax12, 'on');
        plot(h.ax12, f_iir, 20*log10(total_response), 'g-', 'LineWidth', 2);
        plot(h.ax12, [20, 20000], [0, 0], 'k--', 'LineWidth', 1);
        xlabel(h.ax12, '频率 (Hz)'); ylabel(h.ax12, '幅度 (dB)');
        title(h.ax12, '均衡效果对比');
        legend(h.ax12, '均衡前', '均衡后', '理想平坦响应', 'Location', 'best');
        grid(h.ax12, 'on'); xlim(h.ax12, [20, 20000]); ylim(h.ax12, [-8, 8]);
        hold(h.ax12, 'off');
        
        % 修复零极点图绘制
        axes(h.ax13); % 确保切换到正确的坐标轴
        
        % 获取零极点
        [z, p, k] = tf2zp(b_iir, a_iir);
        
        % 清空坐标轴
        cla(h.ax13);
        
        % 绘制单位圆
        theta = linspace(0, 2*pi, 100);
        x_unit = cos(theta);
        y_unit = sin(theta);
        plot(h.ax13, x_unit, y_unit, 'k--', 'LineWidth', 1);
        hold(h.ax13, 'on');
        
        % 绘制零点
        if ~isempty(z)
            plot(h.ax13, real(z), imag(z), 'bo', 'MarkerSize', 8, 'LineWidth', 2, 'MarkerFaceColor', 'b');
        end
        
        % 绘制极点
        if ~isempty(p)
            plot(h.ax13, real(p), imag(p), 'rx', 'MarkerSize', 10, 'LineWidth', 3);
        end
        
        hold(h.ax13, 'off');
        
        % 设置坐标轴属性
        axis(h.ax13, 'equal');
        grid(h.ax13, 'on');
        title(h.ax13, 'IIR均衡滤波器零极点图');
        xlabel(h.ax13, '实部');
        ylabel(h.ax13, '虚部');
        
        % 添加图例
        if ~isempty(z) && ~isempty(p)
            legend(h.ax13, '单位圆', '零点', '极点', 'Location', 'best');
        elseif ~isempty(z)
            legend(h.ax13, '单位圆', '零点', 'Location', 'best');
        elseif ~isempty(p)
            legend(h.ax13, '单位圆', '极点', 'Location', 'best');
        else
            legend(h.ax13, '单位圆', 'Location', 'best');
        end
        
        % 稳定性检查
        if isstable(b_iir, a_iir)
            stability_text = '系统稳定';
            color = 'green';
        else
            stability_text = '系统不稳定';
            color = 'red';
        end
        text(h.ax13, 0.05, 0.95, stability_text, 'Units', 'normalized', ...
             'Color', color, 'FontSize', 12, 'FontWeight', 'bold', ...
             'BackgroundColor', 'white', 'HorizontalAlignment', 'left');
        
        % 时域信号对比
        time_segment = 1:min(1000, length(test_signal));
        plot(h.ax14, t(time_segment), test_signal(time_segment), 'b-', 'LineWidth', 1);
        hold(h.ax14, 'on');
        plot(h.ax14, t(time_segment), equalized_signal(time_segment), 'r-', 'LineWidth', 1);
        xlabel(h.ax14, '时间 (s)'); ylabel(h.ax14, '幅度');
        title(h.ax14, '时域信号对比');
        legend(h.ax14, '原始信号', '均衡后信号', 'Location', 'best');
        grid(h.ax14, 'on');
        hold(h.ax14, 'off');
        
        h.statusLabel.Text = sprintf('实验1完成！均衡改善: %.1f dB', improvement);
    end

%% ======================== 实验2：音效处理 ========================
    function run_experiment2(h, fig_handle)
        % 隐藏其他面板，显示实验2面板
        h.panel1.Visible = 'off';
        h.panel2.Visible = 'on';
        h.paramPanel.Visible = 'on';

        % 显示实验2的音频播放按钮
        h.playBtn.Visible = 'on';
        h.fileBtn.Visible = 'on';
        
        % 显示六个音效按钮
        h.originalBtn.Visible = 'on';
        h.bassBoostBtn.Visible = 'on';
        h.trebleBoostBtn.Visible = 'on';
        h.bassCutBtn.Visible = 'on';
        h.trebleCutBtn.Visible = 'on';
        h.notchBtn.Visible = 'on';

        h.statusLabel.Text = '正在运行实验2：音效处理...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验2：音效处理与频段控制';
            '工程背景：音频处理中需要对不同频段进行增强或衰减，如低音增强、高音提升等';
            '数学原理：使用IIR滤波器实现 shelf 滤波器和参量均衡器';
            ' ';
            '步骤：';
            '1. 自动加载welcome.wav音频文件';
            '2. 点击下方按钮选择不同的音效类型';
            '3. 应用滤波器处理音频信号';
            '4. 对比处理前后的时域波形和频谱';
            '5. 试听处理效果';
            ' ';
            '音效类型：';
            '  - 原始音频：不应用任何效果';
            '  - 低音增强：提升200Hz以下频段';
            '  - 高音增强：提升4kHz以上频段'; 
            '  - 低音切除：切除150Hz以下频段';
            '  - 高音切除：切除5kHz以上频段';
            '  - 带阻滤波：陷波1kHz频段'
            };

        % 自动加载welcome.wav文件
        load_audio_file(h, fig_handle);
    end

    function load_audio_file(h, fig_handle)
        audio_file = 'welcome.wav';
        if exist(audio_file, 'file') == 2
            h.statusLabel.Text = sprintf('正在加载音频文件: %s', audio_file);
            drawnow;
            
            % 加载音频文件
            try
                [signal, fs] = audioread(audio_file);
                
                % 如果是立体声，转换为单声道
                if size(signal, 2) > 1
                    signal = mean(signal, 2);
                end

                % 归一化音频
                signal = signal / max(abs(signal));

                % 如果音频太长，截取前10秒用于演示
                max_duration = 10; % 最大演示时长10秒
                max_samples = min(length(signal), max_duration * fs);
                signal = signal(1:max_samples);

                % 存储音频数据
                exp_data = getappdata(fig_handle, 'exp_data');
                exp_data.loaded_audio = signal;
                exp_data.loaded_fs = fs;
                exp_data.use_loaded_audio = true;
                exp_data.original_audio = signal; % 设置原始音频
                exp_data.processed_audio = signal; % 初始时处理音频等于原始音频
                exp_data.fs = fs;
                setappdata(fig_handle, 'exp_data', exp_data);
                
                % 设置当前音频模式为原始音频
                setappdata(fig_handle, 'current_audio_mode', 'original');

                h.statusLabel.Text = sprintf('音频加载成功: 采样率 = %d Hz, 时长 = %.2f 秒', ...
                    fs, length(signal)/fs);
                
                % 显示原始音频图形
                update_audio_display(h, fig_handle);
                
            catch ME
                msgbox(['加载音频文件时出错: ' ME.message], '错误', 'error');
                h.statusLabel.Text = '音频文件加载失败，请检查welcome.wav文件';
            end
        else
            msgbox(sprintf('未找到音频文件: %s\n请确保welcome.wav文件在当前目录', audio_file), '文件未找到', 'warn');
            h.statusLabel.Text = '未找到welcome.wav文件';
        end
    end

    function apply_fixed_effect(h, fig_handle, effect_type)
        exp_data = getappdata(fig_handle, 'exp_data');
        
        % 检查是否有加载的音频
        if ~isfield(exp_data, 'use_loaded_audio') || ~exp_data.use_loaded_audio
            h.statusLabel.Text = '请先加载音频文件';
            return;
        end
        
        original_signal = exp_data.loaded_audio;
        fs = exp_data.loaded_fs;
        
        % 根据选择的音效类型设计固定参数的滤波器
        switch effect_type
            case 'original'
                % 原始音频：不应用任何滤波器
                processed_signal = original_signal;
                title_suffix = ' (原始音频)';
                setappdata(fig_handle, 'current_audio_mode', 'original');
                
            case 'bass_boost'
                % 低音增强：20dB @ 200Hz
                [b, a] = design_bass_shelf(20, 200, fs);
                processed_signal = filter(b, a, original_signal);
                title_suffix = ' (低音增强 12dB @ 200Hz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'treble_boost'
                % 高音增强：20dB @ 4000Hz
                [b, a] = design_treble_shelf(20, 4000, fs);
                processed_signal = filter(b, a, original_signal);
                title_suffix = ' (高音增强 10dB @ 4kHz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'bass_cut'
                % 低音切除：150Hz高通
                [b, a] = butter(4, 150/(fs/2), 'high');
                processed_signal = filter(b, a, original_signal);
                title_suffix = ' (低音切除 < 150Hz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'treble_cut'
                % 高音切除：5000Hz低通
                [b, a] = butter(4, 5000/(fs/2), 'low');
                processed_signal = filter(b, a, original_signal);
                title_suffix = ' (高音切除 > 5kHz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'notch'
                % 带阻滤波：250Hz陷波
                [b, a] = iirnotch(250/(fs/2), 500/(fs/2));
                processed_signal = filter(b, a, original_signal);
                title_suffix = ' (250Hz陷波滤波)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
        end
        
        % 确保信号在合理范围内
        if max(abs(processed_signal)) > 0
            processed_signal = processed_signal / max(abs(processed_signal));
        end
        
        % 存储音频数据
        exp_data.processed_audio = processed_signal;
        setappdata(fig_handle, 'exp_data', exp_data);
        
        % 更新显示
        if strcmp(effect_type, 'original')
            update_audio_display(h, fig_handle);
        else
            update_effect_display(h, fig_handle, b, a, title_suffix);
        end
        
        h.statusLabel.Text = sprintf('音效处理完成: %s', title_suffix);
    end

    function update_audio_display(h, fig_handle)
        exp_data = getappdata(fig_handle, 'exp_data');
        
        if ~isfield(exp_data, 'use_loaded_audio') || ~exp_data.use_loaded_audio
            return;
        end
        
        original_signal = exp_data.loaded_audio;
        fs = exp_data.loaded_fs;
        
        % 计算频谱
        N_fft = min(4096, length(original_signal));
        [P_original, f] = pwelch(original_signal, hann(N_fft), N_fft/2, N_fft, fs);
        
        % 更新图形
        t_axis = (0:length(original_signal)-1) / fs;
        
        % 原始音频 - 显示前3秒
        display_samples = min(length(original_signal), 3*fs);
        plot(h.ax21, t_axis(1:display_samples), original_signal(1:display_samples), 'b', 'LineWidth', 1);
        title(h.ax21, '原始音频信号 (welcome.wav)');
        xlabel(h.ax21, '时间 (s)'); ylabel(h.ax21, '幅度');
        grid(h.ax21, 'on');
        xlim(h.ax21, [0, t_axis(display_samples)]);
        ylim(h.ax21, [-1, 1]);
        
        % 处理后音频 - 显示原始音频（无处理）
        plot(h.ax22, t_axis(1:display_samples), original_signal(1:display_samples), 'b', 'LineWidth', 1);
        title(h.ax22, '处理后音频信号 (原始音频)');
        xlabel(h.ax22, '时间 (s)'); ylabel(h.ax22, '幅度');
        grid(h.ax22, 'on');
        xlim(h.ax22, [0, t_axis(display_samples)]);
        ylim(h.ax22, [-1, 1]);
        
        % 清空滤波器响应和频谱对比图形
        cla(h.ax23);
        cla(h.ax24);
        
        title(h.ax23, '滤波器频率响应 (无滤波器)');
        xlabel(h.ax23, '频率 (Hz)'); ylabel(h.ax23, '幅度 (dB)');
        grid(h.ax23, 'on');
        
        % 频谱显示
        semilogx(h.ax24, f, 10*log10(P_original), 'b-', 'LineWidth', 1.5);
        title(h.ax24, '原始音频频谱');
        xlabel(h.ax24, '频率 (Hz)'); ylabel(h.ax24, '功率谱密度 (dB/Hz)');
        grid(h.ax24, 'on');
        xlim(h.ax24, [20, 20000]);
        
        drawnow;
    end

    function update_effect_display(h, fig_handle, b, a, title_suffix)
        exp_data = getappdata(fig_handle, 'exp_data');
        
        original_signal = exp_data.original_audio;
        processed_signal = exp_data.processed_audio;
        fs = exp_data.fs;
        
        % 计算频谱
        N_fft = min(4096, length(original_signal));
        [P_original, f] = pwelch(original_signal, hann(N_fft), N_fft/2, N_fft, fs);
        [P_processed, ~] = pwelch(processed_signal, hann(N_fft), N_fft/2, N_fft, fs);
        
        % 更新图形
        t_axis = (0:length(original_signal)-1) / fs;
        
        % 处理后音频 - 显示前3秒
        display_samples = min(length(processed_signal), 3*fs);
        plot(h.ax22, t_axis(1:display_samples), processed_signal(1:display_samples), 'r', 'LineWidth', 1);
        title(h.ax22, ['处理后音频信号' title_suffix]);
        xlabel(h.ax22, '时间 (s)'); ylabel(h.ax22, '幅度');
        grid(h.ax22, 'on');
        xlim(h.ax22, [0, t_axis(display_samples)]);
        ylim(h.ax22, [-1, 1]);
        
        % 滤波器频率响应
        [H, f_filter] = freqz(b, a, 1024, fs);
        plot(h.ax23, f_filter, 20*log10(abs(H)), 'g-', 'LineWidth', 2);
        title(h.ax23, '音效滤波器频率响应');
        xlabel(h.ax23, '频率 (Hz)'); ylabel(h.ax23, '幅度 (dB)');
        grid(h.ax23, 'on');
        xlim(h.ax23, [20, 20000]);
        
        % 频谱对比
        semilogx(h.ax24, f, 10*log10(P_original), 'b-', 'LineWidth', 1.5);
        hold(h.ax24, 'on');
        semilogx(h.ax24, f, 10*log10(P_processed), 'r-', 'LineWidth', 1.5);
        title(h.ax24, '处理前后频谱对比');
        xlabel(h.ax24, '频率 (Hz)'); ylabel(h.ax24, '功率谱密度 (dB/Hz)');
        legend(h.ax24, '原始信号', '处理后信号', 'Location', 'best');
        grid(h.ax24, 'on');
        xlim(h.ax24, [20, 20000]);
        hold(h.ax24, 'off');
        
        drawnow;
    end

%% ======================== 音频播放函数 ========================
    function play_current_audio(fig_handle)
        % 从应用数据获取当前音频模式
        current_audio_mode = getappdata(fig_handle, 'current_audio_mode');
        exp_data = getappdata(fig_handle, 'exp_data');
        
        if strcmp(current_audio_mode, 'original')
            audio_data = exp_data.original_audio;
        else
            audio_data = exp_data.processed_audio;
        end
        
        fs = exp_data.fs;
        
        if isempty(audio_data)
            msgbox('请先加载音频文件！', '警告', 'warn');
            return;
        end

        play_audio(audio_data, fs);
    end

    function play_audio(audio_data, fs)
        if isempty(audio_data)
            msgbox('没有可播放的音频数据！', '警告', 'warn');
            return;
        end

        % 确保音频数据是列向量
        if size(audio_data, 1) == 1
            audio_data = audio_data';
        end

        % 归一化音频数据
        if max(abs(audio_data)) > 0
            audio_data = audio_data / max(abs(audio_data));
        end

        try
            sound(audio_data, fs);
        catch ME
            msgbox(['播放音频时出错: ' ME.message], '错误', 'error');
        end
    end

%% ======================== 辅助函数 ========================
    function [b, a] = design_bass_shelf(gain_db, fc, fs)
        % 低音 shelf 滤波器设计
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
        % 高音 shelf 滤波器设计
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

end

%% 运行UI界面
IIR_Filter_Experiments_Platform();