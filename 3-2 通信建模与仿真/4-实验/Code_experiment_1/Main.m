%% 读取文件
clc
clear
close all
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_1\Rx_qpsk_re4.dat'; %接收文件的存放地址
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_1\Rx_qpsk_im4.dat';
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
fclose(fidre);
fclose(fidim);
Sig = complex(Sigre,Sigim); %将I、Q两路数据组合为复数形式

%% 画时域图、星座图、频谱图
start = 200000;    %截取开始位置
len = 2^14;      %截取长度
figure(1)
plot(real(Sig(start:start+len)));
xlabel('采样点')
ylabel('信号幅度')
title('时域波形图')
scatterplot(Sig(start:start+len));
title('星座图')

%% 绘制频谱
global fs           % 采样率
fs =2e6;           % 对应GNU Radio中Variable模块的采样率
datarx = Sig(start:start+len);
t = (0:1/fs:((length(datarx)-1)/fs))';
T = t(end);
df = 1/T;
freq = -fs/2 : df : fs/2;
figure(3);
plot(freq,20*log10(abs(fftshift(fft(datarx))/max(abs(fftshift(fft(datarx)))))))   %除max(abs(fftshift(fft(datarx))是为了进行归一化，fftshift将中心频率移到0频，功率是10log10，幅度为20倍
grid on
xlabel('频率(Hz)')
ylabel('幅度(dB)')
title('频谱图')
figure(4);
plot(1:length(Sigim),Sigim); %绘制一路接收的数据，观察数据的起始与截止点，决定数据截取的开始位置和长度。
