function FIR_Filter_Experiments_Platform()
%% FIR滤波器设计综合实验平台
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

% 创建主窗口
fig = uifigure('Name', 'DSP课程演示实验：FIR滤波器设计综合实验平台', 'Position', [100 50 1400 1000]);

% 标题
uilabel(fig, 'Text', 'FIR滤波器设计综合实验平台', ...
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
panel1 = uipanel(fig, 'Title', '实验1：FIR数字幅频均衡结果', 'Position', [50 390 1300 500], 'Visible', 'off');
ax11 = uiaxes(panel1, 'Position', [50 270 600 200]);  % 频率响应对比
ax12 = uiaxes(panel1, 'Position', [700 270 600 200]); % 均衡效果
ax13 = uiaxes(panel1, 'Position', [50 20 600 200]);   % 相位响应
ax14 = uiaxes(panel1, 'Position', [700 20 600 200]);  % 时域信号

% 实验2图形区域
panel2 = uipanel(fig, 'Title', '实验2：FIR音效处理结果', 'Position', [50 390 1300 500], 'Visible', 'off');
ax21 = uiaxes(panel2, 'Position', [50 270 600 200]);  % 原始音频
ax22 = uiaxes(panel2, 'Position', [700 270 600 200]); % 处理后音频
ax23 = uiaxes(panel2, 'Position', [50 20 600 200]);   % 滤波器频率响应
ax24 = uiaxes(panel2, 'Position', [700 20 600 200]);  % 频谱对比

% 参数控制区域
paramPanel = uipanel(fig, 'Title', 'FIR音效参数控制', 'Position', [50 320 1300 50], 'Visible', 'off');

% 实验2参数 - 六个音效按钮
originalBtn = uibutton(paramPanel, 'Text', '原始音频', 'Position', [50 5 120 20], 'Visible', 'off');
lowpassBtn = uibutton(paramPanel, 'Text', '低通滤波', 'Position', [190 5 120 20], 'Visible', 'off');
highpassBtn = uibutton(paramPanel, 'Text', '高通滤波', 'Position', [330 5 120 20], 'Visible', 'off');
bandpassBtn = uibutton(paramPanel, 'Text', '带通滤波', 'Position', [470 5 120 20], 'Visible', 'off');
equalizerBtn = uibutton(paramPanel, 'Text', '多频段均衡', 'Position', [610 5 120 20], 'Visible', 'off');
bandstopBtn = uibutton(paramPanel, 'Text', '带阻滤波', 'Position', [750 5 120 20], 'Visible', 'off');

% 滤波器阶数控制
filterOrderPanel = uipanel(fig, 'Title', 'FIR滤波器参数', 'Position', [50 320 1300 50], 'Visible', 'off');
orderLabel = uilabel(filterOrderPanel, 'Text', '滤波器阶数:', 'Position', [50 5 80 20], 'Visible', 'off');
orderEdit = uieditfield(filterOrderPanel, 'numeric', 'Position', [140 5 80 20], 'Value', 256, 'Visible', 'off');
applyOrderBtn = uibutton(filterOrderPanel, 'Text', '应用阶数', 'Position', [240 5 100 20], 'Visible', 'off');

% 音频控制按钮区域
audioPanel = uipanel(fig, 'Title', '音频控制', 'Position', [50 270 1300 40]);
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
handles.paramPanel = paramPanel; handles.filterOrderPanel = filterOrderPanel;
handles.originalBtn = originalBtn; handles.lowpassBtn = lowpassBtn; 
handles.highpassBtn = highpassBtn; handles.bandpassBtn = bandpassBtn;
handles.equalizerBtn = equalizerBtn; handles.bandstopBtn = bandstopBtn;
handles.orderEdit = orderEdit; handles.applyOrderBtn = applyOrderBtn;

% 使用应用数据存储exp_data
setappdata(fig, 'exp_data', exp_data);
setappdata(fig, 'current_audio_mode', current_audio_mode);
setappdata(fig, 'fir_order', 256); % 默认FIR滤波器阶数

% 按钮回调函数
btn1.ButtonPushedFcn = @(src,event) run_experiment1(handles, fig);
btn2.ButtonPushedFcn = @(src,event) run_experiment2(handles, fig);

% 音效按钮回调
originalBtn.ButtonPushedFcn = @(src,event) apply_fir_effect(handles, fig, 'original');
lowpassBtn.ButtonPushedFcn = @(src,event) apply_fir_effect(handles, fig, 'lowpass');
highpassBtn.ButtonPushedFcn = @(src,event) apply_fir_effect(handles, fig, 'highpass');
bandpassBtn.ButtonPushedFcn = @(src,event) apply_fir_effect(handles, fig, 'bandpass');
equalizerBtn.ButtonPushedFcn = @(src,event) apply_fir_effect(handles, fig, 'equalizer');
bandstopBtn.ButtonPushedFcn = @(src,event) apply_fir_effect(handles, fig, 'bandstop');

% 播放按钮回调
playBtn.ButtonPushedFcn = @(src,event) play_current_audio(fig);
fileBtn.ButtonPushedFcn = @(src,event) load_audio_file(handles, fig);
applyOrderBtn.ButtonPushedFcn = @(src,event) update_fir_order(handles, fig);

%% ======================== 实验1：FIR数字幅频均衡 ========================
    function run_experiment1(h, fig_handle)
        % 隐藏其他面板，显示实验1面板
        h.panel2.Visible = 'off';
        h.panel1.Visible = 'on';
        h.paramPanel.Visible = 'off';
        h.filterOrderPanel.Visible = 'on';
        
        % 显示滤波器阶数控制
        h.orderEdit.Visible = 'on';
        h.applyOrderBtn.Visible = 'on';
        uilabel(h.filterOrderPanel, 'Text', '滤波器阶数:', 'Position', [50 5 80 20], 'Visible', 'on');
        
        % 隐藏实验1的音频播放按钮
        h.playBtn.Visible = 'off';
        h.fileBtn.Visible = 'off';
        
        h.statusLabel.Text = '正在运行实验1：FIR数字幅频均衡...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验1：FIR数字幅频均衡功率放大器';
            '工程背景：实际音频系统中功率放大器存在频率响应不平坦问题，通过设计反向FIR滤波器补偿失真';
            '数学原理：H_eq(f) = 1 / H_distortion(f)，在频域设计均衡滤波器';
            'FIR优势：线性相位，无相位失真，绝对稳定';
            ' ';
            '步骤：';
            '1. 模拟功率放大器的复杂频率失真特性（低频滚降、高频衰减、中频谐振等）';
            '2. 使用频率采样法设计FIR均衡滤波器';
            '3. 验证均衡效果，分析频域和时域特性';
            '4. 验证FIR滤波器的线性相位特性';
            '5. 评估均衡前后的性能改善';
            ' ';
            '参数设置：可调节FIR滤波器阶数，阶数越高均衡效果越好但计算复杂度增加'
            };

        % 运行FIR均衡实验
        update_fir_experiment(h, fig_handle);
    end

    function update_fir_order(h, fig_handle)
        % 更新FIR滤波器阶数
        new_order = h.orderEdit.Value;
        if new_order < 32
            new_order = 32;
            h.orderEdit.Value = 32;
        elseif new_order > 512
            new_order = 512;
            h.orderEdit.Value = 512;
        end
        
        setappdata(fig_handle, 'fir_order', new_order);
        h.statusLabel.Text = sprintf('FIR滤波器阶数更新为: %d', new_order);
        
        % 重新运行实验
        update_fir_experiment(h, fig_handle);
    end

    function update_fir_experiment(h, fig_handle)
        % 获取当前FIR滤波器阶数
        N_fir = getappdata(fig_handle, 'fir_order');
        
        fs = 44100;
        
        % 模拟失真系统的频率响应 - 使用更复杂的失真特性
        f = logspace(1, log10(20000), 1000);
        
        % 初始化失真响应向量
        distortion_response = ones(size(f));
        
        % 低频：模拟低频滚降现象
        distortion_response(f < 50) = 0.6 + 0.4*(f(f<50)/50).^0.5;
        distortion_response((f >= 50) & (f < 200)) = 0.8 + 0.2*((f((f >= 50) & (f < 200))-50)/150);
        
        % 中频：模拟多个谐振峰和凹陷
        peak1 = 1 + 0.4 * exp(-((f-800)/150).^2);
        dip1 = 1 - 0.3 * exp(-((f-1500)/200).^2);
        peak2 = 1 + 0.3 * exp(-((f-3000)/400).^2);
        dip2 = 1 - 0.25 * exp(-((f-5000)/300).^2);
        
        % 高频：模拟高频滚降和最后一个谐振峰
        distortion_response(f > 8000) = 1.2 - 0.6*((f(f>8000)-8000)/(20000-8000)).^1.5;
        peak3 = 1 + 0.2 * exp(-((f-10000)/1000).^2);
        
        % 组合所有频率特性
        distortion_response = distortion_response .* peak1 .* dip1 .* peak2 .* dip2 .* peak3;
        
        % 添加随机波动模拟真实系统
        random_noise = 1 + 0.05 * randn(size(f));
        distortion_response = distortion_response .* random_noise;
        distortion_response = max(0.3, min(2.0, distortion_response));

        % 设计FIR均衡滤波器
        target_response = 1 ./ distortion_response;
        
        % 创建归一化频率向量
        f_normalized = [0, f/(fs/2), 1];
        target_design = [1, target_response, target_response(end)];
        [f_normalized, unique_idx] = unique(f_normalized);
        target_design = target_design(unique_idx);
        
        % 使用频率采样法设计FIR滤波器
        b_fir = fir2(N_fir, f_normalized, target_design);
        
        % 计算FIR均衡滤波器的频率响应
        [Hz_fir, f_fir] = freqz(b_fir, 1, 2048, fs);
        
        % 验证均衡效果
        total_response_fir = abs(Hz_fir) .* interp1(f, distortion_response, f_fir, 'linear', 'extrap');
        
        % 性能指标计算
        ripple_before = max(20*log10(distortion_response)) - min(20*log10(distortion_response));
        ripple_after_fir = max(20*log10(total_response_fir)) - min(20*log10(total_response_fir));
        improvement_fir = ripple_before - ripple_after_fir;
        
        % 时域仿真验证
        t = 0:1/fs:0.1;
        chirp_signal = chirp(t, 20, 0.1, 20000);
        distorted_signal = filter(b_fir, 1, chirp_signal);
        equalized_signal = filter(b_fir, 1, distorted_signal);
        
        % 更新图形
        % 频率响应对比
        plot(h.ax11, f, 20*log10(distortion_response), 'r-', 'LineWidth', 3);
        hold(h.ax11, 'on');
        plot(h.ax11, f_fir, 20*log10(abs(Hz_fir)), 'b-', 'LineWidth', 2);
        plot(h.ax11, f_fir, 20*log10(total_response_fir), 'g-', 'LineWidth', 2);
        xlabel(h.ax11, '频率 (Hz)'); ylabel(h.ax11, '幅度 (dB)');
        title(h.ax11, 'FIR幅频均衡系统频率响应');
        legend(h.ax11, '失真系统', 'FIR均衡滤波器', '级联系统', 'Location', 'best');
        grid(h.ax11, 'on'); 
        set(h.ax11, 'XScale', 'log');
        xlim(h.ax11, [20, 20000]); ylim(h.ax11, [-12, 12]);
        text(h.ax11, 100, 10, sprintf('改善: %.1f dB', improvement_fir), 'BackgroundColor', 'white');
        text(h.ax11, 100, 8, sprintf('阶数: %d', N_fir), 'BackgroundColor', 'white');
        hold(h.ax11, 'off');
        
        % 均衡效果
        plot(h.ax12, f, 20*log10(distortion_response), 'r-', 'LineWidth', 2);
        hold(h.ax12, 'on');
        plot(h.ax12, f_fir, 20*log10(total_response_fir), 'g-', 'LineWidth', 2);
        plot(h.ax12, [20, 20000], [0, 0], 'k--', 'LineWidth', 1);
        xlabel(h.ax12, '频率 (Hz)'); ylabel(h.ax12, '幅度 (dB)');
        title(h.ax12, 'FIR均衡效果对比');
        legend(h.ax12, '均衡前', '均衡后', '理想平坦响应', 'Location', 'best');
        grid(h.ax12, 'on'); 
        set(h.ax12, 'XScale', 'log');
        xlim(h.ax12, [20, 20000]); ylim(h.ax12, [-6, 6]);
        hold(h.ax12, 'off');
        
        % 相位响应特性 - 展示FIR的线性相位
        [Hz_phase, f_phase] = freqz(b_fir, 1, 1024, fs);
        phase_degrees = unwrap(angle(Hz_phase)) * 180/pi;
        plot(h.ax13, f_phase, phase_degrees, 'b-', 'LineWidth', 2);
        xlabel(h.ax13, '频率 (Hz)'); ylabel(h.ax13, '相位 (度)');
        title(h.ax13, 'FIR均衡滤波器相位响应（线性相位）');
        grid(h.ax13, 'on');
        
        % 时域信号对比
        time_segment = 1:min(1000, length(chirp_signal));
        plot(h.ax14, t(time_segment), chirp_signal(time_segment), 'b-', 'LineWidth', 1);
        hold(h.ax14, 'on');
        plot(h.ax14, t(time_segment), equalized_signal(time_segment), 'r-', 'LineWidth', 1);
        xlabel(h.ax14, '时间 (s)'); ylabel(h.ax14, '幅度');
        title(h.ax14, '时域信号对比（扫频信号）');
        legend(h.ax14, '原始信号', '均衡后信号', 'Location', 'best');
        grid(h.ax14, 'on');
        hold(h.ax14, 'off');
        
        % 存储FIR系数
        exp_data = getappdata(fig_handle, 'exp_data');
        exp_data.fir_equalizer = b_fir;
        setappdata(fig_handle, 'exp_data', exp_data);
        
        h.statusLabel.Text = sprintf('实验1完成！FIR均衡改善: %.1f dB，滤波器阶数: %d', improvement_fir, N_fir);
    end

