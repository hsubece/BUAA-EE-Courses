% 题目2: 绘制不同 mF 值的调频波幅度频谱
Fs = 1000;              % 采样频率
T = 1;                  % 信号持续时间
t = linspace(0, T, Fs); % 时间向量
f0 = 10;                % 载频
mF_values = [0.5, 1.0, 3.0, 5.0]; % 不同的 mF 值

figure;
for i = 1:length(mF_values)
    mF = mF_values(i);
    % 调频信号：单频正弦调制
    fm = f0 + mF * sin(2*pi*0.5*t);  % 调频信号
    signal = sin(2*pi*f0*t + 2*pi*mF*cumsum(sin(2*pi*0.5*t))); % 调频信号
    
    % 计算傅里叶变换
    Y = fft(signal);
    f = (0:length(Y)-1)*Fs/length(Y); % 频率向量
    amplitude = abs(Y)/length(Y);     % 幅度谱
    
    % 绘制频谱
    subplot(2,2,i);
    plot(f, amplitude);
    title(['调频波幅度频谱 (mF = ', num2str(mF), ')']);
    xlabel('频率 (Hz)');
    ylabel('幅度');
    xlim([0 50]);   % 限制频率范围
    grid on;
end
