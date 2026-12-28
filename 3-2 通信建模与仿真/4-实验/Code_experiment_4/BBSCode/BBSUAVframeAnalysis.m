%% BBSUAVframeAnalysis.m
%% 无人机测控链路信号帧分析主程序
%%
clc;
close all;
clear;

%% 第1步：导入信号
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_4\BBSData\BBSRXre20M_00\BBSRXre20M_00.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_4\BBSData\BBSRXre20M_00\BBSRXim20M_00.dat';
filepath = [filenamere;filenameim];
[Sig] = ReadPathF(filepath);
disp('----第1步：导入信号，已完成----');

%% 第2步：观察信号的时域波形和频谱
% 设置观察点数为figp，采样率为fs
figure('numbertitle','on','name','Data abs');
figp = 1*1e6;  plot(abs(Sig(1:figp)));
title('Signal Amplitude'); drawfig = true;
xlabel('Sampling Point'); ylabel('Amplitude');
% 采样率需与软件无线电平台上设置的数值一致
% 当使用软件无线电平台以20MHz采样时，设置为20*1e6
fs = 20*1e6;
[~] = cplxsigspctm(Sig(1:figp),fs,drawfig);
disp('----第2步：绘制信号的时域波形和频谱，已完成----');

%% 第3步：信号检测
DePara = struct(...
    'windL',    200,        'lowerlimit',   0.04,   'minlimit',     1e-4,...
    'fs',       20*1e6,     'drwpic',       false);
[Sigd,Sigbgn,Sigend] = SigDetect(Sig,DePara);
disp('----第3步：信号检测，已完成----');

%% 第4步：估计信号的时域特征
[t,dt] = TimeFiture(Sigbgn,Sigend,fs);
disp('----第4步：估计信号的时域特征，已完成----');
disp(['每跳信号的持续时间平均为',num2str(t),...
    'us，相邻跳信号的时间间隔平均为',num2str(dt),'us.']);

