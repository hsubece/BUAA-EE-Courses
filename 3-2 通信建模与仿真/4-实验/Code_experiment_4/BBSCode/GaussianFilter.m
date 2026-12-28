function [FilterdSignal] = GaussianFilter(Signal,FilterPara)
% 使用高斯滤波器平滑信号
L = length(Signal);
BTb = FilterPara.BTb;
Tb = FilterPara.Tb;
fs = FilterPara.fs;
B = BTb/Tb;
l2 = 0.693;
sigm = sqrt(l2)/(2*pi*B);
gau2 = zeros(1,L);
gau2(1) = 1;
for i=1:L/2
%     gau(i) = exp(-c*(i-1)^2);
    gau2(i) = exp(-((i-1)/fs)^2/2/sigm^2)/(sqrt(2*pi)*sigm);
    gau2(L-i+1) = gau2(i);
end
gau2(L/2+1) = gau2(L/2);
if (FilterPara.drwpic)
    figure; plot(fftshift(gau2)); title('高斯滤波器');
end
% 通过高斯滤波器用频域相乘法
uf = fft(Signal)/max(abs(fft(Signal)));
if (FilterPara.drwpic)
    figure; plot(abs(fftshift(uf))); title('滤波前频谱');
end
uff = uf.*fft(gau2)/max(abs(fft(gau2)));
if (FilterPara.drwpic)
    figure; plot(abs(fftshift(uff))); title('滤波后频谱');
end
Di = real(ifft(uff)); 
if (FilterPara.drwpic)
    figure; plot(Di); title('滤波后数据')
end
FilterdSignal = Di; %  ./ max(Di);