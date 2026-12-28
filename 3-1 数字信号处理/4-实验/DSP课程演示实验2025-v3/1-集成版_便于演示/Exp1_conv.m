function convolution_experiments_ui_simple()
%% 1_卷积程序开发
%{
实验要求：  
1、智能音响抑制房间混响：卷积模型  y(n)=x(n)\*h(n)+v(n)，h(n) 为房间冲激响应，程序生成语音与h(n) 卷积得到混响语音，通过设计逆滤波器对含混响语音做反卷积；
2、变声实验：基带信号与载波频谱搬移等价于时域卷积，程序生成语音，搬移后听声，然后原语音与搬移后语音混合形成混响；
3：匹配滤波器设计（时域）：通信、导航、雷达都有匹配滤波，匹配滤波器 h(t)=s\*(-t)；
作者：2系实验课改小组
日期：2025-08-09
%}


% 创建主窗口
fig = uifigure('Name', 'DSP课程演示实验：卷积实验平台', 'Position', [100 50 1200 900]);

% 标题
uilabel(fig, 'Text', 'DSP课程演示实验：信号处理卷积实验平台', ...
    'Position', [400 850 400 30], ...
    'FontSize', 20, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

% 实验选择按钮
btn1 = uibutton(fig, 'Text', '实验1：智能音响抑制房间混响', ...
    'Position', [50 800 250 35], 'FontSize', 12);
btn2 = uibutton(fig, 'Text', '实验2：变声实验', ...
    'Position', [320 800 250 35], 'FontSize', 12);
btn3 = uibutton(fig, 'Text', '实验3：匹配滤波器设计', ...
    'Position', [590 800 250 35], 'FontSize', 12);

% 状态显示
statusLabel = uilabel(fig, 'Text', '请选择实验开始', ...
    'Position', [50 750 1100 30], ...
    'FontSize', 14, 'FontColor', [0 0.5 0]);

% 创建图形显示区域
% 实验1图形区域
panel1 = uipanel(fig, 'Title', '实验1结果', 'Position', [50 400 1100 330], 'Visible', 'off');
ax11 = uiaxes(panel1, 'Position', [50 200 300 100]);  % 时域波形1
ax12 = uiaxes(panel1, 'Position', [400 200 300 100]); % 时域波形2
ax13 = uiaxes(panel1, 'Position', [750 200 300 100]); % 时域波形3
ax14 = uiaxes(panel1, 'Position', [50 50 500 120]);   % 频谱1
ax15 = uiaxes(panel1, 'Position', [600 50 500 120]);  % 频谱2

% 实验2图形区域
panel2 = uipanel(fig, 'Title', '实验2结果', 'Position', [50 400 1100 330], 'Visible', 'off');
ax21 = uiaxes(panel2, 'Position', [50 200 300 100]);
ax22 = uiaxes(panel2, 'Position', [400 200 300 100]);
ax23 = uiaxes(panel2, 'Position', [750 200 300 100]);
ax24 = uiaxes(panel2, 'Position', [50 50 500 120]);
ax25 = uiaxes(panel2, 'Position', [600 50 500 120]);

% 实验3图形区域
panel3 = uipanel(fig, 'Title', '实验3结果', 'Position', [50 400 1100 330], 'Visible', 'off');
ax31 = uiaxes(panel3, 'Position', [50 200 500 150]);
ax32 = uiaxes(panel3, 'Position', [600 200 500 150]);
ax33 = uiaxes(panel3, 'Position', [50 20 500 150]);
ax34 = uiaxes(panel3, 'Position', [600 20 500 150]);

% 音频控制按钮区域
audioPanel = uipanel(fig, 'Title', '音频控制', 'Position', [50 300 1100 80]);
playBtn1 = uibutton(audioPanel, 'Text', '播放原始语音', 'Position', [50 20 120 30], 'Visible', 'off');
playBtn2 = uibutton(audioPanel, 'Text', '播放处理语音', 'Position', [200 20 120 30], 'Visible', 'off');
playBtn3 = uibutton(audioPanel, 'Text', '播放混合语音', 'Position', [350 20 120 30], 'Visible', 'off');

% 实验说明区域
infoPanel = uipanel(fig, 'Title', '实验说明', 'Position', [50 50 1100 230]);
infoText = uitextarea(infoPanel, 'Position', [20 20 1060 180], ...
    'Value', {'请选择上方的实验按钮开始...'});

% 存储实验数据 - 初始化所有必要字段
exp_data = struct('x', [], 'y', [], 'mix', [], 'x_est', [], 'fs', [], 'h', [], ...
    's', [], 'rx_signal', [], 'rx', [], 'output', []);

% 按钮回调函数
btn1.ButtonPushedFcn = @(src,event) run_experiment1();
btn2.ButtonPushedFcn = @(src,event) run_experiment2();
btn3.ButtonPushedFcn = @(src,event) run_experiment3();

% 播放按钮回调 - 添加安全检查
playBtn1.ButtonPushedFcn = @(src,event) safe_play_audio('x');
playBtn2.ButtonPushedFcn = @(src,event) safe_play_audio('y');
playBtn3.ButtonPushedFcn = @(src,event) safe_play_audio('mix');

%% ======================== 实验1：智能音响抑制房间混响 ========================
    function run_experiment1()
        % 隐藏其他面板，显示实验1面板
        panel2.Visible = 'off';
        panel3.Visible = 'off';
        panel1.Visible = 'on';

        statusLabel.Text = '正在运行实验1：智能音响抑制房间混响...';
        drawnow;

        % 更新实验说明
        infoText.Value = {
            '实验1：智能音响抑制房间混响';
            '工程背景：室内声学中，混响由声波在墙壁多次反射形成，可用房间冲激响应(RIR)建模。';
            '目标：设计逆滤波器抑制混响，提升语音清晰度。';
            ' ';
            '步骤：';
            '1. 生成测试语音（500Hz衰减正弦波）';
            '2. 模拟房间冲激响应(RIR)';
            '3. 生成混响语音 y(n)=x(n)*h(n)+v(n)';
            '4. 设计逆滤波器进行反卷积';
            '5. 比较原始、混响和去混响语音'
            };

        % 运行原始实验1代码（保留所有注释）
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

        % 1.3 生成混响语音 (卷积模型 y = x * h + v)
        y_conv = conv(x, h); % 卷积结果长度 = len(x)+len(h)-1
        v = 0.01 * randn(1, length(y_conv)); % 生成与混响语音相同长度的噪声
        y = y_conv(1:length(x)) + v(1:length(x)); % 取卷积结果前段与噪声相加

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

        % 存储数据
        exp_data.x = x;
        exp_data.y = y;
        exp_data.x_est = x_est;
        exp_data.fs = fs;
        exp_data.h = h;

        % 更新播放按钮回调函数
        playBtn1.ButtonPushedFcn = @(src,event) safe_play_audio('x');
        playBtn2.ButtonPushedFcn = @(src,event) safe_play_audio('y');
        playBtn3.ButtonPushedFcn = @(src,event) safe_play_audio('x_est');

        % 更新图形（嵌入在界面中）
        plot(ax11, x, 'b'); title(ax11, '原始语音'); grid(ax11, 'on');
        plot(ax12, y, 'r'); title(ax12, '混响语音'); grid(ax12, 'on');
        plot(ax13, x_est, 'g'); title(ax13, '去混响语音'); grid(ax13, 'on');

        % 频谱显示
        N_fft = length(x);
        f = (0:N_fft-1)*(fs/N_fft);
        X_fft = fft(x); Y_fft = fft(y);

        plot(ax14, f(1:N_fft/2), abs(X_fft(1:N_fft/2)), 'b');
        title(ax14, '原始信号频谱'); xlabel(ax14, '频率 (Hz)'); grid(ax14, 'on');
        xlim(ax14, [0 1000]);

        plot(ax15, f(1:N_fft/2), abs(Y_fft(1:N_fft/2)), 'r');
        title(ax15, '混响信号频谱'); xlabel(ax15, '频率 (Hz)'); grid(ax15, 'on');
        xlim(ax15, [0 1000]);

        % 显示播放按钮
        playBtn1.Visible = 'on';
        playBtn2.Visible = 'on';
        playBtn3.Visible = 'on';
        playBtn2.Text = '播放混响语音';
        playBtn3.Text = '播放去混响语音';

        statusLabel.Text = '实验1完成！可以播放音频对比效果';
    end

%% ======================== 实验2：变声实验 ========================
    function run_experiment2()
        % 隐藏其他面板，显示实验2面板
        panel1.Visible = 'off';
        panel3.Visible = 'off';
        panel2.Visible = 'on';

        statusLabel.Text = '正在运行实验2：变声实验...';
        drawnow;

        % 检查音频文件
        if ~exist('exp1_2_sample.wav', 'file')
            statusLabel.Text = '错误：请确保exp1_2_sample.wav文件在当前目录';
            return;
        end

        % 更新实验说明
        infoText.Value = {
            '实验2：变声实验';
            '工程背景：通过卷积实现频谱搬移，模拟声音频移效果（如"机器人音"）';
            '原理：时域卷积等价于频域乘法，载波信号实现频谱搬移';
            ' ';
            '步骤：';
            '1. 读取音频文件并重采样到16kHz';
            '2. 生成400Hz载波信号';
            '3. 时域乘法实现频谱搬移（相当于DSB调制）';
            '4. 原始语音与变声音频混合形成混响效果';
            '5. 分析时域波形和频谱变化'
            };

        % 运行原始实验2代码
        fs = 16000;

        % 2.1 生成基带语音
        [x, fs_orig] = audioread('exp1_2_sample.wav'); % 读取语音文件
        x = resample(x, 16000, fs_orig); % 重采样到16kHz
        fs = 16000;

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
        mix = mix / max(abs(mix));

        % 存储数据
        exp_data.x = x;
        exp_data.y = y;
        exp_data.mix = mix;
        exp_data.fs = fs;

        % 更新播放按钮回调函数
        playBtn1.ButtonPushedFcn = @(src,event) safe_play_audio('x');
        playBtn2.ButtonPushedFcn = @(src,event) safe_play_audio('y');
        playBtn3.ButtonPushedFcn = @(src,event) safe_play_audio('mix');

        % 更新图形
        t_plot = (0:length(x)-1)/fs;

        plot(ax21, t_plot, x, 'b');
        title(ax21, '原始信号时域波形'); xlabel(ax21, '时间 (s)'); grid(ax21, 'on');

        plot(ax22, t_plot, y, 'r');
        title(ax22, '变声信号时域波形'); xlabel(ax22, '时间 (s)'); grid(ax22, 'on');

        plot(ax23, t_plot, mix, 'g');
        title(ax23, '混合信号时域波形'); xlabel(ax23, '时间 (s)'); grid(ax23, 'on');

        % 频谱显示
        N = length(x);
        f = (0:N-1)*(fs/N);
        X_fft = fft(x); Y_fft = fft(y);

        plot(ax24, f(1:N/2), abs(X_fft(1:N/2))/N, 'b');
        title(ax24, '原始信号频谱'); xlabel(ax24, '频率 (Hz)'); grid(ax24, 'on');
        xlim(ax24, [0 2000]);

        plot(ax25, f(1:N/2), abs(Y_fft(1:N/2))/N, 'r');
        title(ax25, '变声信号频谱 (400Hz搬移)'); xlabel(ax25, '频率 (Hz)'); grid(ax25, 'on');
        xlim(ax25, [0 2000]);

        % 显示播放按钮
        playBtn1.Visible = 'on';
        playBtn2.Visible = 'on';
        playBtn3.Visible = 'on';
        playBtn2.Text = '播放变声音频';
        playBtn3.Text = '播放混合音频';

        statusLabel.Text = '实验2完成！可以播放音频对比效果';
    end

%% ======================== 实验3：匹配滤波器设计 ========================
    function run_experiment3()
        % 隐藏其他面板，显示实验3面板
        panel1.Visible = 'off';
        panel2.Visible = 'off';
        panel3.Visible = 'on';

        statusLabel.Text = '正在运行实验3：匹配滤波器设计...';
        drawnow;

        % 更新实验说明
        infoText.Value = {
            '实验3：匹配滤波器设计';
            '工程背景：雷达/通信中，接收机匹配滤波用于最大化信噪比SNR，有效抑制噪声';
            '原理：h(t)=s*(-t)，输出信号的自相关函数在t=0处出现峰值';
            ' ';
            '步骤：';
            '1. 生成线性调频信号（LFM Chirp，0-100Hz）';
            '2. 构建匹配滤波器 h(t)=s*(-t)';
            '3. 模拟接收信号（添加噪声和延迟）';
            '4. 匹配滤波处理，检测相关峰';
            '5. 分析发射信号和匹配滤波输出'
            };

        fs = 1000; % 采样率1kHz

        % 3.1 生成线性调频信号（雷达常用波形）
        t = 0:1/fs:1;
        s = chirp(t, 0, 1, 100); % 0-100Hz线性调频信号
        N = length(s);

        % 3.2 构建匹配滤波器
        h = conj(fliplr(s)); % h(t)=s*(-t)

        % 3.3 模拟接收信号（含噪声和多径）
        rx_signal = [zeros(1,100), s, zeros(1,50)]; % 加入延迟
        rx_noise = 0.3 * randn(size(rx_signal)); % 高斯白噪声
        rx = rx_signal + rx_noise; % 含噪接收信号

        % 3.4 匹配滤波处理
        % 相当于让信号通过匹配滤波器，由于匹配滤波器与信号匹配，会在信号出现的位置输出一个相关峰。
        output = conv(rx, h, 'same');% 卷积运算，在数学上表现为自相关运算

        % 存储数据
        exp_data.s = s;
        exp_data.rx_signal = rx_signal;
        exp_data.rx = rx;
        exp_data.output = output;
        exp_data.fs = fs;

        % 更新图形
        plot(ax31, t, s, 'b');
        title(ax31, '发射信号: LFM Chirp'); grid(ax31, 'on');
        xlabel(ax31, '时间 (s)'); ylabel(ax31, '幅度');

        % 发射信号频谱
        f = (-N/2:N/2-1)*(fs/N);
        S_fft = fft(s);
        plot(ax32, f, fftshift(abs(S_fft)), 'b');
        title(ax32, '发射信号频谱'); grid(ax32, 'on');
        xlabel(ax32, '频率 (Hz)'); ylabel(ax32, '幅度');

        plot(ax33, rx, 'r');
        title(ax33, '含噪接收信号'); grid(ax33, 'on');
        xlabel(ax33, '样点'); ylabel(ax33, '幅度');

        plot(ax34, output, 'g');
        title(ax34, '匹配滤波器输出'); grid(ax34, 'on');
        xlabel(ax34, '样点'); ylabel(ax34, '幅度');
        hold(ax34, 'on');
        [~, idx] = max(abs(output));
        plot(ax34, idx, output(idx), 'ro', 'MarkerSize', 10);
        legend(ax34, '输出信号', '峰值位置');
        hold(ax34, 'off');

        % 隐藏播放按钮（实验3没有音频）
        playBtn1.Visible = 'off';
        playBtn2.Visible = 'off';
        playBtn3.Visible = 'off';

        statusLabel.Text = '实验3完成！观察匹配滤波器输出的相关峰';
    end

%% 安全的播放音频函数
    function safe_play_audio(audio_field)
        if ~isfield(exp_data, audio_field) || isempty(exp_data.(audio_field)) || ~isfield(exp_data, 'fs')
            msgbox('请先运行实验生成音频数据！', '警告', 'warn');
            return;
        end

        play_audio(exp_data.(audio_field), exp_data.fs);
    end

%% 播放音频函数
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
        audio_data = audio_data / max(abs(audio_data));

        try
            sound(audio_data, fs);
        catch ME
            msgbox(['播放音频时出错: ' ME.message], '错误', 'error');
        end
    end
end

% 运行UI界面
convolution_experiments_ui_simple();