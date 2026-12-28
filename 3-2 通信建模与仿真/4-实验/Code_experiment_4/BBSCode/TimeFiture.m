function [t,dt] = TimeFiture(Sigbgn,Sigend,fs)
% 根据能量检测法检出的信号起止点估计时域特征
% t为每跳信号持续的时间，单位为微秒
% dt为相邻跳信号的时间间隔，单位为微秒
t = Sigend - Sigbgn;
t = mean(t) ./ fs * 1e6;
dt = Sigbgn(2 : end) - Sigbgn(1 : end-1);
dt = mean(dt) ./ fs * 1e6;