%% ======================== 实验2：FIR音效处理 ========================
    function run_experiment2(h, fig_handle)
        % 隐藏其他面板，显示实验2面板
        h.panel1.Visible = 'off';
        h.panel2.Visible = 'on';
        h.paramPanel.Visible = 'on';
        h.filterOrderPanel.Visible = 'off';

        % 显示实验2的音频播放按钮
        h.playBtn.Visible = 'on';
        h.fileBtn.Visible = 'on';
        
        % 显示六个音效按钮
        h.originalBtn.Visible = 'on';
        h.lowpassBtn.Visible = 'on';
        h.highpassBtn.Visible = 'on';
        h.bandpassBtn.Visible = 'on';
        h.equalizerBtn.Visible = 'on';
        h.bandstopBtn.Visible = 'on';

        h.statusLabel.Text = '正在运行实验2：FIR音效处理...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验2：FIR音效处理与频段控制';
            '工程背景：音频处理中需要对不同频段进行提取或均衡，FIR滤波器因线性相位特性而备受青睐';
            '数学原理：使用窗函数法设计各种类型的FIR滤波器';
            'FIR优势：线性相位，无相位失真，绝对稳定，设计灵活';
            ' ';
            '步骤：';
            '1. 自动加载welcome.wav音频文件';
            '2. 点击下方按钮选择不同的音效类型';
            '3. 应用FIR滤波器处理音频信号';
            '4. 对比处理前后的时域波形和频谱';
            '5. 试听处理效果，体验FIR滤波器的线性相位特性';
            ' ';
            '音效类型：';
            '  - 原始音频：不应用任何效果';
            '  - 低通滤波：500Hz低通，提取低音成分';
            '  - 高通滤波：2kHz高通，提取高音成分';
            '  - 带通滤波：300-3000Hz带通，提取中音成分'; 
            '  - 多频段均衡：5段均衡器，精确控制各频段增益';
            '  - 带阻滤波：800-1200Hz陷波，消除特定干扰'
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
                max_duration = 10;
                max_samples = min(length(signal), max_duration * fs);
                signal = signal(1:max_samples);

                % 存储音频数据
                exp_data = getappdata(fig_handle, 'exp_data');
                exp_data.loaded_audio = signal;
                exp_data.loaded_fs = fs;
                exp_data.use_loaded_audio = true;
                exp_data.original_audio = signal;
                exp_data.processed_audio = signal;
                exp_data.fs = fs;
                setappdata(fig_handle, 'exp_data', exp_data);
                
                % 设置当前音频模式为原始音频
                setappdata(fig_handle, 'current_audio_mode', 'original');

                h.statusLabel.Text = sprintf('音频加载成功: 采样率 = %d Hz, 时长 = %.2f 秒', ...
                    fs, length(signal)/fs);
                
                % 显示原始音频图形
                update_audio_display(h, fig_handle);
                
                % 设计FIR音效滤波器
                design_fir_audio_filters(fig_handle);
                
            catch ME
                msgbox(['加载音频文件时出错: ' ME.message], '错误', 'error');
                h.statusLabel.Text = '音频文件加载失败，请检查welcome.wav文件';
            end
        else
            % 如果没有找到文件，使用生成的测试信号
            h.statusLabel.Text = '未找到welcome.wav文件，使用生成的测试信号';
            generate_test_signal(h, fig_handle);
        end
    end

    function generate_test_signal(h, fig_handle)
        % 生成测试信号
        fs = 44100;
        duration = 5;
        t = 0:1/fs:duration-1/fs_audio;

        % 生成多频段测试信号
        bass_signal = 0.3 * sin(2*pi*80*t) + 0.2 * sin(2*pi*120*t);
        vocal_signal = 0.4 * sin(2*pi*440*t) + 0.3 * sin(2*pi*880*t);
        string_signal = 0.2 * chirp(t, 2000, duration, 5000);
        hihat_signal = 0.1 * randn(size(t)) .* exp(-5*t);

        signal = bass_signal + vocal_signal + string_signal + hihat_signal;
        signal = signal / max(abs(signal));
        signal = signal(:);

        % 存储音频数据
        exp_data = getappdata(fig_handle, 'exp_data');
        exp_data.loaded_audio = signal;
        exp_data.loaded_fs = fs;
        exp_data.use_loaded_audio = true;
        exp_data.original_audio = signal;
        exp_data.processed_audio = signal;
        exp_data.fs = fs;
        setappdata(fig_handle, 'exp_data', exp_data);
        setappdata(fig_handle, 'current_audio_mode', 'original');

        % 显示原始音频图形
        update_audio_display(h, fig_handle);
        
        % 设计FIR音效滤波器
        design_fir_audio_filters(fig_handle);
    end

    function design_fir_audio_filters(fig_handle)
        % 设计音频处理FIR滤波器
        exp_data = getappdata(fig_handle, 'exp_data');
        fs_audio = exp_data.loaded_fs;
        fir_order = 64;
        
        % 低通滤波器
        b_lowpass = fir1(fir_order, 500/(fs_audio/2), 'low');
        
        % 高通滤波器
        b_highpass = fir1(fir_order, 2000/(fs_audio/2), 'high');
        
        % 带通滤波器
        b_bandpass = fir1(fir_order, [300, 3000]/(fs_audio/2), 'bandpass');
        
        % 带阻滤波器
        b_bandstop = fir1(fir_order, [800, 1200]/(fs_audio/2), 'stop');
        
        % 多频段均衡器
        num_bands = 5;
        center_freqs = [100, 400, 1000, 3000, 8000];
        bandwidths = [100, 200, 400, 1000, 2000];
        eq_gains = [6, 3, 0, -3, -6];
        
        eq_filters = cell(1, num_bands);
        for i = 1:num_bands
            f_low = max(center_freqs(i) - bandwidths(i)/2, 20);
            f_high = min(center_freqs(i) + bandwidths(i)/2, fs_audio/2-1);
            eq_filters{i} = fir1(fir_order, [f_low, f_high]/(fs_audio/2), 'bandpass');
        end
        
        % 存储滤波器系数
        exp_data.fir_coefficients.lowpass = b_lowpass;
        exp_data.fir_coefficients.highpass = b_highpass;
        exp_data.fir_coefficients.bandpass = b_bandpass;
        exp_data.fir_coefficients.bandstop = b_bandstop;
        exp_data.fir_coefficients.equalizer_filters = eq_filters;
        exp_data.fir_coefficients.equalizer_gains = eq_gains;
        
        setappdata(fig_handle, 'exp_data', exp_data);
    end

    function apply_fir_effect(h, fig_handle, effect_type)
        exp_data = getappdata(fig_handle, 'exp_data');
        
        % 检查是否有加载的音频
        if ~isfield(exp_data, 'use_loaded_audio') || ~exp_data.use_loaded_audio
            h.statusLabel.Text = '请先加载音频文件';
            return;
        end
        
        original_signal = exp_data.loaded_audio;
        fs = exp_data.loaded_fs;
        
        % 根据选择的音效类型应用FIR滤波器
        switch effect_type
            case 'original'
                % 原始音频：不应用任何滤波器
                processed_signal = original_signal;
                title_suffix = ' (原始音频)';
                setappdata(fig_handle, 'current_audio_mode', 'original');
                
            case 'lowpass'
                % 低通滤波
                b = exp_data.fir_coefficients.lowpass;
                processed_signal = filter(b, 1, original_signal);
                title_suffix = ' (FIR低通滤波 500Hz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'highpass'
                % 高通滤波
                b = exp_data.fir_coefficients.highpass;
                processed_signal = filter(b, 1, original_signal);
                title_suffix = ' (FIR高通滤波 2kHz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'bandpass'
                % 带通滤波
                b = exp_data.fir_coefficients.bandpass;
                processed_signal = filter(b, 1, original_signal);
                title_suffix = ' (FIR带通滤波 300-3000Hz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'bandstop'
                % 带阻滤波
                b = exp_data.fir_coefficients.bandstop;
                processed_signal = filter(b, 1, original_signal);
                title_suffix = ' (FIR带阻滤波 800-1200Hz)';
                setappdata(fig_handle, 'current_audio_mode', 'processed');
                
            case 'equalizer'
                % 多频段均衡
                processed_signal = zeros(size(original_signal));
                for i = 1:length(exp_data.fir_coefficients.equalizer_filters)
                    gain_linear = 10^(exp_data.fir_coefficients.equalizer_gains(i)/20);
                    band_signal = filter(exp_data.fir_coefficients.equalizer_filters{i}, 1, original_signal);
                    processed_signal = processed_signal + gain_linear * band_signal;
                end
                processed_signal = processed_signal / max(abs(processed_signal));
                title_suffix = ' (FIR多频段均衡)';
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
            update_fir_effect_display(h, fig_handle, effect_type, title_suffix);
        end
        
        h.statusLabel.Text = sprintf('FIR音效处理完成: %s', title_suffix);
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
        title(h.ax21, '原始音频信号');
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

    function update_fir_effect_display(h, fig_handle, effect_type, title_suffix)
        exp_data = getappdata(fig_handle, 'exp_data');
        
        original_signal = exp_data.original_audio;
        processed_signal = exp_data.processed_audio;
        fs = exp_data.fs;
        
        % 计算频谱
        N_fft = min(4096, length(original_signal));
        [P_original, f] = pwelch(original_signal, hann(N_fft), N_fft/2, N_fft, fs);
        [P_processed, ~] = pwelch(processed_signal, hann(N_fft), N_fft/2, N_fft, fs);
        
        % 获取对应的FIR滤波器系数
        switch effect_type
            case 'lowpass'
                b = exp_data.fir_coefficients.lowpass;
            case 'highpass'
                b = exp_data.fir_coefficients.highpass;
            case 'bandpass'
                b = exp_data.fir_coefficients.bandpass;
            case 'bandstop'
                b = exp_data.fir_coefficients.bandstop;
            case 'equalizer'
                % 对于均衡器，计算总响应
                b = 1; % 占位符，实际显示各频段响应
        end
        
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
        
        % FIR滤波器频率响应
        if ~strcmp(effect_type, 'equalizer')
            [H, f_filter] = freqz(b, 1, 1024, fs);
            plot(h.ax23, f_filter, 20*log10(abs(H)), 'g-', 'LineWidth', 2);
            title(h.ax23, 'FIR滤波器频率响应');
            xlabel(h.ax23, '频率 (Hz)'); ylabel(h.ax23, '幅度 (dB)');
            grid(h.ax23, 'on');
            xlim(h.ax23, [20, 20000]);
        else
            % 对于均衡器，显示各频段响应
            hold(h.ax23, 'on');
            colors = ['b', 'g', 'r', 'c', 'm'];
            for i = 1:length(exp_data.fir_coefficients.equalizer_filters)
                [H_band, f_filter] = freqz(exp_data.fir_coefficients.equalizer_filters{i}, 1, 1024, fs);
                gain_linear = 10^(exp_data.fir_coefficients.equalizer_gains(i)/20);
                plot(h.ax23, f_filter, 20*log10(abs(H_band) * gain_linear), ...
                     colors(i), 'LineWidth', 1.5, 'DisplayName', sprintf('频段%d', i));
            end
            title(h.ax23, 'FIR多频段均衡器频率响应');
            xlabel(h.ax23, '频率 (Hz)'); ylabel(h.ax23, '幅度 (dB)');
            legend(h.ax23, 'Location', 'best');
            grid(h.ax23, 'on');
            xlim(h.ax23, [20, 20000]);
            hold(h.ax23, 'off');
        end
        
        % 频谱对比
        semilogx(h.ax24, f, 10*log10(P_original), 'b-', 'LineWidth', 1.5);
        hold(h.ax24, 'on');
        semilogx(h.ax24, f, 10*log10(P_processed), 'r-', 'LineWidth', 1.5);
        title(h.ax24, 'FIR处理前后频谱对比');
        xlabel(h.ax24, '频率 (Hz)'); ylabel(h.ax24, '功率谱密度 (dB/Hz)');
        legend(h.ax24, '原始信号', 'FIR处理后', 'Location', 'best');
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
            audio_type = '原始音频';
        else
            audio_data = exp_data.processed_audio;
            audio_type = 'FIR处理后的音频';
        end
        
        fs = exp_data.fs;
        
        if isempty(audio_data)
            msgbox('请先加载音频文件！', '警告', 'warn');
            return;
        end

        % 显示播放状态
        handles = getappdata(fig_handle, 'handles');
        handles.statusLabel.Text = sprintf('正在播放: %s', audio_type);
        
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

% 存储handles到appdata以便其他函数访问
setappdata(fig, 'handles', handles);

end

%% 运行UI界面
FIR_Filter_Experiments_Platform();