function [dRank0indx,dRank1indx] = findLinearDomin(recvBits)
% 对接收比特矩阵进行秩分析
% 以寻找数据帧中的线性校验域
%   recvBits：接收比特矩阵
% numframe：接收比特矩阵的行数为接收数据帧数
% frmlength：接收比特矩阵的列数为数据帧长度
% numframe = size(recvBits,1);
frmlength = size(recvBits,2);
recvBits = logical(recvBits);
% 方法一：对比特矩阵进行行初等变换化为最简型
% 注意初等变换操作需采用与运算和异或运算

%% 由同学们自主完成秩随比特变化曲线绘制
% 横坐标：一帧的比特序号
% 纵坐标：比特矩阵秩变化情况
frameRank = zeros(1,frmlength);
dRank = zeros(1,frmlength);
dRank(1,1) = 0;
for j = 1:frmlength
    frameRank(j) = MtxLgcRnk(recvBits(:,1:j));
    if(j>=2)
        dRank(1,j) = frameRank(j) - frameRank(j-1);
    end
end
% ↓↓↓自主完成秩随比特变化曲线绘制↓↓↓
figure;
plot(frameRank)

% 统计输出秩增量为0或1的结果
dRank1indx = find(dRank);
dRank0indx = find(~dRank);
