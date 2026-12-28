% 线性分析
% 观察锁相环的零极点、频率响应、跟踪特性等

clear
close all
feature('DefaultCharacterSet', 'UTF8');

%% 二阶环
c1=0.18;
c2=0.02;
k=1;
b=[0, k*c1+k*c2, -k*c1];
a=[1, k*c1+k*c2-2, 1-k*c1];
figure('color',[1 1 1]);
zplane(b,a);
title('闭环系统零极点图');
% [vz,vp,vk]=tf2zpk(b,a);
figure('color',[1 1 1]);
freqz(b,a);
title('频率响应');

N=100;
t0=1:100;
x=zeros(1,N);
%x(1) = 1; % 冲激
%x=ones(1,N); % 阶跃
%x(t0)=t0;%相位斜升
x(t0)=t0.^2;%频率斜升
y=filter(b,a,x);
figure,
plot(x,'r-','linewidth',2);
hold on
plot(y,'b--','linewidth',2);
xlabel('n(采样点)');
ylabel('相位');
legend('input','output');
grid on
title('时域响应曲线');

%% 三阶环
g1 = 0.2; %G1越大,带宽越宽,但抗噪能力降低
g2 = 0.02; %G2越大,带宽越大
g3 = 0.002;
sigma = 1; % 0.98; % 遗忘因子越小,误差越大,误差曲线整体与速度/频移变化趋势一致

% % 开环系统传递函数
% Bo = [g1+g2+g3, -2*sigma*g1-sigma*g2, sigma*sigma*g1];
% Ao = [1, -2*sigma, sigma*sigma];
% [H, W]=freqz(Bo,Ao);
% 
% figure(2);
% plot(W/pi, 20*log10(abs(H)),'b-','linewidth',2)
% axis on
% xlabel('Normalized Frequency')
% ylabel('Magnitude (dB)')

% 闭环系统传递函数
B = [0, g1+g2+g3, -2*sigma*g1-sigma*g2, sigma*sigma*g1];
A = [1, g1+g2+g3-2*sigma-1, sigma*sigma+2*sigma-2*sigma*g1-sigma*g2, sigma*sigma*g1-sigma*sigma];

figure('color',[1 1 1]);
zplane(B,A);
title('闭环系统零极点图');

figure('color',[1 1 1]);
freqz(B,A);
title('频率响应');

% [vz,vp,vk]=tf2zpk(B,A); % Discrete-time transfer function to zero-pole conversion


N=100;
t0=1:100;
x=zeros(1,N);
% x(1) = 1; % 冲激
% x=ones(1,N); %阶跃
% x(t0)=t0; %相位斜升
 x(t0)=t0.^2;%频率斜升

y=filter(B,A,x(t0));

figure('color',[1 1 1]);
plot(x(t0),'r-','linewidth',2);
hold on
plot(y,'b--','linewidth',2);
xlabel('n(采样)');
ylabel('相位');
legend('input','output');
grid on
title('时域响应曲线');
