clc
clear
close all

%% 读取文件
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Rx_FM_re.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Rx_FM_im.dat';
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
Sigabs = Sigabs(1e5 : end);

%% FM解调
Fs = 2e5;
dt = 1/Fs;
fc = 20e3;
N = length(Sigabs);
t = (1:N)*dt;
f = (-N/2:1:N/2-1)/dt/N;

sdt = zeros(1,N);
for i = 1:N-1
    sdt(i) = (Sigabs(i+1)-Sigabs(i))/dt;    % 先微分
end

mo = abs(hilbert(sdt));                     % 希尔伯特变换移相，然后包络检波
mo = mo-mean(mo);                           % 隔直流
mo = mo/max(mo);                            % 归一化

wp=2*pi*1000;ws=2*pi*2000;Ap=1;As=80;       % 低通滤波
[N1,wc]=buttord(wp,ws,Ap,As,'s');
[num,den]=butter(N1,wc,'s');
mo=lsim((tf(num,den)),mo,t);

% 开始播放音频 --> 命令行窗口输入：sound(mo, Fs)
% 停止播放音频 --> 命令行窗口输入：clear sound

%% 画图
figure(1);
plot(t,Sigabs);
title('接收信号');

F_Sigabs=fft(Sigabs);
F_Sigabs_shift=abs(fftshift(F_Sigabs));
figure(2);
plot(f,20*log10(F_Sigabs_shift));
title('接收信号频谱');

figure(3);
plot(t,mo);
title('解调信号');

F_mo=fft(mo);
F_mo_shift=abs(fftshift(F_mo));
figure(4);
plot(f,20*log10(F_mo_shift));
title('解调信号频谱');

Fs = 2e5;
filename = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Receive_tone_FM.wav';
audiowrite(filename, mo, Fs);  % 注意转置为列向量
