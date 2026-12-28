clc
clear
% close all 

%% 读取音频信号
[y, Fs] = audioread("canon.wav");       % 将音频数据从wav文件中读出
                                        % y表示wav文件中的声音数据，Fs表示音频采样

% 开始播放音频 --> 命令行窗口输入：sound(y, Fs)
% 停止播放音频 --> 命令行窗口输入：clear sound

dt = 1/Fs;
t = (1.5*Fs : floor(size(y)/2))*dt;     % 将横坐标点数转换为时间
                                        % 这里(1.5*Fs : size(y))是根据自己想要播放wav文件中哪个时间段自己修改
t = t';

y = 100*y(1.5 * Fs : floor(size(y)/2));	% 截取15秒到音频结束
mt = y/max(y);                          % 归一化

%% FM调制
fc = 20e3;  % 载波频率
kf = 10e4;  % 调频系数

pt = zeros(length(t),1);
for ii = 1:length(t)-1          % 先积分
    pt(ii+1)=pt(ii)+mt(ii)*dt;
end

st = cos(2*pi*fc*t + kf*pt);    % 再调相

%% 画图
figure(1);
plot(t,mt);
title('基带信号');
figure(2);
plot(t,st);
title('调频信号');

N = length(mt);
f = (-N / 2:1:N/2-1)*Fs/N;
ST = fft(st);
STh = abs(fftshift(ST));
figure(3);
plot(f,STh);
title('调频信号频谱');

%% 存储至文件
loadData1 = real(st);
loadData2 = imag(st);
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Tx_FM_re.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_2\Tx_FM_im.dat';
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
