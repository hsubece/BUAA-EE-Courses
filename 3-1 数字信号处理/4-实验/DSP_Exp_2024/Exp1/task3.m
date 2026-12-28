clear;
load('C:\Users\86134\Desktop\DSP\Exp1\实验一所需数据文件\fir_coef.mat');
x=audioread("C:\Users\86134\Desktop\DSP\Exp1\实验一所需数据文件\AudioSig.wav");
n1=linspace(0,length(h)-1,length(h));
n2=linspace(0,length(x)+length(h)-2,length(x)+length(h)-1);

figure
stem(n1,h');
xlabel('n');
ylabel('h[n]');

y=conv(x,h);

figure
plot(n2,y');
xlabel('n');
ylabel('y[n]');

audiowrite('FIRFilteredAudio.wav',y,22.05e+3);