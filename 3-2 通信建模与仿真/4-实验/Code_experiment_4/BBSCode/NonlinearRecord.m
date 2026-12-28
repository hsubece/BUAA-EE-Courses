function [NonlinearByte] = NonlinearRecord(recvFrame)
% 记录非线性字节按摇杆控制数据变化的取值
% 若接收到的数据帧长度为144比特，则可先在帧前补充1 1 0 0
% recvFrame = [ones(size(frame,1),1) * [1 1 0 0],frame];
% 第四段控制数据的取值范围是-127 ~ +127
% 输出NonlinearByte为一个255×8数组
% NonlinearByte第i行是第四段控制数据取i-128时的非线性字节
[JoystickData,CntlData] = ConvertJoystick(recvFrame);
numData = size(recvFrame,1);
NonlinearByte = false(2^8-1,8);
indx1 = 117; indx2 = 124;
for i = 1 : numData
    if (isequal(CntlData(i,1:3),zeros(1,3)))
        n = JoystickData(i);
        NonlinearByte(n+128,:) = recvFrame(i,indx1:indx2);
    end
end