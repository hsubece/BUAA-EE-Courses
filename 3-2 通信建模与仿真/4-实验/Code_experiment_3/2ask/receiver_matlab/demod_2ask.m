clc
clear
close all

%% 读取信号参数与接收信号
load("parameters_2ask_badge.mat");
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2ask\rx2ask\RX_2ask_re_badge.dat.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2ask\rx2ask\RX_2ask_im_badge.dat.dat';
LenDemod=Fs/Rb*(LenData+LenHead)*2; % 截取长度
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
start = 50000;    % 截取开始位置
LenSig=max(start+LenDemod,100000);
Sig = complex(Sigre(1:LenSig),Sigim(1:LenSig));
t=0:1/Fs:(LenSig-1)/Fs;
start=50000;

%% 画接收信号时域图、频谱
LenPlot=10000;
figure;
plot(t(start:start+LenPlot),abs(Sig(start:start+LenPlot)));
title("接收信号时域图");
figure;
data_plot = Sig(start:start+LenPlot);
get_freq_sch(data_plot,Fs);

%% 去中频后的星座图
SigProcessing=Sig(start:start+LenDemod-1);

%% 取包络
Sig_abs=abs(SigProcessing);

%% 接收信号幅度归一化
Sig_abs_max=max(Sig_abs);
Sig_abs=Sig_abs/Sig_abs_max;

%% 采样判决
data_to_gardner = (Sig_abs-0.5)*2;
[demoded_bitstrm, demoded_sig, ~] = gardnerBitSync(data_to_gardner,Fs/Rb);

%% 比对帧头，确定解调数据
flag=false;
for pos=1:LenData+LenHead
    test_vec=demoded_bitstrm(pos:pos+LenHead-1);
    if sum(mod(test_vec+frame_head,2))==0
        flag=true;
        break;
    end
end

%% 如果帧头比对成功，则计算误码率，并恢复图片；否则宣布解调失败
if flag
    pos=pos+LenHead;
    decoded_word=demoded_bitstrm(pos:pos+LenData-1);
    err_rate=1-sum(data_2ask_re==decoded_word)/LenData;
    fprintf("BER=%.8e\n",err_rate);
    figure;
    img_mat_decoded=bits2image(decoded_word,a1,a2,a3);
else
    fprintf("cannot find codeword!!\n");
end