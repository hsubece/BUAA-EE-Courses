% 估计GFSK解调后信号的码元速率
function [Rb] = estimateRb(sig)

rx = sig; L = length(rx);
drx = rx(2:L) - rx(1:L-1);
drx = drx(3000:L-1);
% figure; plot(drx);
drxfft = abs(fft((drx).^2));
drxfft = fftshift(drxfft);
fs = 20*1e6; N = length(drxfft);
n = 0:1:N-1; n = n - N/2; n = (n./N).*fs;
% figure; plot(n/1e6,drxfft);
[drxfftmax,ind0] = max(drxfft);
i = ind0;
while (i > 1)
    if (drxfft(i) > 0.4*drxfftmax)
        i = i - 1;
    else
        ind1 = i;
        break
    end
end
i = ind0;
while (i < length(drxfft)-1)
    if (drxfft(i) > 0.4*drxfftmax)
        i = i + 1;
    else
        ind2 = i;
        break
    end
end
drxfft(ind1:ind2) = zeros(1,ind2-ind1+1);
[~,indx] = max(drxfft);
Rb = abs(n(indx));