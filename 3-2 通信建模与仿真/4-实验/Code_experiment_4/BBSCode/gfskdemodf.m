function [demodrx,f] = gfskdemodf(sig,d_T,fs,freqlist)
% GFSK解调程序——下变频后解调
% 输入——sig：即将解调的信号
% 输入——fs：采样率
% 输入——d_T：
% 输入——Rb：符号速率
% 输出——demodrx：按照离散正交解调法公式计算出的输出
% 第1步：FFT求频点
sigfft = abs(fftshift(fft(sig)));
[~,indx] = max(sigfft);
N = length(sig); n = 1:1:N;
n = n - N/2; n = (n./N).*fs;
f0 = n(indx+1)/1e6;
[~,freqn] = min(abs(freqlist - f0));
f = freqlist(freqn) * 1e6;
% 第2步：下变频
t = (1 : 1 : N); t = t / fs; t = t.';
sig = sig .* exp(-1j*2*pi*f*t);
% 第3步：离散时间正交解调
sig_I = real(sig); sig_Q = imag(sig);
% dQ0 = [sig_Q',zeros(1,d_T)]; d0I = [zeros(1,d_T),sig_I'];
% d0Q = [zeros(1,d_T),sig_Q']; dI0 = [sig_I',zeros(1,d_T)];
% demodrx = d0I.*dQ0 - dI0.*d0Q;
demodrx = zeros(1,length(sig));
for i = (d_T+1):1:length(sig)
    demodrx(i) =  sig_Q(i)*sig_I(i-d_T) - sig_I(i)*sig_Q(i-d_T);
end
% for i = (d_T+1):1:length(sig)
%     demodrx(i) = - sig_Q(i)*(sig_I(i)-sig_I(i-d_T)) + sig_I(i)*(sig_Q(i)-sig_Q(i-d_T));
% end
% demodrx = demodrx ./ (d_T*fs);