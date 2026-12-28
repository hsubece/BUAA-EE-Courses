function DFT_signal_processing_ui()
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

% 创建主窗口
fig = uifigure('Name', 'DSP课程演示实验：DFT信号处理综合实验平台', 'Position', [100 50 1400 1000]);

% 标题
uilabel(fig, 'Text', 'DFT信号处理综合实验平台', ...
    'Position', [450 950 500 40], ...
    'FontSize', 24, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

% 实验选择按钮
btn1 = uibutton(fig, 'Text', '实验1：音频频谱分析', ...
    'Position', [50 900 300 35], 'FontSize', 12);
btn2 = uibutton(fig, 'Text', '实验2：电话拨号音分析', ...
    'Position', [370 900 300 35], 'FontSize', 12);
btn3 = uibutton(fig, 'Text', '实验3：频域匹配滤波器', ...
    'Position', [690 900 300 35], 'FontSize', 12);

% 状态显示
statusLabel = uilabel(fig, 'Text', '请选择实验开始', ...
    'Position', [50 860 1300 30], ...
    'FontSize', 14, 'FontColor', [0 0.5 0]);

% 创建图形显示区域
% 实验1图形区域
panel1 = uipanel(fig, 'Title', '实验1：音频频谱分析结果', 'Position', [50 390 1300 500], 'Visible', 'off');
ax11 = uiaxes(panel1, 'Position', [50 270 600 200]);  % 时域信号
ax12 = uiaxes(panel1, 'Position', [700 270 600 200]); % DFT幅度谱
ax13 = uiaxes(panel1, 'Position', [50 20 1250 250]);  % 频谱细节

% 实验2图形区域
panel2 = uipanel(fig, 'Title', '实验2：电话拨号音分析结果', 'Position', [50 390 1300 500], 'Visible', 'off');

% 主要图形区域（上部分）
ax21 = uiaxes(panel2, 'Position', [50 280 500 200]);  % 时域信号
ax22 = uiaxes(panel2, 'Position', [700 280 500 200]); % 频谱图

% 子图显示区域（下部分）
subplotPanel = uipanel(panel2, 'Title', 'DFT分析子图', 'Position', [50 20 1250 240]);

% 实验3图形区域
panel3 = uipanel(fig, 'Title', '实验3：频域匹配滤波器结果', 'Position', [50 390 1300 500], 'Visible', 'off');
ax31 = uiaxes(panel3, 'Position', [50 340 600 140]);  % 发射信号
ax32 = uiaxes(panel3, 'Position', [700 340 600 140]); % 发射信号频谱
ax33 = uiaxes(panel3, 'Position', [50 180 600 140]);  % 接收信号
ax34 = uiaxes(panel3, 'Position', [700 180 600 140]); % 含噪接收信号
ax35 = uiaxes(panel3, 'Position', [50 20 600 140]);   % 时域匹配滤波
ax36 = uiaxes(panel3, 'Position', [700 20 600 140]);  % 频域匹配滤波

% 音频控制按钮区域
audioPanel = uipanel(fig, 'Title', '音频控制', 'Position', [50 320 1300 50]);
playBtn1 = uibutton(audioPanel, 'Text', '播放实验1音频', 'Position', [50 5 120 20], 'Visible', 'off');
playBtn2 = uibutton(audioPanel, 'Text', '播放实验2音频', 'Position', [200 5 120 20], 'Visible', 'off');
playBtn3 = uibutton(audioPanel, 'Text', '播放实验3音频', 'Position', [350 5 120 20], 'Visible', 'off');

% 实验说明区域
infoPanel = uipanel(fig, 'Title', '实验说明', 'Position', [50 50 1300 250]);
infoText = uitextarea(infoPanel, 'Position', [20 20 1260 200], ...
    'Value', {'请选择上方的实验按钮开始...'});

% 存储实验数据和图形句柄
exp_data = struct();

% 创建图形句柄结构体
handles = struct();
handles.ax11 = ax11; handles.ax12 = ax12; handles.ax13 = ax13;
handles.ax21 = ax21; handles.ax22 = ax22;
handles.subplotPanel = subplotPanel;
handles.ax31 = ax31; handles.ax32 = ax32; handles.ax33 = ax33;
handles.ax34 = ax34; handles.ax35 = ax35; handles.ax36 = ax36;
handles.panel1 = panel1; handles.panel2 = panel2; handles.panel3 = panel3;
handles.playBtn1 = playBtn1; handles.playBtn2 = playBtn2; handles.playBtn3 = playBtn3;
handles.statusLabel = statusLabel; handles.infoText = infoText;

% 使用应用数据存储exp_data
setappdata(fig, 'exp_data', exp_data);

% 按钮回调函数
btn1.ButtonPushedFcn = @(src,event) run_experiment1(handles, fig);
btn2.ButtonPushedFcn = @(src,event) run_experiment2(handles, fig);
btn3.ButtonPushedFcn = @(src,event) run_experiment3(handles, fig);

% 播放按钮回调
playBtn1.ButtonPushedFcn = @(src,event) safe_play_audio(fig, 'exp1_audio', 'fs1');
playBtn2.ButtonPushedFcn = @(src,event) safe_play_audio(fig, 'exp2_audio', 'fs2');
playBtn3.ButtonPushedFcn = @(src,event) safe_play_audio(fig, 'exp3_audio', 'fs3');

%% ======================== 实验1：音频频谱分析 ========================
    function run_experiment1(h, fig_handle)
        % 隐藏其他面板，显示实验1面板
        h.panel2.Visible = 'off';
        h.panel3.Visible = 'off';
        h.panel1.Visible = 'on';

        h.statusLabel.Text = '正在运行实验1：音频频谱分析...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验1：音频频谱分析';
            '工程背景：音频处理中需要分析信号频率成分，如音乐均衡器、语音识别等';
            '数学原理：DFT将时域信号转换为频域表示 X(k)=Σx(n)e^{-j2πkn/N}';
            ' ';
            '步骤：';
            '1. 生成多频率合成信号（A大调和弦：440, 880, 1320, 1760 Hz）';
            '2. 添加高斯白噪声模拟真实环境';
            '3. 使用DFT公式直接计算频谱';
            '4. 检测频率峰值并可视化结果';
            '5. 分析频谱泄露现象'
            };

        % 运行原始实验1代码
        fs = 44100; % 采样率44.1kHz (CD音质)
        t = 0:1/fs:1-1/fs;
        freqs = [440, 880, 1320, 1760]; % A大调和弦(A4, A5, E6, A6)
        amplitudes = [1, 0.7, 0.5, 0.3];% 各频率幅度

        % 合成信号
        x = zeros(size(t));
        for i = 1:length(freqs)
            x = x + amplitudes(i)*sin(2*pi*freqs(i)*t);
        end

        % 添加高斯白噪声
        noise_level = 0.1;% 降低噪声水平
        x_noisy = x + noise_level*randn(size(x));
        x_noisy = x_noisy / max(abs(x_noisy));% 归一化音频信号到[-1,1]范围，避免播放时削波

        % 存储音频数据到应用数据
        exp_data = getappdata(fig_handle, 'exp_data');
        exp_data.exp1_audio = x_noisy;
        exp_data.fs1 = fs;
        setappdata(fig_handle, 'exp_data', exp_data);

        N_short = 1024;% 使用较短的信号段计算
        % N_short = 1000;   % 改变信号段长度观察实验现象
        x_short = x_noisy(1:N_short);
        t_short = t(1:N_short);

        % DFT计算
        N = length(x_short);
        X_dft = zeros(1, N);% 预分配DFT结果数组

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

        % 峰值检测
        [peaks, locs] = findpeaks(X_mag, 'MinPeakHeight', max(X_mag)*0.1);
        detected_freqs = f_axis(locs);


        % 标记检测到的频率
        % 这里可以看到检测到的频率跟真值有一定误差，原因在于DFT是直接对信号周期延拓，如果截取信号点数非信号周期的整数倍就会有频谱泄露
        % 导致频谱扩散，影响频率定位和幅度估计。可以改变信号段长度N_short观察实验现象。

        % 更新图形（使用传递的句柄）
        plot(h.ax11, t_short, x_short, 'b');
        title(h.ax11, '时域信号');
        xlabel(h.ax11, '时间 (s)'); ylabel(h.ax11, '幅度');
        grid(h.ax11, 'on');

        stem(h.ax12, f_axis, X_mag, 'filled', 'MarkerSize', 3);
        title(h.ax12, 'DFT幅度谱');
        xlabel(h.ax12, '频率 (Hz)'); ylabel(h.ax12, '|X(f)|');
        xlim(h.ax12, [0 2000]); grid(h.ax12, 'on');

        hold(h.ax12, 'on');
        plot(h.ax12, f_axis(locs), peaks, 'ro', 'MarkerSize', 8);
        text(h.ax12, f_axis(locs), peaks*1.05, cellstr(num2str(round(detected_freqs'))), 'FontSize', 10);
        hold(h.ax12, 'off');

        plot(h.ax13, f_axis, X_mag, 'b-', 'LineWidth', 1.5);
        title(h.ax13, '频谱细节分析（观察频谱泄露现象）');
        xlabel(h.ax13, '频率 (Hz)'); ylabel(h.ax13, '|X(f)|');
        xlim(h.ax13, [400 1800]); grid(h.ax13, 'on');
        hold(h.ax13, 'on');

        for i = 1:length(freqs)
            xline(h.ax13, freqs(i), 'r--', 'LineWidth', 1);
            text(h.ax13, freqs(i), max(X_mag)*0.8, sprintf('%dHz', freqs(i)), ...
                'HorizontalAlignment', 'center', 'Color', 'red');
        end

        plot(h.ax13, detected_freqs, peaks, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        hold(h.ax13, 'off');

        legend(h.ax13, 'DFT频谱', '理论频率', '检测峰值', 'Location', 'northeast');

        % 显示播放按钮
        h.playBtn1.Visible = 'on';
        h.playBtn2.Visible = 'off';
        h.playBtn3.Visible = 'off';

        h.statusLabel.Text = sprintf('实验1完成！检测到频率：%s Hz', mat2str(round(detected_freqs)));
    end

%% ======================== 实验2：电话拨号音分析 ========================
    function run_experiment2(h, fig_handle)
        % 隐藏其他面板，显示实验2面板
        h.panel1.Visible = 'off';
        h.panel3.Visible = 'off';
        h.panel2.Visible = 'on';

        h.statusLabel.Text = '正在运行实验2：电话拨号音分析...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验2：电话拨号音分析';
            '工程背景：电话系统使用双音多频(DTMF)信号，通过DFT检测特定频率组合确定按键';
            '标准频率：行频 697,770,852,941 Hz | 列频 1209,1336,1477,1633 Hz';
            ' ';
            '步骤：';
            '1. 生成DTMF拨号音序列（模拟电话号码13407294948）';
            '2. 添加噪声模拟真实环境';
            '3. 使用自定义DFT函数分析特定频率';
            '4. 分帧处理信号并检测按键';
            '5. 可视化分析过程和最终结果'
            };

        % 运行实验2代码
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
        dialSequence = '13407294948';   % 模拟要拨的电话号码
        signal = [];    % 存储完整信号

        for i = 1:length(dialSequence)
            key = dialSequence(i);
            % 找到按键对应的频率索引
            [row, col] = find(keys == key);
            if ~isempty(row) && ~isempty(col)
                % 生成双音信号
                t = 0:1/fs:toneDuration-1/fs;
                tone = 0.5*sin(2*pi*lowFreqs(row)*t) + 0.5*sin(2*pi*highFreqs(col)*t);
                % 添加静音间隔
                pause_silence = zeros(1, round(pauseDuration*fs));
                % 组合信号
                signal = [signal, tone, pause_silence];
                fprintf('生成按键 %c: 低频=%dHz, 高频=%dHz\n', key, lowFreqs(row), highFreqs(col));
            end
        end

        % 添加噪声
        noiseIntensity = 0.03;
        signal = signal + noiseIntensity*randn(size(signal));
        signal = signal/max(abs(signal));

        % 存储音频数据到应用数据
        exp_data = getappdata(fig_handle, 'exp_data');
        exp_data.exp2_audio = signal;
        exp_data.fs2 = fs;
        setappdata(fig_handle, 'exp_data', exp_data);

        % 自定义DFT函数
        function X = myDFT(x, f, fs)
            N = length(x);
            n = 0:N-1;
            real_part = sum(x .* cos(2*pi*f/fs * n));
            imag_part = sum(x .* sin(2*pi*f/fs * n));
            X = sqrt(real_part^2 + imag_part^2);
        end

        % 信号分帧处理
        frameSize = round(0.05 * fs);% 50ms帧长
        overlap = round(0.02 * fs); % 20ms重叠
        stepSize = frameSize - overlap;
        numFrames = floor((length(signal) - overlap) / stepSize);

        % 初始化检测结果
        detectedKeys = '';
        detectedKeyFrames = zeros(1, numFrames); % 记录每帧检测到的按键索引
        window = hann(frameSize)';
        detectFreqs = [lowFreqs, highFreqs];
        energyMatrix = zeros(numFrames, length(detectFreqs));

        fprintf('\n开始分析信号...\n');

        % 收集要显示的帧索引
        framesToShow = [];
        for i = 1:numFrames
            if mod(i,20) == 1  % 每20帧选择一帧显示
                framesToShow = [framesToShow, i];
            end
        end

        % 限制最多显示11个子图
        if length(framesToShow) > 11
            framesToShow = framesToShow(1:11);
        end

        % 处理所有帧进行按键检测
        for i = 1:numFrames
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

            % 检测低频和高频峰值
            lowEnergy = energyMatrix(i, 1:4);
            highEnergy = energyMatrix(i, 5:8);
            [maxLowVal, lowIdx] = max(lowEnergy);
            [maxHighVal, highIdx] = max(highEnergy);
            totalEnergy = sum(energyMatrix(i, :));

            % 设置阈值检测有效按键
            if maxLowVal > 0.2*totalEnergy && maxHighVal > 0.2*totalEnergy
                detectedLow = lowFreqs(lowIdx);
                detectedHigh = highFreqs(highIdx);

                freqTolerance = 20;
                lowFreqMatch = abs(detectedLow - lowFreqs(lowIdx)) < freqTolerance;
                highFreqMatch = abs(detectedHigh - highFreqs(highIdx)) < freqTolerance;

                if lowFreqMatch && highFreqMatch
                    detectedKey = keys(lowIdx, highIdx);
                    detectedKeyFrames(i) = lowIdx*10 + highIdx;
                end
            end
        end

        % 后处理：合并连续检测到的相同按键
        minKeyDuration = round(toneDuration * fs / stepSize * 0.5);
        lastKey = '';
        keyStartFrame = 0;
        keyCount = 0;
        finalDetectedKeys = '';

        for i = 1:numFrames
            if detectedKeyFrames(i) > 0
                keyCode = detectedKeyFrames(i);
                lowIdx = floor(keyCode/10);
                highIdx = mod(keyCode, 10);
                currentKey = keys(lowIdx, highIdx);

                if strcmp(currentKey, lastKey)
                    keyCount = keyCount + 1;
                else
                    if keyCount >= minKeyDuration && ~isempty(lastKey)
                        finalDetectedKeys = [finalDetectedKeys, lastKey];
                        fprintf('检测到按键: %c (持续时间: %d帧)\n', lastKey, keyCount);
                    end

                    lastKey = currentKey;
                    keyStartFrame = i;
                    keyCount = 1;
                end
            else
                if keyCount > 0 && ~isempty(lastKey)
                    if keyCount >= minKeyDuration
                        finalDetectedKeys = [finalDetectedKeys, lastKey];
                        fprintf('检测到按键: %c (持续时间: %d帧)\n', lastKey, keyCount);
                    end

                    lastKey = '';
                    keyCount = 0;
                end
            end
        end

        % 处理最后一个按键
        if keyCount >= minKeyDuration && ~isempty(lastKey)
            finalDetectedKeys = [finalDetectedKeys, lastKey];
            fprintf('检测到按键: %c (持续时间: %d帧)\n', lastKey, keyCount);
        end

        % 结果显示
        fprintf('\n最终检测结果: %s\n', finalDetectedKeys);
        fprintf('原始序列: %s\n\n\n', dialSequence);

        % 更新主图形
        t_axis = (0:length(signal)-1)/fs;
        plot(h.ax21, t_axis, signal, 'b', 'LineWidth', 1);
        title(h.ax21, '电话拨号音时域信号');
        xlabel(h.ax21, '时间 (秒)'); ylabel(h.ax21, '幅度');
        grid(h.ax21, 'on');


        % 标记检测到的按键位置
        hold(h.ax21, 'on');
        if ~isempty(finalDetectedKeys)
            keyCountMap = containers.Map();
            for i = 1:length(finalDetectedKeys)
                key = finalDetectedKeys(i);
                if isKey(keyCountMap, key)
                    keyCountMap(key) = keyCountMap(key) + 1;
                else
                    keyCountMap(key) = 1;
                end

                allPositions = find(dialSequence == key);
                if keyCountMap(key) <= length(allPositions)
                    keyPos = allPositions(keyCountMap(key));
                    keyStartTime = (keyPos-1)*(toneDuration+pauseDuration);
                    keyDuration = toneDuration;
                    plot(h.ax21, [keyStartTime, keyStartTime+keyDuration], [0.9, 0.9], 'r', 'LineWidth', 2);
                    text(h.ax21, keyStartTime+keyDuration/2, 0.95, key, ...
                        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 12);
                end
            end
        end
        hold(h.ax21, 'off');

        % 显示频谱图
        [~, F, T, P] = spectrogram(signal, hann(256), 128, 1024, fs, 'yaxis');
        imagesc(h.ax22, T, F/1000, 10*log10(P));
        axis(h.ax22, 'xy');
        title(h.ax22, '电话拨号音频谱图');
        xlabel(h.ax22, '时间 (秒)'); ylabel(h.ax22, '频率 (kHz)');
        ylim(h.ax22, [0, 2]);
        colorbar(h.ax22);

        % 标记标准频率位置
        hold(h.ax22, 'on');
        for i = 1:length(lowFreqs)
            line(h.ax22, [0, max(T)], [lowFreqs(i)/1000, lowFreqs(i)/1000], ...
                'Color', 'red', 'LineStyle', '--', 'LineWidth', 1);
            text(h.ax22, max(T), lowFreqs(i)/1000, sprintf('%dHz', lowFreqs(i)), ...
                'Color', 'red', 'VerticalAlignment', 'bottom', 'FontSize', 8);
        end
        for i = 1:length(highFreqs)
            line(h.ax22, [0, max(T)], [highFreqs(i)/1000, highFreqs(i)/1000], ...
                'Color', 'blue', 'LineStyle', '--', 'LineWidth', 1);
            text(h.ax22, max(T), highFreqs(i)/1000, sprintf('%dHz', highFreqs(i)), ...
                'Color', 'blue', 'VerticalAlignment', 'top', 'FontSize', 8);
        end
        hold(h.ax22, 'off');

        % ========== 优化子图显示布局 ==========
        delete(h.subplotPanel.Children); % 清除之前的子图

        if ~isempty(framesToShow)
            numFramesToShow = length(framesToShow);

            % 根据子图数量确定最优网格布局
            if numFramesToShow <= 4
                rows = 1;
                cols = numFramesToShow;
            else
                rows = 2;
                cols = ceil(numFramesToShow / 2);
            end

            % 计算每个子图的尺寸和位置（使用相对坐标）
            subplotWidth = 0.95 / cols;  % 留出边距
            subplotHeight = 0.85 / rows; % 留出边距

            for idx = 1:numFramesToShow
                i = framesToShow(idx);
                startIndex = (i-1)*stepSize + 1;
                endIndex = startIndex + frameSize - 1;

                if endIndex <= length(signal)
                    % 计算子图位置（相对坐标）
                    row = ceil(idx / cols);
                    col = mod(idx - 1, cols) + 1;

                    xPos = 0.025 + (col - 1) * subplotWidth;
                    yPos = 0.9 - row * subplotHeight; % 从上到下排列

                    % 创建子图
                    subax = uiaxes('Parent', h.subplotPanel, ...
                        'Units', 'normalized', ...
                        'Position', [xPos, yPos, subplotWidth*0.9, subplotHeight*0.9]);

                    frame = signal(startIndex:endIndex) .* window;

                    % 对每个目标频率计算DFT
                    frameEnergy = zeros(1, length(detectFreqs));
                    for j = 1:length(detectFreqs)
                        frameEnergy(j) = myDFT(frame, detectFreqs(j), fs);
                    end

                    % 绘制柱状图
                    bar(subax, 1:length(detectFreqs), frameEnergy, 'FaceAlpha', 0.7, 'BarWidth', 0.6);
                    title(subax, sprintf('帧%d (%.2fs)', i, startIndex/fs), 'FontSize', 9);
                    xlabel(subax, '频率索引', 'FontSize', 8);
                    ylabel(subax, 'DFT幅度', 'FontSize', 8);
                    grid(subax, 'on');

                    % 设置x轴标签为频率值
                    freqLabels = cell(1, length(detectFreqs));
                    for k = 1:length(detectFreqs)
                        freqLabels{k} = num2str(detectFreqs(k));
                    end
                    subax.XTick = 1:length(detectFreqs);
                    subax.XTickLabel = freqLabels;
                    subax.XTickLabelRotation = 45;
                    subax.FontSize = 7;

                    % 标记低频和高频组
                    hold(subax, 'on');
                    xline(subax, 4.5, 'k-', 'LineWidth', 1.5, 'Alpha', 0.5);
                    text(subax, 2.5, max(frameEnergy)*0.9, '低频组', ...
                        'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', 'red');
                    text(subax, 6.5, max(frameEnergy)*0.9, '高频组', ...
                        'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', 'blue');
                    hold(subax, 'off');

                end
            end
        end

        % 在面板底部添加结果总结
        accuracy = sum(finalDetectedKeys == dialSequence(1:min(length(finalDetectedKeys), length(dialSequence)))) / ...
            min(length(finalDetectedKeys), length(dialSequence)) * 100;

        resultText = sprintf('检测结果: %s | 原始序列: %s | 准确率: %.1f%%', ...
            finalDetectedKeys, dialSequence, accuracy);

        uilabel(h.panel2, 'Text', resultText, ...
            'Position', [50, 15, 1200, 25], ...
            'FontSize', 12, 'FontWeight', 'bold', 'FontColor', [0 0.5 0], ...
            'HorizontalAlignment', 'center');

        % 显示播放按钮
        h.playBtn1.Visible = 'off';
        h.playBtn2.Visible = 'on';
        h.playBtn3.Visible = 'off';

        h.statusLabel.Text = sprintf('实验2完成！原始序列: %s, 检测结果: %s', dialSequence, finalDetectedKeys);
    end

%% ======================== 实验3：频域匹配滤波器 ========================
    function run_experiment3(h, fig_handle)
        % 隐藏其他面板，显示实验3面板
        h.panel1.Visible = 'off';
        h.panel2.Visible = 'off';
        h.panel3.Visible = 'on';

        h.statusLabel.Text = '正在运行实验3：频域匹配滤波器...';
        drawnow;

        % 更新实验说明
        h.infoText.Value = {
            '实验3：频域匹配滤波器';
            '工程背景：雷达/通信中，接收机匹配滤波用于最大化信噪比SNR，有效抑制噪声';
            '频域原理：Y(f) = X(f)·H(f)，其中H(f)是匹配滤波器的频率响应';
            ' ';
            '步骤：';
            '1. 生成线性调频信号（LFM Chirp，0-100Hz）作为探测信号';
            '2. 计算发射信号频谱，构建匹配滤波器频率响应';
            '3. 模拟接收信号（添加噪声和延迟）';
            '4. 频域匹配滤波处理（使用循环卷积定理）';
            '5. 对比时域和频域方法的性能和输出结果'
            };

        % 运行实验3代码
        fs = 1000;% 采样率1kHz
        t = 0:1/fs:1;
        s = chirp(t, 0, 1, 100);% 0-100Hz线性调频信号
        N = length(s);

        % 计算频谱
        S = fft(s);% 发射信号的频谱
        f = (-N/2:N/2-1)*(fs/N); % 频率轴

        % 构建匹配滤波器
        % 匹配滤波器的频率响应是发射信号频谱的共轭
        H = conj(S); % 匹配滤波器的频率响应

        % 模拟接收信号
        delay_samples = 100; % 延迟100个采样点
        rx_signal = [zeros(1,delay_samples), s, zeros(1,50)]; % 加入延迟
        rx_noise = 0.3 * randn(size(rx_signal)); % 高斯白噪声
        rx = rx_signal + rx_noise; % 含噪接收信号
        N_rx = length(rx); % 接收信号长度

        % 频域匹配滤波处理（使用循环卷积定理）
        L = N_rx + N - 1; % 计算线性卷积所需的FFT长度
        rx_padded = [rx, zeros(1, L - N_rx)];
        h_padded = [conj(fliplr(s)), zeros(1, L - N)];

        Rx_padded = fft(rx_padded, L);
        H_padded2 = fft(h_padded, L);
        Y2 = Rx_padded .* H_padded2;
        output_freq2 = ifft(Y2);

        start_idx = floor((L - N_rx)/2) + 1;
        end_idx = start_idx + N_rx - 1;
        output_freq2 = output_freq2(start_idx:end_idx);

        % 时域匹配滤波（作对比）
        h_time = conj(fliplr(s)); % 时域匹配滤波器冲激响应
        output_time = conv(rx, h_time, 'same'); % 时域卷积

        % 存储数据到应用数据
        exp_data = getappdata(fig_handle, 'exp_data');
        exp_data.exp3_audio = s;
        exp_data.fs3 = fs;
        setappdata(fig_handle, 'exp_data', exp_data);

        % 更新图形（使用传递的句柄）
        plot(h.ax31, t, s, 'b', 'LineWidth', 1.5);
        title(h.ax31, '发射信号: LFM Chirp');
        xlabel(h.ax31, '时间 (s)'); ylabel(h.ax31, '幅度');
        grid(h.ax31, 'on');

        plot(h.ax32, f, fftshift(abs(S)), 'b', 'LineWidth', 1.5);
        title(h.ax32, '发射信号频谱');
        xlabel(h.ax32, '频率 (Hz)'); ylabel(h.ax32, '幅度');
        grid(h.ax32, 'on');

        plot(h.ax33, rx_signal, 'g', 'LineWidth', 1);
        title(h.ax33, '无噪接收信号');
        xlabel(h.ax33, '样点'); ylabel(h.ax33, '幅度');
        grid(h.ax33, 'on');

        plot(h.ax34, rx, 'r', 'LineWidth', 1);
        title(h.ax34, '含噪接收信号');
        xlabel(h.ax34, '样点'); ylabel(h.ax34, '幅度');
        grid(h.ax34, 'on');

        plot(h.ax35, abs(output_time), 'b', 'LineWidth', 1.5);
        title(h.ax35, '时域匹配滤波输出');
        xlabel(h.ax35, '样点'); ylabel(h.ax35, '幅度');
        grid(h.ax35, 'on');
        hold(h.ax35, 'on');
        [peak_time, idx_time] = max(abs(output_time));
        plot(h.ax35, idx_time, peak_time, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        legend(h.ax35, '输出信号', '峰值位置', 'Location', 'northeast');
        hold(h.ax35, 'off');

        plot(h.ax36, abs(output_freq2), 'g', 'LineWidth', 1.5);
        title(h.ax36, '频域匹配滤波输出');
        xlabel(h.ax36, '样点'); ylabel(h.ax36, '幅度');
        grid(h.ax36, 'on');
        hold(h.ax36, 'on');
        [peak_freq, idx_freq] = max(abs(output_freq2));
        plot(h.ax36, idx_freq, peak_freq, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        legend(h.ax36, '输出信号', '峰值位置', 'Location', 'northeast');
        hold(h.ax36, 'off');

        % 性能分析
        input_snr = 10*log10(mean(rx_signal.^2)/mean(rx_noise.^2));
        output_snr_time = 10*log10(max(abs(output_time).^2)/mean(abs(output_time(1:50)).^2));
        output_snr_freq = 10*log10(max(abs(output_freq2).^2)/mean(abs(output_freq2(1:50)).^2));

        % 在状态栏显示性能结果
        statusText = sprintf(['实验3完成！峰值位置 - 时域: %d, 频域: %d | ', ...
            'SNR改善 - 时域: %.1fdB, 频域: %.1fdB'], ...
            idx_time, idx_freq, output_snr_time-input_snr, output_snr_freq-input_snr);
        h.statusLabel.Text = statusText;

        % 显示播放按钮
        h.playBtn1.Visible = 'off';
        h.playBtn2.Visible = 'off';
        h.playBtn3.Visible = 'on';
    end

%% 安全的播放音频函数
    function safe_play_audio(fig_handle, audio_field, fs_field)
        % 从应用数据获取音频数据
        exp_data = getappdata(fig_handle, 'exp_data');

        if ~isfield(exp_data, audio_field) || isempty(exp_data.(audio_field)) || ...
                ~isfield(exp_data, fs_field) || isempty(exp_data.(fs_field))
            msgbox('请先运行实验生成音频数据！', '警告', 'warn');
            return;
        end

        play_audio(exp_data.(audio_field), exp_data.(fs_field));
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

%% 运行UI界面
DFT_signal_processing_ui();