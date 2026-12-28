function [frame] = FrameGenerate(controldata,NonlinearByte)
% 生成遥控数据帧
% 生成400帧遥控数据帧，每帧150比特
numfrm = 400;
numcol = 150;
% 帧头28比特，帧尾10比特
frmBgn = [1 1 0 0 0 1 1 1 0 0 0 1 0 0 0 0 1 1 1 1 0 1 0 1 0 1 0 1];
frmEnd = [1 0 1 0 1 1 1 1 1 1];
frmBgnl = length(frmBgn);
frmEndl = length(frmEnd);
% 遥控器地址码24比特，按键数据32比特
frmAdrs = [0 1 1 0 1 0 0 1 0 1 0 1 1 1 0 1 0 1 0 0 0 1 0 0];
frmCntr =  [0 1 1 0 0 0 1 0 0 0 0 0 1 0 0 1 1 0 1 0 1 1 1 0 1 0 0 0 1 1 0 0];
frmAdrl = length(frmAdrs);
frmCntl = length(frmCntr);
% 先用扰码初始化数据帧矩阵
scrambcode = [   1     1     0     0 ...
0     1     1     1     0     0     0     1     0     0     0     0     1     1     1     1     0     1     0     1     0     1     0     1 ...
0     1     1     0     1     0     0     1     0     1     0     1     1     1     0     1     0     1     0     0     0     1     0     0 ...
1     1     1     0     1     1     1     0     0     1     1     1     1     1     0     1     1     0     1     1     1     0     0     0 ...
1     1     0     0     0     1     0     0     0     1     1     0     0     0     1     0     0     0     0     0     1     0     0     1 ...
1     0     1     0     1     1     1     0     1     0     0     0     1     1     0     0     0     0     0     0     0     0     0     0 ...
1     0     0     1     0     0     0     0     1     0     1     1     0     0     0     1     1     0     1     0     1     1     1     1 ...
1     1     ];
frame = zeros(numfrm,1) * scrambcode;
% 再填写第四段控制数据：77 ~ 84比特
indx1 = 77; indx2 = 84;
for i = 1 : numfrm
    d = controldata(i);
    if (d >= 0)
        frame(i,indx1:indx2) = de2bi(abs(d),8);
    else
        frame(i,indx1:indx2) = ~de2bi(abs(d),8);
    end
end
% 然后生成并填写非线性字节：117 ~ 124bit
% 从表中查找
indx1 = 117; indx2 = 124;
for i = 1 : numfrm
    d = controldata(i);
    frame(i,indx1:indx2) = NonlinearByte(d+128,:);
end
% 然后加扰码
frame = bitxor(ones(numfrm,1) * scrambcode,frame);
% 最后计算CRC
% 转换成函数
indx1 = 125; indx2 = 140;
data1 = 53; data2 = 124;
P = hex2bin('1021');
% P = logical(([1 P]).');
for i = 1 : numfrm
    BitStrmin = (frame(i,data1:data2)).';
    % 由同学们自主完成
    % CRC校验函数
    % 输入变量： BitStrmin[double] | P[double]
    % 输出变量： calCRCout[logical]
    %   BitStrmin为CRC校验前比特数据，长度72bit
    %   P为CRC生成多项式0x1021，长度16bit
    %   calCRCout为CRC校验后比特数据，长度88bit
    calCRCout = calCRC(BitStrmin,P);
    frame(i,data1:indx2) = calCRCout.';
end
Q = hex2bin('6CD0');
for i = 1 : numfrm
    frame(i,indx1:indx2) = bitxor(frame(i,indx1:indx2),Q);
end
% 转换为2帧正逻辑、2帧负逻辑
% for i = 1:numfrm
%     if (mod(i,4)==1||mod(i,4)==2)
%         frmi = frame(i,:);
%         frmn = ~logical(frmi);
%         frame(i,:) = frmn;
%     end
% end