%% 第5步：估计信号的频域特征
[Pxx,f] = PwrSpec(Sig(1:figp),fs);
n = 4; [freqlist] = estimateFreq(Pxx,f,n);
df = mean(freqlist(2:n) - freqlist(1:n-1));
disp('----第5步：估计信号的频域特征，已完成----');
disp(['估计出的信号频点为',num2str(freqlist.'),'MHz.'])
disp(['信号频点之间的频率间隔均值为',num2str(df),'MHz.'])

%% 保存相关文件
save("freqlist.mat",'freqlist');
save("Sigd.mat",'Sigd');
save("Sigbgn.mat",'Sigbgn');
save("Sigend.mat",'Sigend');

%% 导入相关文件
load('Sigbgn.mat')
load('Sigend.mat')
load('Sigd.mat')
load('freqlist.mat')

%% 第6步：码元速率估计
numframe = size(Sigbgn,1);
% Rblist用于记录根据每跳信号估计的码率
Rblist = zeros(numframe,1);
% deMod用于存储每跳信号解调后的波形
deMod = cell(numframe,1);
d_T = 3;
for i = 1 : numframe
    % 首先提取出能量检测法检测出的每一段信号
    sig = Sigd(Sigbgn(i):Sigend(i)+5*1e2);
    % 再对该信号进行GFSK解调，合适的d_T假定为3
    [demodrx] = gfskdemodf(sig,d_T,fs,freqlist);
    % 估计码率并记录，单位为MHz
    [Rb] = estimateRb(demodrx);
    Rblist(i) = Rb;
    deMod{i} = demodrx;
end
figure; plot(demodrx); title('一跳信号解调后的波形');
% 可能有个别跳信号码率估计出现明显偏差
% 可将其他大多数相近的码率估计结果的均值
% 作为最终码率估计结果
i = 1;
while (i <= length(Rblist))
    if (Rblist(i) > 1.5e6 || Rblist(i) < 0.5e6)
        Rblist(i) = [];
    else
        i = i + 1;
    end
end
Rb = mean(Rblist);
disp('----第6步：码元速率估计，已完成----');
disp(['码元速率估计值为',num2str(Rb/1e6),'MHz.'])

%% CZT精确估计码元速率
D_CZT = 1;
F0_CZT = 990e3;
point_CZT = 20000;
W_CZT = exp(-1j*2*pi*D_CZT/fs);
A_CZT = exp(1j*2*pi*F0_CZT/fs);
y_CZT = czt(demodrx, point_CZT, W_CZT, A_CZT);
x_aaa = [F0_CZT:D_CZT:F0_CZT+(point_CZT-1)*D_CZT];
figure;
plot(x_aaa, abs(y_CZT));
title("CZT细致分析码元速率")

%% 保存相关文件
save("deMod.mat",'deMod');

%% 设置参数
ts=1/fs;                % 采样周期
factor=round(fs/Rb);    % 采样点数：20

%% 导入相关文件
load('deMod.mat');
load('Sigbgn.mat')
load('Sigend.mat')

%% 第7步：位同步和帧同步
numframe = size(Sigbgn,1); L = 148;
% recvBits用于记录判决得到的数据帧
% 其中每行是一个数据帧
recvBits = zeros(numframe,L);
% nostrm用于记录未能成功解调或判决的信号
% 可能是采集到了非无人机信号，无法解调成功
nostrm = zeros(numframe,1); r = 1;
BitSync_flag = 1;
for i = 1 : numframe-1
    demodrx = deMod{i};

    % 由同学们自主完成
    % Gardner位同步算法，同时做 20倍下采样 和 判决（转为logical类型）
    % 输入变量： demodrx[double] | factor[double] | BitSync_flag[double]
    % 输出变量： recvBitSync[logical]
    %   demodrx为解调后的一帧信号
    %   factor为上采样倍数
    %   BitSync_flag为位同步标志位，防止在循环中重复画图
    %   recvBitSync为位同步后一帧信号的逻辑值，长度406bit
    [recvBitSync] = gardnerBitSync(demodrx,factor,BitSync_flag);
    BitSync_flag = 0;

    % 由同学们自主完成
    % 帧同步算法
    % 输入变量： recvBitSync[logical]
    % 输出变量： recvFrameSync[logical]
    %   recvBitSync为位同步后一帧信号的逻辑值，长度406bit
    %   recvFrameSync为帧同步后一帧信号的逻辑值，长度148bit
    [recvFrameSync] = FrameSync(recvBitSync);

    if (size(recvFrameSync,2) == L && recvFrameSync(1) == 1)
        recvBits(i,:) = recvFrameSync(1,:);
    else
        nostrm(r) = i; r = r + 1;
    end
end
% 去除全零数据帧
recvBits(all(recvBits == 0, 2),:) = [];
disp('----第7步：位同步和帧同步，已完成----');
nostrm = nostrm(1:r-1);
% 以十六进制显示接收到的比特流
frame = recvBits;
% 存储帧文件
save("frame.mat",'frame');
numfrm = size(frame,1);
L = size(frame,2)/4;
deCodedhex = char(zeros(numfrm,L));
for i = 1 : numfrm
    binseq = logical(frame(i,:));
    [hexchar] = bin2hex(binseq);
    deCodedhex(i,:) = hexchar;
end

%% 第8步：数据帧分析
disp('----第8步：寻找固定域和变化域----');
[fixedbits,variedbits] = findFixedDomin(recvBits);
disp('----已完成----');

%% 第9步：寻找线性校验域
disp('----第9步：寻找线性校验域----');
[dRank0indx,dRank1indx] = findLinearDomin(recvBits);
% 同时处于线性域和变化域的是线性校验域
[Checkbits] = LinearCheckDomin(variedbits,dRank0indx);
disp('----已完成----');

%% 第10步：分析线性校验域的CRC多项式
% 说明：比特序号1~52为帧头，可从53起分析CRC多项式
disp('----第10步：分析CRC校验多项式----');
frameforcrc = recvBits(:,53:140);
CRCinvPara = struct('mode','specified','n',88,'k',72,'r',16);
[k,r,n,F,P,polyhex] = CRCinv(frameforcrc,CRCinvPara);
disp('----已完成----');
