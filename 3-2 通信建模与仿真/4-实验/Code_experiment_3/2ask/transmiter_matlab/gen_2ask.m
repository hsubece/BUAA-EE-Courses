clc
clear
close all

rng(93);
Fs=1*10^6;            %采样频率
Rb=Fs/8;              %码元速率
Fc=Fs/4;              %载波频率

%% 读取图片数据为二进制向量
filename='eie.jpg';
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2ask\tx2ask\Tx_2ask_re_badge.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2ask\tx2ask\Tx_2ask_im_badge.dat';

frame_head=[0,1,1,1,1,1,0,1,1,0,0,1,0,0,0,0,0,1,1,1,1,1,0,1,1,0,0,1,0,0,0,0]; %0x EB90EB90
LenHead=length(frame_head);
[img_bits,a1,a2,a3]=image2bits(filename);
data_2ask_re=double(img_bits)';

%% 8倍上采样, 2ASK调制
LenData=length(data_2ask_re);   %数据长度
LenCode=LenData+LenHead;
code_2ask_re=[frame_head,data_2ask_re];  % 原始数据（复信号实部）添加帧头
code_2ask_upsamp_re=rectpulse(code_2ask_re,Fs/Rb);  % 复信号实部上采样
code_2ask_im=zeros(1,LenCode);  % 复信号虚部设为全零向量
code_2ask_upsamp_im=rectpulse(code_2ask_im,Fs/Rb);  % 复信号虚部上采样

%% 写入数据向量到dat文件
fidre = fopen(filenamere,'w');
if(fidre>0)    
    Sigre = fwrite(fidre,code_2ask_upsamp_re,'float32');
else 
    Sigre = 'NULL';
end       
fidim = fopen(filenameim,'w');          
if(fidim>0)
    Sigim = fwrite(fidim,code_2ask_upsamp_im,'float32');
else
    Sigim = 'NULL';
end
fclose(fidre);
fclose(fidim);
Sig=complex(code_2ask_upsamp_re,code_2ask_upsamp_im);

%% 画出信源数据与2ASK脉冲信号
dt=1/Fs;
LenPlot=1000;
figure;
plot(0:dt:(LenPlot-1)*dt,data_2ask_re(1:LenPlot));
title("信源数据");

figure;
plot(0:dt:(LenPlot-1)*dt,code_2ask_upsamp_re(1:LenPlot));
title("2ASK脉冲信号");

%% 存储元信息到 parameters_2ask_badge.mat 文件，供解调时使用
save("C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2ask\receiver_matlab\parameters_2ask_badge.mat","data_2ask_re","frame_head","LenHead","LenData","LenCode","Fs","Rb","Fc","a1","a2","a3");