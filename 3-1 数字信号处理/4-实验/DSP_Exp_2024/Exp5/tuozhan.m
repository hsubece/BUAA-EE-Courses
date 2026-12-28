% 定义参数
fs = 500;  % 采样频率，选择一个合理的采样频率，例如 500 MHz
f1 = 125;  % 通带下限（125 MHz）
f2 = 155;  % 通带上限（155 MHz）
f3 = 85;   % 阻带下限（85 MHz）
f4 = 110;  % 阻带上限（110 MHz）

% 归一化频率
wn1 = f1 / (fs / 2);  % 通带下限的归一化频率
wn2 = f2 / (fs / 2);  % 通带上限的归一化频率
wn3 = f3 / (fs / 2);  % 阻带下限的归一化频率
wn4 = f4 / (fs / 2);  % 阻带上限的归一化频率

% 使用窗函数法设计带通滤波器
n = 100;  % 滤波器阶数
b = fir1(n, [wn1 wn2], 'bandpass');  % 设计带通滤波器

% 频率响应
[H, f] = freqz(b, 1, 1024, fs);  % 计算频率响应

% 绘制幅频响应
figure;
subplot(2, 1, 1);
plot(f, abs(H));
title('幅频响应');
xlabel('频率 (Hz)');
ylabel('幅度');
grid on;

% 绘制相频响应
subplot(2, 1, 2);
plot(f, angle(H) * 180 / pi);  % 相位响应以度为单位
title('相频响应');
xlabel('频率 (Hz)');
ylabel('相位 (度)');
grid on;
