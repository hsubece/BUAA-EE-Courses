function [Pxx,f] = PwrSpec(Sig,fs)
% 绘制信号的功率谱
% 输出Pxx为功率谱，输出f为功率谱的横坐标
% f的单位为MHz
% a = 0; b = 10;
% Sig = Sig(round(a*L/10+1):round(b*L/10));
% pwr = sum(abs(Sig) .^ 2) / numel(Sig);
% disp(['信号平均功率为',num2str(pwr)]);
% figure; plot(abs(Sig));
L = numel(Sig); Od = 2^8; Nfft = 2 * L;
Pxx = pyulear(Sig,Od,Nfft);
P = fftshift(Pxx); % P = Pxx; 
N = length(P); n = 1:1:N; n = n - N/2;
n = (n./N).*fs; f = n / 1e6;
% Pm = max(P); P = P./Pm;
Pxx = P;
% figure('Name','Power Spectrum of Signal','NumberTitle','on');
% plot(f,P,'-'); tle = title('Power Spectrum','fontsize',12);
% tle.FontWeight = 'bold'; tle.FontName = 'Times New Roman';
% xlb = xlabel('f/MHz','fontsize',12); 
% ylb = ylabel('Spectrum','fontsize',12);
% xlb.FontName = 'Times New Roman';
% ylb.FontName = 'Times New Roman';
% grid on