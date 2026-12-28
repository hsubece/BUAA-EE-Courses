function [freqlist] = estimateFreq(Pxx,f,n)
% 从功率谱中估计n个频点
% 输入Pxx为功率谱，输入f为功率谱的横坐标
% 输出freqlist为估计的频点，单位与f的单位相同
% 执行完本函数后可用freqlist(2:n) - freqlist(1:n-1)
% 估计频点之间的间隔
% 输入：Pxx功率谱，f频率
% Pxx和f的长度必须一样
P = Pxx ./ max(Pxx);
thP = 0.01;
freqlist = zeros(n,1);
for i = 1 : n
    [~,indx] = max(P);
    freqlist(i) = f(indx+1);
    j = indx;
    while(P(j) > thP)
        P(j) = 0;
        j = j - 1;
    end
    j = indx + 1;
    while(P(j) > thP)
        P(j) = 0;
        j = j + 1;
    end
end
freqlist = sort(freqlist);