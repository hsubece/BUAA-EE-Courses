function [calCRCout] = calCRC(BitStrmin,P)
% 由同学们自主完成
% CRC校验函数
% 输入变量： BitStrmin[double] | P[double]
% 输出变量： calCRCout[logical]
%   BitStrmin为CRC校验前比特数据，长度72bit
%   P为CRC生成多项式0x1021，长度16+1=17bit
%   calCRCout为CRC校验后比特数据，长度88bit
% 校验位：88bit-72bit=16bit
% ↓↓↓CRC计算↓↓↓
P=[1, P];
lenP = length(P);
BitStrmin = BitStrmin.';
lenBitStrmin = length(BitStrmin);
Cx = [BitStrmin, zeros(1,16)];
for i=1:lenBitStrmin
    if Cx(i) == 1
        Cx(i:i+lenP-1) = xor(Cx(i:i+lenP-1), P);
    end
end

disp(Cx(lenBitStrmin+1:end))
calCRCout = [BitStrmin, Cx(lenBitStrmin+1:end)];