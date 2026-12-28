function [fixedbits,variedbits] = findFixedDomin(recvBits)
% 对接收比特矩阵统计每个位置处的0/1百分比
% recvBits：接收比特矩阵
% numframe：接收比特矩阵的行数为接收数据帧数
% frmlength：接收比特矩阵的列数为数据帧长度
numframe = size(recvBits,1);
frmlength = size(recvBits,2);

%% 由同学们自主完成比特矩阵0/1分布统计图绘制
% 横坐标：一帧的比特序号
% 纵坐标：对应比特位置的0/1分布百分比
% ↓↓↓按列求和得到每个位置处1比特个数↓↓↓
one_count = sum(recvBits, 1);
% ↓↓↓数据帧总数减去1比特个数得到0比特个数↓↓↓
zero_count = numframe - one_count;
% ↓↓↓得到0/1比特百分比↓↓↓
percent0 = zero_count / numframe;
percent1 = one_count / numframe;
% ↓↓↓0比特百分比以正值显示，1比特百分比以负值显示↓↓↓
percent1 = - percent1;
figure;
bar(percent0, 'blue');
hold on;
bar(percent1, 'red');

%% 统计固定域和变化域可设置比例：
% 设置fixedthreshold > 0.96可认为是固定域
fixedbits = zeros(1,frmlength);
variedbits = zeros(1,frmlength);
r = 1; s = 1; fixedth = 0.96;
for i = 1 : frmlength
    if (abs(percent0(i)) > fixedth || abs(percent1(i)) > fixedth)
        fixedbits(r) = i;
        r = r + 1;
    else
        variedbits(s) = i;
        s = s + 1;
    end
end
numfixedbits = r - 1;
fixedbits = fixedbits(1:numfixedbits);
numvariedbits = s - 1;
variedbits = variedbits(1:numvariedbits);
disp(['帧结构中固定域总长为',num2str(numfixedbits),'比特，固定域比特序号为：'])
disp(num2str(fixedbits));
disp(['帧结构中变化域总长为',num2str(numvariedbits),'比特，变化域比特序号为：'])
disp(num2str(variedbits));