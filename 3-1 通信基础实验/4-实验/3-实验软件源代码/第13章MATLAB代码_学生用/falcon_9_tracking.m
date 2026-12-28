% 模拟猎鹰9号火箭的发射和回收过程，生成多普勒频移和输入相位
% 根据采样间隔、调制方式、输入噪声方差等调整锁相环的阶数和参数
% 模拟跟踪效果，观察闭环系统零极点、频率响应、跟踪误差、内部寄存器变化等

clear
close all

% ------ 实验可调参数 -------
f0 = 2000; % 初始频率偏差，2kHz
T_s = 1e-4; % 采样间隔，单位秒
threshold = pi/2; % 锯齿型鉴相器的阈值（BPSK输出范围为-pi/2~pi/2；QPSK输出范围为-pi/4~pi/4）
sigma = threshold * 0.2; % 噪声的标准差

% 锁相环的参数
beta1 = 0.2; % beta1越大,带宽越宽,但抗噪能力降低
beta2 = 0.02; 
beta3 = 0.002; % 如果beta3为0，则退化为二阶锁相环
alpha = 1; % 0.99; % 遗忘因子越小, 误差越大, 但响应越灵敏

% 起始跟踪时刻
t_start = -20; % 比如从起飞后30秒处开始跟踪
% ----------------------------

% 固定随机数种子
rng(0);

% 闭环系统传递函数
B = [0, beta1+beta2+beta3, -2*alpha*beta1-alpha*beta2, alpha*alpha*beta1];
A = [1, beta1+beta2+beta3-2*alpha-1, alpha*alpha+2*alpha-2*alpha*beta1-alpha*beta2, alpha*alpha*beta1-alpha*alpha];

% 观察闭环系统的零极点和频率响应
figure(1);
zplane(B,A);
title('闭环系统零极点图');
figure(2);
freqz(B,A);
title('闭环系统频率响应');


% 根据猎鹰9号的若干速度采样点拟合其速度曲线
t = [0 10 20 30 40 50 60 70 80 90 100 110 120 130 140 150]; % 单位，秒
v = [0 105 276 481 729 1031 1280 1639 2085 2639 3262 4033 4881 5877 7058 8108]/3.6; % 单位，m/s
N = 3;
p = polyfit(t,v,N); % 用N阶多项式进行拟合
T_meco = 150; % 从点火到发动机关机共150秒
x = 0:T_s:T_meco; 

% 根据多项式拟合的系数计算任意时刻的速度
y = zeros(1, length(x)) + p(N+1);
for n = 1:N
    y = y + p(n)*x.^(N+1-n);
end

% 根据多项式拟合的系数计算任意时刻的加速度
a = zeros(1, length(x)) + p(N);
for n = 1:N-1
    a = a + (N+1-n)*p(n)*x.^(N-n);
end

T_pre = 20; % 点火之前信号持续的时间
T_fall = 38; % 发动机关机之后信号持续的时间
g_fall = -9.8; % 假设发动机关机后火箭的加速度为-9.8m/s^2
af = [zeros(1, round(T_pre/T_s)), a, g_fall*ones(1, round(T_fall/T_s))]; % 完整的加速度曲线 
xf = [-T_pre:T_s:-T_s, x, T_meco+T_s:T_s:T_meco+T_fall]; % 完整的时间曲线
vf = cumsum(af*T_s); % 完整的速度曲线
fd = vf/0.1 + f0; % 多普勒频移，假设信号波长为0.1m，不考虑速度矢量与观测方向之间的夹角变化
phase_f = cumsum(fd*T_s) * (2*pi); % 完整的相位变化曲线

% 观察火箭的加速度、速度和载波相位变化曲线
figure(3),
plot(xf,af,'k-','linewidth',2)
% title('Acceleration (m/s^2)')
% xlabel('Time (s)')
title('加速度 (m/s^2)')
xlabel('时间 (s)')

figure(4),
plot(xf,vf,'r-','linewidth',2)
% title('Velocity (m/s)')
% xlabel('Time (s)')
title('速度 (m/s)')
xlabel('时间 (s)')

