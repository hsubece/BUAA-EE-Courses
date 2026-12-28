clc;
clear;
close all;
Rb = 1.25e5;
Fs = 1e6;
M = 4;
Fc=2.5e5;

rng(100);
filename='eie.jpg';
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\qpsk\txqpsk\Tx_qpsk_re_badge.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\qpsk\txqpsk\Tx_qpsk_im_badge.dat';

[img_bits,a1,a2,a3]=image2bits(filename);
data_qpsk_bi=double(img_bits)';
LenData=length(data_qpsk_bi)/2;
data_qpsk_I=data_qpsk_bi(1:2:2*LenData);
data_qpsk_Q=data_qpsk_bi(2:2:2*LenData);
data_qpsk=2*data_qpsk_I+data_qpsk_Q;

frame_head=[3,2,2,3,2,1,0,0,3,2,2,3,2,1,0,0]; %0x EB90EB90
LenHead=length(frame_head);
code_qpsk=[frame_head,data_qpsk]; % 加帧头
LenCode=length(code_qpsk);
code_qpsk_upsamp=rectpulse(code_qpsk,Fs/Rb); % 8倍上采样
signal = pskmod(code_qpsk_upsamp,M,pi/4);  % QPSK调制基带复信号
code_qpsk_upsamp_re = real(signal); % QPSK基带信号实部
code_qpsk_upsamp_im = imag(signal); % QPSK基带信号虚部
scatterplot(signal)

fidre = fopen(filenamere,'w');          
if(fidre>0)
    Sigre = fwrite(fidre,code_qpsk_upsamp_re,'float32');
else 
    Sigre = 'NULL';
end
fidim = fopen(filenameim,'w');
if(fidim>0)
    Sigim = fwrite(fidim,code_qpsk_upsamp_im,'float32');
else
    Sigim = 'NULL';
end
fclose(fidre);
fclose(fidim);

figure;
plot(real(signal(1:1000)));
title("QPSK信号实部波形图");

figure;
plot(imag(signal(1:1000)));
title("QPSK信号虚部波形图");
figure;
get_freq_sch(signal,Fs);

save("C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\qpsk\receiver_matlab\parameters_qpsk_badge.mat","data_qpsk","data_qpsk_bi","signal","frame_head","LenHead","LenData","LenCode","Fs","Rb","Fc","M","a1","a2","a3");