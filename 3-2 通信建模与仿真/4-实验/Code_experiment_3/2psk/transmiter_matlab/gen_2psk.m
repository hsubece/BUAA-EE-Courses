clc
clear
close all

rng(93);
Fs=1*10^6;            %采样频率
Rb=Fs/8;              %码元速率
Fc=Fs/4;              %中频

filename='eie.jpg';
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2psk\tx2psk\Tx_2psk_re_badge.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2psk\tx2psk\Tx_2psk_im_badge.dat';

frame_head1=ones(1,10000);
frame_head2=randi([0,1],1,8192); %解调时匹配的帧头
frame_head3=randi([0,1],1,1024); %分段匹配的帧头
LenHead1=length(frame_head1);
LenHead2=length(frame_head2);
LenHead3=length(frame_head3);

[img_bits,a1,a2,a3]=image2bits(filename);
data_2psk_re=double(img_bits)';
LenData=length(data_2psk_re);   %数据长度
LenHead=LenHead1+LenHead2+a1*LenHead3;
LenCode=LenData+LenHead;

frame_head3_a1=repmat(frame_head3,a1,1);
data_2psk_re_reshaped = reshape(data_2psk_re,length(data_2psk_re)/a1,a1)';
data_2psk_re_head3_reshaped = [frame_head3_a1,data_2psk_re_reshaped];
data_2psk_re_head3=reshape(data_2psk_re_head3_reshaped',1,[]);

code_2psk_re=[frame_head1,frame_head2,data_2psk_re_head3]; % I路信号为原始数据加帧头
code_2psk_moded_re=(-1).^code_2psk_re;  % 2PSK调制映射
code_2psk_upsamp_re=rectpulse(code_2psk_moded_re,Fs/Rb);  % I路信号上采样
code_2psk_moded_im=zeros(1,LenCode);  % Q路信号设为全0
code_2psk_upsamp_im=rectpulse(code_2psk_moded_im,Fs/Rb); % Q路信号上采样

fidre = fopen(filenamere,'w');
if(fidre>0)
    Sigre = fwrite(fidre,code_2psk_upsamp_re,'float32');
else 
    Sigre = 'NULL';
end       
fidim = fopen(filenameim,'w');          
if(fidim>0)
    Sigim = fwrite(fidim,code_2psk_upsamp_im,'float32');
else
    Sigim = 'NULL';
end
fclose(fidre);
fclose(fidim);
Sig=complex(code_2psk_upsamp_re,code_2psk_upsamp_im);

figure;
LenPlot=10000;
dt=1/Fs;
t=0:dt:(LenPlot-1)*dt;
start=Fs/Rb*LenHead+1;
plot(t,code_2psk_upsamp_re(start:start+LenPlot-1));
title("发送信号时域波形图");

figure;
get_freq_sch(Sig,Fs);
save("C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_3\2psk\receiver_matlab\parameters_2psk_badge.mat","data_2psk_re","frame_head1","frame_head2","frame_head3","LenHead","LenHead1","LenHead2","LenHead3","LenData","LenCode","Fs","Rb","Fc","a1","a2","a3");