figure(5),
plot(xf,phase_f,'b-','linewidth',2)
% title('Phase (radians)')
% xlabel('Time (s)')
title('相位 (radians)')
xlabel('时间 (s)')


% 模拟锁相环跟踪过程
L = length(phase_f);
pll_in = phase_f + sigma*randn(1, L); % 加噪声以后的相位变化曲线
pll_out = zeros(1, L); % 锁相环的输出相位

alpha_square = alpha*alpha; % alpha的平方
% n_start = 3;
n_start = floor((t_start+T_pre)/T_s) + 3;

pll_reg1 = zeros(1, L); % 环路滤波器中一阶积分支路的寄存器
pll_reg2 = zeros(1, L); % 环路滤波器中二阶积分支路的寄存器
err_d =zeros(1,L);

for i = n_start:L-1
    % 鉴相器
    phase_err = pll_in(i)-pll_out(i); % 真实的相位差
    err_d(i) = mod(phase_err + threshold, threshold*2) - threshold; % 鉴相器的输出
    
    % 环路滤波
    pll_reg1(i) = alpha * pll_reg1(i-1) + beta2 * err_d(i); % 一阶部分
	pll_reg2(i) = 2 * alpha*pll_reg2(i-1) - alpha_square * pll_reg2(i-2) + beta3 * err_d(i); % 二阶部分
    
    % 压控振荡器输出
	pll_out(i+1) = pll_out(i) + pll_reg1(i) + pll_reg2(i) + beta1 * err_d(i);
end


% for i = n_start:L-1
%     % 鉴相器
%     phase_err = pll_in(i)-pll_out(i); % 真实的相位差
%     err_d(i) = mod(phase_err + threshold, threshold*2) - threshold; % 鉴相器的输出
%     
%     % 环路滤波
%     pll_reg1(i) = sigma * pll_reg1(i-1) + G2 * err_d(i); % 一阶部分
% 	pll_reg2(i) = 2*sigma*pll_reg2(i-1) - sigma^2 * pll_reg2(i-2) + G3 * err_d(i); % 二阶部分
%     
%     % 压控振荡器输出
% 	pll_out(i+1) = pll_out(i) + pll_reg1(i) + pll_reg2(i) + G1 * err_d(i);
% end


% 不使用长数组，模拟数字电路中移位寄存器的实现方法
% pll_reg1 = 0; % 环路滤波器中一阶积分支路的寄存器
% pll_reg2 = zeros(1,3); % 环路滤波器中二阶积分支路的寄存器
% 
% for i = 1:L-1
%   phase_err = pll_in(i)-pll_out(i); % 真实的相位差
%   err_d = mod(phase_err + threshold, threshold*2) - threshold; % 鉴相器的输出
%     
% 	pll_reg1 = alpha * pll_reg1 + beta2 * err_d;
% 	pll_reg2(1) = 2 * alpha*pll_reg2(2) - alpha_square * pll_reg2(3) + beta3 * err_d;
% 	pll_reg2(3) = pll_reg2(2);
% 	pll_reg2(2) = pll_reg2(1);
% 	pll_out(i+1) = pll_out(i) + pll_reg1 + pll_reg2(1) + beta1 * err_d;
% end

% 锁相环的输入与输出相位
figure(6),
plot(xf,pll_in,'r-', xf,pll_out,'b--', 'linewidth',2)
title('输入和输出相位(radians)')
xlabel('Time (s)')
legend('\theta_{in}', '\theta_{out}')

% 跟踪误差
figure(7)
track_err = (phase_f-pll_out)/pi;
plot(xf, track_err)
title('跟踪误差(\pi)')
xlabel('Time (s)')
% std_err = sqrt(track_err*track_err'/L)
std_err = std(track_err)

% 观察锁相环内部寄存器的数值
figure(8)
plot(xf(n_start:L-1), pll_reg1(n_start:L-1));
title('PLL寄存器1')
xlabel('Time (s)')

figure(9)
plot(xf(n_start:L-1), pll_reg2(n_start:L-1));
title('PLL寄存器2')
xlabel('Time (s)')

figure(10)
plot(xf(n_start:L-1), err_d(n_start:L-1)/pi);
title('鉴相器输出(\pi)')
xlabel('Time (s)')

