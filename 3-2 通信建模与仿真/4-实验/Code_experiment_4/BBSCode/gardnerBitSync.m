function [recvBitSync]=gardnerBitSync(demodrx,factor,BitSync_flag)
%% 由同学们自主完成
% Gardner位同步算法，同时做 20倍下采样 和 判决（转为logical类型）
% 输入变量： demodrx[double] | factor[double] | BitSync_flag[double]
% 输出变量： recvBitSync[logical]
%   demodrx为解调后的一帧信号
%   factor为上采样倍数
%   BitSync_flag为位同步标志位，避免在循环中重复画图
%   recvBitSync为位同步后一帧信号的逻辑值，长度406bit

%% 将demodrx无效数据置零
demodrx(isinf(demodrx)|isnan (demodrx)) = 0;

%% Detection and Correction
signal_len = length(demodrx);
taus = zeros(factor);
for eps = 1:factor
    tau = 0;
    for sample_point = (eps + factor):factor:signal_len
        tau = tau + abs(demodrx(sample_point - factor / 2) * (demodrx(sample_point) - demodrx(sample_point - factor)));
    end
    taus(eps) = tau;
end
[~, eps_min] = min(taus);

sample_point_all = eps_min:factor:signal_len;
recvBitSync = demodrx(sample_point_all);

%% out_signal
if BitSync_flag == 1
    figure;
    plot(demodrx, '-b');
    hold on;
    plot(sample_point_all, recvBitSync, 'ro');
    hold on;
end

%% 判决
recvBitSync = (recvBitSync > 0);

end


    %% Error detection
    %% Safe remind values
    %% tau vector
    %% Correction
%% Mean Squared Error (MSE)

