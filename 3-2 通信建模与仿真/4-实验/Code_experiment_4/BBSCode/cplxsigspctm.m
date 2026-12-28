function [frq] = cplxsigspctm(sig,fs,drawfig)
% 对复离散信号进行快速傅里叶变换
% 画出幅度谱和相位谱
% complex signal FFT FFTshift draw 
N = length(sig);
sigfft = fft(sig,N);
sigfftshift = fftshift(sigfft);
absfft = abs(sigfftshift);
angfft = angle(sigfftshift);
n = 1:1:N;
n = n - N/2;
n = (n./N).*fs;
if (drawfig)
    figure; plot(n,absfft); title('complex signal FFTshift');
    xlabel('Frequency / Hz'); ylabel('Amplitude Spectrum');
    % figure; plot(n,angfft); title('complex signal FFTshift');
    % xlabel('Frequency / Hz'); ylabel('Phase Spectrum');
end
[~,indx] = max(absfft);
frq = n(indx + 1);