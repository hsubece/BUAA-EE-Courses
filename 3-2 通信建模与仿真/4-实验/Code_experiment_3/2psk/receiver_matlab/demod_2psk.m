clc
clear
close all

%% 读取信号参数与接收信号
load("parameters_2psk_badge.mat");
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2psk\rx2psk\RX_2psk_re_badge_0.25.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2psk\rx2psk\RX_2psk_im_badge_0.25.dat';

%% 处理原始信号为待解调信号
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
start = 10000;    % 画图时截取开始位置
LenMatch = 20000;  % 比对帧头的位数
LenDemod=Fs/Rb*(LenData+LenHead+2*LenMatch); % 截取长度
dt=1/Fs;
SigProcessing = complex(Sigre(1:LenDemod),Sigim(1:LenDemod));

%% 画时域图、频谱
LenPlot=100000;
t=0:dt:(LenPlot-1)*dt;
figure;
Sig_abs=abs(SigProcessing);
plot(t,Sig_abs(1:LenPlot));
title("2PSK接收信号时域图");
figure;
get_freq_sch(SigProcessing(1:LenPlot),LenPlot);

%% 乘以载波，相干解调（去中频），低通滤波
t=0:dt:(LenDemod-1)*dt;
coherent_wave=exp(-1i*2*pi*Fc.*t(1:LenDemod));  % 相干载波
c_wave=SigProcessing.*coherent_wave; % 乘以相干载波
F_cut=2*Rb;                   % 低通滤波器截止频率
filter_order=60;
b3=fir1(filter_order, F_cut/Fs, boxcar(filter_order+1));% 生成fir滤波器系统函数中分子多项式的系数
[h3,w3]=freqz(b3, 1,512);   % 生成fir滤波器的频率响应
filtered_vec=fftfilt(b3,c_wave);

%% 载波同步（使用matlab comm.CarrierSynchronizer）
carrierSync = comm.CarrierSynchronizer( ...
    'SamplesPerSymbol',1, ...
    'Modulation','BPSK');
Sig_to_demod=carrierSync(filtered_vec.');
Sig_to_demod=Sig_to_demod.';

%% Gardner位同步下采样，判决
[demoded_bitstrm, downsampled_sig, samp_points]= gardnerBitSync(Sig_to_demod,Fs/Rb);
demoded_bitstrm2=mod(demoded_bitstrm+1,2);

scatterplot(Sig_to_demod(samp_points(start:start+LenPlot)));
title("载波同步与位同步(下采样)后信号星座图");

%% 计算相关，对比帧头2
Sig_head=1-2*frame_head2;
flag=0;
threshold=LenHead2/3;
decision_values2 = zeros(1,LenMatch);
for pos=1:LenMatch
    test_head=real(downsampled_sig(pos:pos+LenHead2-1));
    test_head_bi=demoded_bitstrm(pos:pos+LenHead2-1);
    test_head_bi = 1-2*test_head_bi;
    decision_value2=sum(test_head_bi.*Sig_head);
    decision_values2(pos)=decision_value2;
end

%% 画匹配帧头2时, 测试帧头和信号帧头的相关性
decision_abs2=abs(decision_values2);
figure;
plot(1:LenMatch,decision_abs2(1:LenMatch));
title("匹配帧头2时测试向量与实际帧头2的相关性");

%% 给出需要匹配帧头3的解调数据向量及下采样数据向量
[~,pos]=max(decision_abs2);
decision_value2=decision_values2(pos);
if decision_value2>threshold
    flag=1;
    decoded_word_head3=demoded_bitstrm(pos+LenHead2:pos+LenHead2+LenData+a1*LenHead3+LenMatch);
end
if decision_value2<-threshold
    flag=2;
    decoded_word_head3=demoded_bitstrm2(pos+LenHead2:pos+LenHead2+LenData+a1*LenHead3+LenMatch);
end

%% 匹配帧头3
Sig_head3=1-2*frame_head3;
threshold3=LenHead3/3;
decision_values3 = zeros(1,LenData+a1*LenHead3+LenMatch);
cnt = 0;
decoded_data=zeros(1,LenData);
poss=zeros(1,a1);
for pos=1:LenData+a1*LenHead3+LenMatch
    test_head_bi=decoded_word_head3(pos:pos+LenHead3-1);
    test_head_bi = 1-2*test_head_bi;
    decision_value3=sum(test_head_bi.*Sig_head3);
    decision_values3(pos)=decision_value3;
    if abs(decision_value3)>threshold3
        decoded_data(cnt*LenData/a1+1:(cnt+1)*LenData/a1)=decoded_word_head3(pos+LenHead3:pos+LenHead3+LenData/a1-1);
        cnt = cnt +1;
        poss(cnt)=pos;
        if cnt==a1
            break;
        end
    end
end

%% 画匹配帧头3时, 测试帧头和信号帧头的相关性
decision_abs3=abs(decision_values3);
figure;
plot(1:LenMatch,decision_abs3(1:LenMatch));
title("匹配帧头3时测试向量与实际帧头3的相关性");

%% 如果帧头比对成功，则计算误码率，并恢复图片；否则宣布解调失败
if flag
    BER=1-sum(data_2psk_re==decoded_data)/LenData;
    fprintf("BER=%.8e\n",BER);
    figure;
    bits2image(decoded_data,a1,a2,a3);
else
    fprintf("cannot find codeword!!\n");
end