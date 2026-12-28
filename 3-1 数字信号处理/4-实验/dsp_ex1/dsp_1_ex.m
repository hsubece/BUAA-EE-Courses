% 读取语音信号
[audio_signal, fs] = audioread('AudioSig.wav');  % 语音信号

% 定义 FIR 单位脉冲响应
h = [0.2, 0.5, 0.8, 0.5, 0.2];  % 示例单位脉冲响应
% 线性卷积计算
linear_conv = conv(audio_signal, h);

% 翻转 h[n] -> h[-n]，计算互相关
h_reversed = flip(h);  % 翻转脉冲响应
cross_corr = xcorr(audio_signal, h_reversed);  % 互相关
% 对比线性卷积和互相关的结果
len_diff = length(cross_corr) - length(linear_conv);
if len_diff > 0
    % 调整两结果的长度对齐
    linear_conv = [zeros(floor(len_diff/2), 1); linear_conv; zeros(ceil(len_diff/2), 1)];
end

% 验证两结果是否相同
is_equal = isequal(round(linear_conv, 6), round(cross_corr, 6));  % 四舍五入以避免数值误差
disp(['线性卷积和互相关验证结果: ', num2str(is_equal)]);
% 保存结果为音频文件
audiowrite('linear_conv.wav', linear_conv, fs);
audiowrite('cross_corr.wav', cross_corr, fs);

% 播放音频
disp('播放线性卷积结果:');
sound(linear_conv, fs);
pause(length(linear_conv)/fs + 1);  % 等待音频播放完毕

disp('播放互相关结果:');
sound(cross_corr, fs);

% 定义测试信号和核
x = [1, 2, 3];
h = [1, 0, -1];

% 使用 conv 函数计算卷积
conv_result = conv(x, h, 'full');

% 使用 xcorr 函数计算互相关
cross_corr_result = xcorr(x, h);

% 调用库函数（假设是 convolution1dLayer）
% 模拟深度学习过程中的行为 (这里需要具体实现方式，通常是内部互相关)

disp('卷积结果:');
disp(conv_result);

disp('互相关结果:');
disp(cross_corr_result);

