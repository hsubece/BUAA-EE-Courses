%% 画频谱：
function get_freq_sch(Data,Fs)

sps = 1;
Fs      = Fs * sps;     % 时间采样率,时间采样间隔为1/fs秒
t       = (0:1/Fs:((length(Data)-1)/Fs))';
T       = t(end);
df      = 1/T;
freq    = -Fs/2 : df : Fs/2;
% Figure = Figure+2;
% figure(Figure)
% subplot(1,2,1);
plot(freq,20*log10(abs(fftshift(fft(Data))/max(abs(fftshift(fft(Data)))))))
% ylim([-100,10])
grid on
xlabel('频率/Hz')
title('频谱')
