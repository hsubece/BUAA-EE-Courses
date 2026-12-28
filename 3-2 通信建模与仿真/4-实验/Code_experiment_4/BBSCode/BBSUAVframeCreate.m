%% BBSUAVframeCreate.m
%% 无人机遥控信号生成与发送主程序
%%
clc;
close all;
clear;

%%
% 解调后替换基带信号再调制一次
% 先下变频再解调
% 第1步，导入信号
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_4\BBSData\BBSRXre20M_00\BBSRXre20M_00.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_4\BBSData\BBSRXre20M_00\BBSRXim20M_00.dat';
filepath = [filenamere;filenameim];
[Sig] = ReadPathF(filepath);
disp('----第1步：导入信号，已完成----');
fs = 20*1e6;
figp = 40*1e6; [Pxx,f] = PwrSpec(Sig(1:figp),fs);
n = 4; [freqlist] = estimateFreq(Pxx,f,n); figp = length(Sig);
% 第2步，信号检测
DePara = struct(...
    'windL',    200,        'lowerlimit',   0.04,   'minlimit',     1e-4,...
    'fs',       20*1e6,     'drwpic',       false);
[Sigd,Sigbgn,Sigend] = SigDetect(Sig(1:figp),DePara);
disp('----第2步：信号检测，已完成----');
% 第3步，GFSK解调
% 第4步，采样判决
Rb_ch = 1e6; d_T = 3;
numframe = size(Sigbgn,1);
L = 148;
% recvBits用于记录判决得到的数据帧
% 其中每行是一个数据帧
recvBits = zeros(numframe,L);
% nostrm用于记录未能成功解调或判决的信号
% 可能是采集到了非无人机信号，无法解调成功
Sigw = zeros(size(Sigd));

%% 导入帧分析文件
load('frame.mat')
frameDiff = frame; clear frame
[frameDiffhex] = frame2hex(frameDiff);
% recvFrame = [ones(size(frameDiff,1),1) * [1 1 0 0],frameDiff];
recvFrame = frameDiff;
[JoystickData,CntlData] = ConvertJoystick(recvFrame);
CntlData0 = zeros(size(CntlData));
frameUse = zeros(size(frameDiff));
r = 1;
for i = 1 : size(CntlData,1)
    if (isequal(CntlData(i,1:3),zeros(1,3)))
        frameUse(r,:) = frameDiff(i,:);
        r = r + 1;
    end
end
frameUse = frameUse(1:r-1,:);
% recvFrame = [ones(size(frameUse,1),1) * [1 1 0 0],frameUse];
recvFrame = frameUse;
[JoystickData,CntlData] = ConvertJoystick(recvFrame);
% recvFrame = [ones(size(frameUse,1),1) * [1 1 0 0],frameUse];
recvFrame = frameUse;
[NonlinearByte] = NonlinearRecord(recvFrame);
NonlinearBytenew = NonlinearByte;

%% 存储非线性字节表NonlinearByte至当前目录
save NonlinearByte.mat NonlinearByte

%% 产生数据帧
% 生成控制数据流
[controldata] = controlGenerate(NonlinearByte);
% 生成控制数据帧
[frame] = FrameGenerate(controldata,NonlinearByte);

%% 存储生成帧文件
save frameCreate.mat frame
% 以十六进制显示
frame = frame(:,1:148);
numfrm = size(frame,1);
L = size(frame,2)/4;
deCodedhex = char(zeros(numfrm,L));
for i = 1 : numfrm
    binseq = logical(frame(i,:));
    [hexchar] = bin2hex(binseq);
    deCodedhex(i,:) = hexchar;
end
disp('----第3步：生成数据帧，已完成----');

%% 导入相关文件
load('frameCreate.mat');
framec = frame; clear frame
numframe = size(framec,1)-1;
for i = 1 : numframe
    % 首先提取出能量检测法检测出的每一段信号
    sig = Sigd(Sigbgn(i):Sigend(i)+5*1e2);
    % 再对该信号进行GFSK解调，合适的d_T假定为3
    [demodrx,f1] = gfskdemodf(sig,d_T,fs,freqlist);
    % 重新调制后形成信号Sigw
    ModPara = struct('fs', 20*1e6, 'Rb',1e6);
    replace = demodreplace(demodrx,framec(i,:),ModPara);
    if i == 1
        plot(demodrx, 'black-', 'LineWidth', 0.5); hold on;
        plot(replace, 'red-', 'LineWidth', 0.5); hold on;
        title('原始及替换信号波形对比', ...
            'FontName', '宋体', 'FontSize', 16, 'FontWeight', 'bold');
        legend({'原始信号波形','替换信号波形'}, ...
            'Location', 'northwest', 'NumColumns', 1, ...
            'FontName', '宋体', 'FontSize', 16, 'FontWeight', 'bold');
    end
    h = 1;
    % 进行FSK调制形成已调复信号
    sigre = cos(2*pi*h*cumsum(replace));
    sigim = sin(2*pi*h*cumsum(replace));
    sig1 = complex(sigre,sigim);
    % 调制后上变频到该跳的频点
    N = length(sig1); t = (1 : 1 : N); t = t / fs;
    % 原demodrx的包络幅度为约0.2，所以此处也乘0.2
    sig1 = 0.2 * sig1 .* exp(1j*2*pi*f1*t);
    Sigw(Sigbgn(i):Sigbgn(i)+length(sig1)-1) = sig1.';
end
disp('----第4步：生成信号，已完成----');

%% 存储生成的信号：对应GNURadio信号发送流图
filenamere = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_4\BBSData\B200dataTx\BBSre.dat';
filenameim = 'C:\Users\86134\Desktop\Communication modeling and simulation\Code_experiment_4\BBSData\B200dataTx\BBSim.dat';
fid = fopen(filenamere,'w'); data = real(Sigw);
if (fid < 0)
    v = 0;
else
    v = fwrite(fid, data, 'float');
    fclose(fid);
end
fid = fopen(filenameim,'w'); data = imag(Sigw);
if (fid < 0)
    v = 0;
else
    v = fwrite(fid, data, 'float');
    fclose(fid);
end
