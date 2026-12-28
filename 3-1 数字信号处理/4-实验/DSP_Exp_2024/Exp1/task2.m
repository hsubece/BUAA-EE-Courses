clear;
load('C:\Users\86134\Desktop\DSP\Exp1\实验一所需数据文件\iir_coef.mat');
x=audioread("C:\Users\86134\Desktop\DSP\Exp1\实验一所需数据文件\AudioSig.wav");
n=linspace(0,length(x)-1,length(x));

figure
plot(n,x');
xlabel('n');
ylabel('x[n]');

y=filter(c,a,x);

figure
plot(n,y');
xlabel('n');
ylabel('y[n]');

audiowrite('IIRFilteredAudio.wav',y,22.05e+3);