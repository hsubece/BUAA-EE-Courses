clc
clear
close all

%% 读取信号参数与接收信号
load("parameters_2fsk_badge.mat");
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2fsk\rx2fsk\RX_2fsk_re_badge.dat.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2fsk\rx2fsk\RX_2fsk_im_badge.dat.dat';

%% 处理原始信号为待解调的接收信号
LenMatch=20000;
LenDemod=Fs/Rb*(LenData+LenHead+LenMatch); % 截取长度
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
Sigre=Sigre';
Sigim=Sigim';
SigProcessing = complex(Sigre(1:LenDemod),Sigim(1:LenDemod));

%% 画时域图、星座图、频谱
start=800000;
LenPlot=100000;
Sig_abs=abs(SigProcessing);
figure;
dt=1/Fs;
t=0:dt:(LenPlot-1)/Fs;
plot(t,Sig_abs(1:LenPlot));
title("2FSK接收信号时域图");
figure;
get_freq_sch(SigProcessing(start:start+LenPlot),Fs);

%% 接收信号经过第一个带通滤波器
filter_order=50;
%  band=1*Rb;
band=3.5*Rb;

delta_band=band/2;
figure;
fp1=(F1-delta_band);             % 第一个带通滤波器频率1
fs1=(F1+delta_band);             % 第一个带通滤波器频率2
b1=fir1(filter_order, [fp1/(Fs/2) fs1/(Fs/2)], boxcar(filter_order+1));% 生成fir滤波器系统函数中分子多项式的系数
% fir1函数三个参数分别是阶数，数字截止频率，滤波器类型
% 这里是生成了filter_order阶(filter_order+1个抽头系数)的矩形窗带通滤波器
[h1,w1]=freqz(b1, 1,512);   % 生成fir滤波器的频率响应
% freqz函数的三个参数分别是滤波器系统函数的分子多项式的系数，分母多项式的系数(fir滤波器分母系数为1)和采样点数(默认)512
band1=fftfilt(b1,SigProcessing);      % 对信号进行滤波，SigProcessing是等待滤波的信号，b1是fir滤波器的系统函数的分子多项式系数
subplot(211)                % 窗口分割成2*1的，当前是第1个子图 
plot(t(1:LenPlot),band1(1:LenPlot),'LineWidth',2) % 绘制经过低通滤波器后的信号
title("待解调信号经过带通滤波器1后的信号");% 标题
xlabel('时间/s');           % x轴标签
ylabel('幅度');             % y轴标签

%% 接收信号经过第二个带通滤波器
fp2=(F2-delta_band);             % 第二个带通滤波器频率1
fs2=(F2+delta_band);             % 第二个带通滤波器频率2
b2=fir1(filter_order, [fp2/(Fs/2) fs2/(Fs/2)], boxcar(filter_order+1));% 生成fir滤波器系统函数中分子多项式的系数
% fir1函数三个参数分别是阶数，数字截止频率，滤波器类型
% 这里是生成了filter_order阶(filter_order+1个抽头系数)的矩形窗带通滤波器
[h2,w2]=freqz(b2, 1,512);   % 生成fir滤波器的频率响应
% freqz函数的三个参数分别是滤波器系统函数的分子多项式的系数，分母多项式的系数(fir滤波器分母系数为1)和采样点数(默认)512
band2=fftfilt(b2,SigProcessing);      % 对信号进行滤波，SigProcessing是等待滤波的信号，b2是fir滤波器的系统函数的分子多项式系数
subplot(212)                % 窗口分割成2*1的，当前是第2个子图 
plot(t(1:LenPlot),band2(1:LenPlot),'LineWidth',2) % 绘制经过低通滤波器后的信号
title("待解调信号经过带通滤波器2后的信号");% 标题
xlabel('时间/s');           % x轴标签
ylabel('幅度');             % y轴标签

figure;
get_freq_sch(band1,LenPlot);
figure;
get_freq_sch(band2,LenPlot);

