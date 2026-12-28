clc
clear
close all

%% 读取信号参数与接收信号
load("parameters_qpsk_badge.mat");
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\qpsk\rxqpsk\RX_qpsk_re_badge.dat.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\qpsk\rxqpsk\RX_qpsk_im_badge.dat.dat';

%% 读取数据
LenPlot=100000;
LenDemod=Fs/Rb*(LenData+LenHead)*2; % 截取长度
start = 10000;    % 截取开始位置
dt=1/Fs;
t=0:dt:(LenDemod-1)*dt;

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
SigProcessing = complex(Sigre(1:LenDemod),Sigim(1:LenDemod)).';

%% 画时域图、星座图、频谱
figure;
plot(t(1:LenPlot),real(abs(SigProcessing(1:LenPlot))));
title("原始接收信号绝对值时域图");
scatterplot(SigProcessing(1:LenPlot));
title("接收信号星座图");
figure
get_freq_sch(SigProcessing(1:LenPlot),Fs);

%% 相干解调（去中频）
% 手动引入频偏delta_f
delta_f=240;
%delta_f=600;

t=0:dt:(LenDemod-1)*dt;
coherent_wave_shift=exp(-1i*2*pi*(Fc-delta_f).*t(1:LenDemod));
c_wave=SigProcessing.*coherent_wave_shift;
scatterplot(c_wave(1:LenPlot));

figure;
get_freq_sch(c_wave(start:start+LenPlot),LenPlot);

F_cut=2*Rb;                   % 低通滤波器截止频率
b3=fir1(60, F_cut/Fs, boxcar(61));% 生成fir滤波器系统函数中分子多项式的系数
% fir1函数三个参数分别是阶数，数字截止频率，滤波器类型
% 这里是生成了60阶(61个抽头系数)的矩形窗滤波器
[h3,w3]=freqz(b3, 1,512);   % 生成fir滤波器的频率响应
filtered_vec=fftfilt(b3,c_wave);

figure;
get_freq_sch(filtered_vec(start:start+LenPlot),LenPlot);

%% 载波同步
carrierSync = comm.CarrierSynchronizer( ...
    'SamplesPerSymbol',1, ...
    'Modulation','QPSK');
Sig_to_carrsync_upsamp=carrierSync(filtered_vec.');

figure;
plot(real(Sig_to_carrsync_upsamp(1:LenPlot)));
title("载波同步后信号实部");

figure;
plot(imag(Sig_to_carrsync_upsamp(1:LenPlot)));
title("载波同步后信号虚部");

%% 位同步
symbolSync = comm.SymbolSynchronizer(...
    'SamplesPerSymbol',Fs/Rb, ...
    'NormalizedLoopBandwidth',0.01, ...
    'DampingFactor',1.0, ...
    'TimingErrorDetector','Early-Late (non-data-aided)');

Sig_to_demod=symbolSync(Sig_to_carrsync_upsamp);
scatterplot(Sig_to_demod(start:start+LenPlot),2);
title("载波同步与位同步后信号星座图");

%% 判决
demoded_bitstrm1=pskdemod(Sig_to_demod,M,pi/M);
demoded_bitstrm2=pskdemod(Sig_to_demod.*1i,M,pi/M);
demoded_bitstrm3=pskdemod(-Sig_to_demod,M,pi/M);
demoded_bitstrm4=pskdemod(-Sig_to_demod.*1i,M,pi/M);

%% 比对帧头，确定解调数据
flag=0;
for pos=1:LenCode
    test_vec1=demoded_bitstrm1(pos:pos+LenHead-1)';
    test_vec2=demoded_bitstrm2(pos:pos+LenHead-1)';
    test_vec3=demoded_bitstrm3(pos:pos+LenHead-1)';
    test_vec4=demoded_bitstrm4(pos:pos+LenHead-1)';
    if sum(test_vec1~=frame_head)==0
        flag=1;
        pos=pos+LenHead;
        decoded_word=demoded_bitstrm1(pos:pos+LenData-1)';
        break;
    end
    if sum(test_vec2~=frame_head)==0
        flag=2;
        pos=pos+LenHead;
        decoded_word=demoded_bitstrm2(pos:pos+LenData-1)';
        break;
    end
    if sum(test_vec3~=frame_head)==0
        flag=3;
        pos=pos+LenHead;
        decoded_word=demoded_bitstrm3(pos:pos+LenData-1)';
        break;
    end
    if sum(test_vec4~=frame_head)==0
        flag=4;
        pos=pos+LenHead;
        decoded_word=demoded_bitstrm4(pos:pos+LenData-1)';
        break;
    end
end

%% 如果帧头比对成功，则将译码序列转换为二进制序列，计算误码率与误比特率，并恢复图片；否则宣布解调失败
if flag    
    LenData_bi=2*LenData;
    decoded_data=zeros(1,LenData_bi);
    for i=1:LenData
        decoded_data(2*i-1)=floor(decoded_word(i)/2);
        decoded_data(2*i)=mod(decoded_word(i),2);
    end
    SER=1-sum(decoded_word==data_qpsk)/LenData;
    BER=1-sum(decoded_data==data_qpsk_bi)/LenData_bi;
    fprintf("SER=%f, BER=%f\n", SER, BER);
    figure;
    img_mat=bits2image(decoded_data,a1,a2,a3);
else
    fprintf("cannot find codeword!!\n");
end