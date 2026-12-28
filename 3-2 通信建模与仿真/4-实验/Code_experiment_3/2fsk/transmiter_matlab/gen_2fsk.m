clc
clear
close all

rng(93);
Fs=1*10^6;            %采样频率
Rb=Fs/16;            %码元速率
Fc=1/4*Fs;              %中频
F1=Fc-Rb;
F2=Fc+Rb;

filename='eie.jpg';
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2fsk\tx2fsk\Tx_2fsk_re_badge.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2fsk\tx2fsk\Tx_2fsk_im_badge.dat';

frame_head1=ones(1,10000);
frame_head2=randi([0,1],1,8192);
LenHead1=length(frame_head1);
LenHead2=length(frame_head2);
LenHead=LenHead1+LenHead2;
[img_bits,a1,a2,a3]=image2bits(filename);
data_2fsk_re=double(img_bits)';
LenData=length(data_2fsk_re);   %数据长度
LenCode=LenData+LenHead;
code_2fsk_re=[frame_head1,frame_head2,data_2fsk_re];
code_2fsk_upsamp_re=rectpulse(code_2fsk_re,Fs/Rb);
code_2fsk_im=zeros(1,LenCode);
code_2fsk_upsamp_im=rectpulse(code_2fsk_im,Fs/Rb);
code_2fsk_upsamp_inv_re=mod(code_2fsk_upsamp_re+1,2);

LenSig=length(code_2fsk_upsamp_re);
dt=1/Fs;
t=0:dt:(LenSig-1)/Fs;
c1=cos(2*pi*F1.*t);  % 载波1信号
c2=cos(2*pi*F2.*t);  % 载波2信号
code_2fsk_moded_re=code_2fsk_upsamp_re.*c2+code_2fsk_upsamp_inv_re.*c1; % 将原始数据分别调制到两个频率
code_2fsk_moded_im=code_2fsk_upsamp_im;

fidre = fopen(filenamere,'w');
if(fidre>0)    
    Sigre = fwrite(fidre,code_2fsk_moded_re,'float32');
else 
    Sigre = 'NULL';
end       
fidim = fopen(filenameim,'w');          
if(fidim>0)
    Sigim = fwrite(fidim,code_2fsk_moded_im,'float32');
else
    Sigim = 'NULL';
end
fclose(fidre);
fclose(fidim);

Sig=complex(code_2fsk_moded_re,code_2fsk_moded_im);

figure;
plot(t(1:1000),code_2fsk_moded_re(1:1000));
title("发送信号时域波形图")
figure;

get_freq_sch(Sig,Fs);
save("C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2fsk\receiver_matlab\parameters_2fsk_badge.mat","data_2fsk_re","frame_head1","frame_head2","LenHead1","LenHead2","LenHead","LenData","LenCode","Fs","Rb","Fc","F1","F2","a1","a2","a3");