%% 包络检波（取绝对值），作差信号
env1=abs(band1);
env2=abs(band2);
y=env2-env1; 
figure;
subplot(311)                % 窗口分割成2*1的，当前是第1个子图 
plot(t(1:LenPlot),env1(1:LenPlot),'LineWidth',2) % 绘制经过低通滤波器后的信号
title("信号1带通滤波后的包络");% 标题
xlabel('时间/s');           % x轴标签
ylabel('幅度');             % y轴标签
subplot(312)                % 窗口分割成2*1的，当前是第1个子图 
plot(t(1:LenPlot),env2(1:LenPlot),'LineWidth',2) % 绘制经过低通滤波器后的信号
title("信号2带通滤波后的包络");% 标题
xlabel('时间/s');           % x轴标签
ylabel('幅度');             % y轴标签
subplot(313)                % 窗口分割成2*1的，当前是第1个子图 
plot(t(1:LenPlot),y(1:LenPlot),'LineWidth',2) % 绘制经过低通滤波器后的信号
title("差信号时域波形图");% 标题
xlabel('时间/s');           % x轴标签
ylabel('幅度');             % y轴标签

%% 对差信号做低通滤波
F3=Rb;                   % 低通滤波器截止频率
b3=fir1(60, F3/Fs, boxcar(61));% 生成fir滤波器系统函数中分子多项式的系数
% fir1函数三个参数分别是阶数，数字截止频率，滤波器类型
% 这里是生成了filter_order阶(filter_order+1个抽头系数)的矩形窗滤波器
[h3,w3]=freqz(b3, 1,512);   % 生成fir滤波器的频率响应
% freqz函数的三个参数分别是滤波器系统函数的分子多项式的系数，分母多项式的系数(fir滤波器分母系数为1)和采样点数(默认)512
filtered_vec=fftfilt(b3,y);      % 对信号进行滤波，jt1是等待滤波的信号，b3是fir滤波器的系统函数的分子多项式系数
figure;                  % 绘制第5幅图
subplot(211)                % 窗口分割成3*1的，当前是第1个子图 
plot(t(1:LenPlot),filtered_vec(1:LenPlot),'LineWidth',2) % 绘制经过低通滤波器后的信号
title("差信号经过包络检波器（低通滤波器）后的信号");% 标题
xlabel('时间/s');           % x轴标签
ylabel('幅度');             % y轴标签
subplot(212);               % 窗口分割成3*1的，当前是第3个子图
plot(w3/pi*Fs/2,20*log(abs(h3)),'LineWidth',2); % 绘制滤波器的幅频响应
xlabel('频率/Hz');          % x轴标签
ylabel('幅度/dB');          % y轴标签
title('低通滤波器频谱');    % 标题

%% Gardner位同步
[demoded_bitstrm, downsampled_sig, samp_points]= gardnerBitSync(filtered_vec,Fs/Rb);
demoded_bitstrm2=mod(demoded_bitstrm+1,2);

%% 比对帧头，确定解调数据
Sig_head=1-2*frame_head2;
flag=0;
threshold=LenHead2/3;
LenMatch = 30000;
decision_values = zeros(1,LenMatch);
for pos=1:LenMatch
    test_head_bi=demoded_bitstrm(pos:pos+LenHead2-1);
    test_head_bi = 1-2*test_head_bi;
    decision_value=sum(test_head_bi.*Sig_head);
    decision_values(pos)=decision_value;
end
decision_abs=abs(decision_values);
[~,pos]=max(decision_abs);
decision_value=decision_values(pos);
if decision_value>threshold
    flag=1;
    decoded_word=demoded_bitstrm(pos+LenHead2:pos+LenData+LenHead2-1);
end
if decision_value<-threshold
    flag=2;
    decoded_word=demoded_bitstrm2(pos+LenHead2:pos+LenData+LenHead2-1);
end

%% 画相关性的图
figure;
plot(1:LenMatch,decision_abs(1:LenMatch));
title("匹配帧头时测试向量与实际帧头的相关性");

%% 如果帧头比对成功，则计算误码率，并恢复图片；否则宣布解调失败
if flag
    BER=1-sum(data_2fsk_re==decoded_word)/LenData;
    fprintf("BER=%f\n",BER);
    figure;
    decoded_word=uint8(decoded_word);
    bits2image(decoded_word,a1,a2,a3);
else
    fprintf("cannot find codeword!!\n");
end