clc
clear
% close all

%% 读取文件
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Rx_AM_re.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Rx_AM_im.dat';
fidre = fopen(filenamere,'r');
if(fidre>0)
    Sigre = fread(fidre,'float32');
else
    Sigre = NULL;
end
fidim = fopen(filenameim,'r');
if(fidim>0)
    Sigim = fread(fidim,'float32');
else
    Sigim = NULL;
end

Sig = complex(Sigre,Sigim);
Sigabs = abs(Sig).*cos(angle(Sig));
Sigabs = Sigabs/max(Sigabs);
% Sigabs = Sigabs(1e5 : end);

%% AM相干解调
fc = 50e3;      % 载波频率
Fs = 2e5;       % 采样频率
dt = 1/Fs;      % 采样间隔
N = length(Sigabs);
t = (1:N)*dt;
f = (-N/2:1:N/2-1)/dt/N;

% c = fun_PLL(Sigabs, fc, Fs);            % 提取相干载波
c = cos(2*pi*fc/Fs*(0:1:(N-1)));
y = 2*c.*Sigabs';                       % 相干解调

wp=2*pi*1000;ws=2*pi*2000;Ap=1;As=80;   % 低通滤波
[N1,wc]=buttord(wp,ws,Ap,As,'s');
[num,den]=butter(N1,wc,'s');
y1=lsim((tf(num,den)),y,t);

% Wn = 2e3/(Fs/2);
% n_order = 101;
% b = fir1(n_order,Wn,'low');
% y1 = filter(b,1,y);

% figure
% plot(y1,'b-'); hold on;
% plot(y1_2,'--*r'); hold on;

A = mean(y1);
y2 = y1-A;                              % 去直流
y2 = y2/max(y2);                        % 归一化

% start = 2e5;
% stop = 9e5;
% t = t(start:stop);
% f = f(start:stop);
% Sigabs = Sigabs(start:stop);
% y2 = y2(start:stop);

% 开始播放音频 --> 命令行窗口输入：sound(y2, Fs)
% 停止播放音频 --> 命令行窗口输入：clear sound

%% 画时频域波形图
figure;
plot(t,Sigabs);
title('接收信号');

F_Sigabs=fft(Sigabs);
F_Sigabs_shift=abs(fftshift(F_Sigabs));
figure;
plot(f,20*log10(F_Sigabs_shift));
title('接收信号频谱');

figure;
plot(t,y2);
title('解调信号');

F_y2=fft(y2);
F_y2_shift=abs(fftshift(F_y2));
figure;
plot(f,20*log10(F_y2_shift));
title('解调信号频谱');

Fs = 2e5;
filename = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Receive_tone.wav';
audiowrite(filename, y2, Fs);  % 注意转置为列向量
