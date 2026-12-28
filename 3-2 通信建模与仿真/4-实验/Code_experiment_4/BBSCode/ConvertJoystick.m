function [JoystickData,CntlData] = ConvertJoystick(recvFrame)
% 将接收到的数据帧中的摇杆控制数据
% 若接收到的数据帧长度为144比特，则可先在帧前补充1 1 0 0
% recvFrame = [ones(size(frame,1),1) * [1 1 0 0],frame];
% 由二进制转换为十进制
numrow = size(recvFrame,1);
% numcol = size(recvFrame,2);
% 第1步，去扰码
scrambcode = [   1     1     0     0 ...
0     1     1     1     0     0     0     1     0     0     0     0     1     1     1     1     0     1     0     1     0     1     0     1 ...
0     1     1     0     1     0     0     1     0     1     0     1     1     1     0     1     0     1     0     0     0     1     0     0 ...
1     1     1     0     1     1     1     0     0     1     1     1     1     1     0     1     1     0     1     1     1     0     0     0 ...
1     1     0     0     0     1     0     0     0     1     1     0     0     0     1     0     0     0     0     0     1     0     0     1 ...
1     0     1     0     0     1     1     0     1     0     0     0     1     1     0     0     0     1     0     0     0     1     0     0 ...
1     0     0     1     0     0     0     0     1     0     1     1     0     0     0     1     1     0     1     0     1     1     1     1];
xorFrame = bitxor(ones(numrow,1) * scrambcode, recvFrame);
% 第2步，转为十进制（有符号反码，right-msb）
% 四段控制数据的起止比特序号为：
% 53-58，61-66，69-74，77-84
% 第59、60、67、68、75、76比特为固定域，无需转为十进制
% 非线性字节的起始比特序号为117
% CntlData的前四列为四段控制数据十进制
% CntlData的第五列为四段控制数据的加权和
bitN = [53,61,69,77,117];
CntlData = zeros(numrow,5);
for i = 1 : numrow
    % 转换前三段控制数据的符号位为58、66、74
    for pst = 1 : 3
        p = bitN(pst);
        CntlDatai = xorFrame(i,p:(p+4));
        if (xorFrame(i,p+5)==0)
            CntlData(i,pst) = bi2de(CntlDatai,'right-msb');
        else
            CntlDatain = ~logical(CntlDatai);
            CntlData(i,pst) = -bi2de(CntlDatain,'right-msb');
        end
    end
    p = bitN(4);
    CntlDatai = xorFrame(i,p:(p+6));
    if (xorFrame(i,p+7)==0)
        CntlData(i,4) = bi2de(CntlDatai,'right-msb');
    else
        CntlDatain = ~logical(CntlDatai);
        CntlData(i,4) = -bi2de(CntlDatain,'right-msb');
    end
    CntlData(:,5) = CntlData(:,1) - CntlData(:,2) + CntlData(:,3) + CntlData(:,4);
end
% JoystickData = CntlData(:,5);
% 实验中若仅仅上下摇动了左摇杆，则可只看第四段控制数据
JoystickData = CntlData(:,4);
% figure; plot(JoystickData,'-*'); title('控制数据')