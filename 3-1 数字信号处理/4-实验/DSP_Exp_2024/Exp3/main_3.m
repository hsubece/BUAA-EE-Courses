clear;

%% 第一步
x_sim1=[0,0,1,0,1];
x_sim2=[1,2,3,4,5];


y_sim_cconv5=cconv(x_sim1,x_sim2,5);
disp(y_sim_cconv5);
y_sim_cconv8=cconv(x_sim1,x_sim2,8);
disp(y_sim_cconv8);
y_sim_conv=conv(x_sim2,x_sim1);
disp(y_sim_conv);


n1=linspace(0,length(y_sim_conv)-1,length(y_sim_conv));
stem(n1,y_sim_conv);

n2=linspace(0,length(y_sim_cconv8)-1,length(y_sim_cconv8));
stem(n2,y_sim_cconv8);

n3=linspace(0,length(y_sim_cconv5)-1,length(y_sim_cconv5));
stem(n3,y_sim_cconv5);

% ans1=cconv(x_sim1,x_sim2,9);
% disp(ans1);

% ans2=y_sim_conv(6:9)+y_sim_conv(1:5);
% ans3=y_sim_conv(9)+y_sim_conv(1:8);
% disp(ans2);
% disp(ans3);


%% 第二步
x_sim1=[0,0,1,0,1];
x_sim2=[1,2,3,4,5];

y_sim1_fft5=fft(x_sim1,5);
y_sim2_fft5=fft(x_sim2,5);
y_sim_temp=y_sim1_fft5.*y_sim2_fft5;
y_sim_fft5=ifft(y_sim_temp,5);

disp(y_sim1_fft5);
disp(y_sim2_fft5);
disp(y_sim_temp);
disp(y_sim_fft5);

n4=linspace(0,length(y_sim_fft5)-1,length(y_sim_fft5));
stem(n4,y_sim_fft5);

x_sim1_new=[0,0,1,0,1,0,0,0,0];
x_sim2_new=[1,2,3,4,5,0,0,0,0,];
y_sim1_fft9=fft(x_sim1_new,9);
y_sim2_fft9=fft(x_sim2_new,9);
y_sim_temp=y_sim1_fft9.*y_sim2_fft9;
y_sim_fft9=ifft(y_sim_temp,9);

disp(y_sim1_fft9);
disp(y_sim2_fft9);
disp(y_sim_temp);
disp(y_sim_fft9);

y=y_sim_fft9-y_sim_conv;
n5=linspace(0,length(y)-1,length(y));
stem(n5,y);

%% 第三步

clear;
x=audioread("C:\Users\86134\Desktop\DSP\Exp3\实验三所需数据文件\实验三所需数据文件\AudioSig_Seg.wav");
load("C:\Users\86134\Desktop\DSP\Exp3\实验三所需数据文件\实验三所需数据文件\fir_coef.mat");
n6=linspace(0,length(x)-1,length(x));
figure
plot(n6,x);
title('x[n]时域图');


N=length(h)+length(x)-1;
if length(x) < N
    x_new = [x; zeros(N - length(x),1)]; % 补充零
end

if length(h) < N
    h_new = [h; zeros(N - length(h),1)]; % 补充零
end

tic;
X=fft(x_new,N);
H=fft(h_new,N);
toc;
Y=X.*H;
y_aud_fft=ifft(Y,N);


n7=linspace(0,length(y_aud_fft)-1,length(y_aud_fft));
figure
plot(n7,y_aud_fft);
title('y_aud_fft时域图');

tic;
y_aud_conv=conv(h,x);
sub=abs(y_aud_conv-y_aud_fft);
toc;

n8=linspace(0,length(sub)-1,length(sub));
figure
plot(n8,sub);
title('sub时域图');






