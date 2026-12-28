clc
clear
% close all

%% 读取音频信号
[y, Fs] = audioread("canon.wav");       % 将音频数据从wav文件中读出
                                        % y表示wav文件中的声音数据，Fs表示音频采样
% [y, Fs] = audioread("Stars.ogg");       % 将音频数据从wav文件中读出
% 开始播放音频 --> 命令行窗口输入：sound(y, Fs)
% 停止播放音频 --> 命令行窗口输入：clear sound

dt = 1/Fs;
t = (1.5*Fs : floor(size(y)/2))*dt;     % 将横坐标点数转换为时间
                                        % 这里(1.5*Fs : size(y))是根据自己想要播放wav文件中哪个时间段自己修改
t = t';

y = 100*y(1.5 * Fs : floor(size(y)/2));	% 截取15秒到音频结束
mt = y/max(y);                          % 归一化

%% 调制正弦波
% data_len = 1e5;
% Fs = 2e5;
% dt = 1/Fs;
% t = (1:data_len)*dt;
% 
% f1 = 2e2;
% mt = sin(2*pi*f1*t);
% mt = mt/max(mt);

%% AM调制
A0=2;
% A0=0;
fc=50e3;            %载波频率
c=cos(2*pi*fc*t);
st=(A0+0.6*mt).*c;      %已调信号
st=0.1*st;

%% 画图
N=length(mt);
f=(-N/2:1:N/2-1)/dt/N;
M=fft(mt);
Mh=abs(fftshift(M)); % 基带信号频谱
C=fft(c);
Ch=abs(fftshift(C)); % 载波信号频谱
S=fft(st);
Sh=abs(fftshift(S)); % 已调信号频谱
figure(1);
plot(t,c);
title('载波信号');
figure(2);
plot(t,mt);
title('基带信号');
figure(3);
plot(t,st);
title('已调信号');
figure(4);plot(f,20*log10(Mh));
title('基带信号频谱');
figure(5);plot(f,20*log10(Sh));
title('已调信号频谱');

%% 存储至文件
loadData1 = real(st);
loadData2 = imag(st);
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Tx_AM_re.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Tx_AM_im.dat';
fidre = fopen(filenamere,'w');          
if(fidre>0)    
    Sigre = fwrite(fidre,loadData1,'float32');
else 
    Sigre = 'NULL';
end       
fidim = fopen(filenameim,'w');          
if(fidim>0)    
    Sigim = fwrite(fidim,loadData2,'float32');
else 
    Sigim = 'NULL';
end       
fclose('all');
