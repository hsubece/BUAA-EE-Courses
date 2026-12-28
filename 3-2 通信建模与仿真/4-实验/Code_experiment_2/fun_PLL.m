function [vco_out] = fun_PLL(Sigin, Fc, Fs)
%% PLL锁相环

%% 参数设置
fs = Fs;                    % 采样频率
fc = Fc;                    % 输入信号频率
Kp = 1e-2;                  % 比例增益
Ki = 1e-5;                  % 积分增益
Kd = 1e-5;                  % 微分增益
N = length(Sigin);          % 仿真步数
phi_err = zeros(1, N);      % 相位差数组
integ_err = zeros(1, N);    % 初始化积分误差
vco_out = zeros(1, N);      % 初始化VCO输出
theta = zeros(1, N);        % 初始化相位
d_theta = zeros(1, N);      % 初始化相位增量

%% PLL锁相环
for n = 2:N
    phi_err(n) = vco_out(n-1) - Sigin(n-1);     % 计算相位差
    integ_err(n) = integ_err(n) + phi_err(n);   % 更新积分误差
    d_theta(n) = ...                            % PID控制
        Kp * phi_err(n) + ...
        Ki * integ_err(n) + ...
        Kd * (phi_err(n) - phi_err(n-1));
    theta(n) = theta(n-1) + d_theta(n);         % 更新相位
    vco_out(n) = cos(2*pi*(fc+theta(n))*n/fs);  % 更新VCO输出
end

%% 绘制结果
t = (1:100);
figure;
subplot(2, 1, 1);
plot(t, vco_out(t));
title('振荡器输出');
xlabel('采样点');
ylabel('幅值');
subplot(2, 1, 2);
plot(t, phi_err(t));
title('相位差');
xlabel('采样点');
ylabel('相位差');
