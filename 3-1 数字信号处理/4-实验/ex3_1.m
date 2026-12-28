clear all;
close all;

x1=[0,0,1,0,1];
x2=[1,2,3,4,5];

%%cconv
y1=cconv(x1,x2,5);
y2=cconv(x1,x2,8);
disp(y1)
disp(y2)


%%cov
y3=conv(x1,x2);
disp(y3)

%% 绘制图像
figure; % 创建一个新的图形窗口
subplot(3,1,1); % 创建一个3行1列的子图，并定位到第1个
stem(y1, 'filled'); % 使用stem函数绘制y1的离散图形，并填充
title('y1 using cconv with 5 points');
xlabel('Sample');
ylabel('Amplitude');

subplot(3,1,2); % 定位到第2个子图
stem(y2, 'filled'); % 绘制y2的离散图形，并填充
title('y2 using cconv with 8 points');
xlabel('Sample');
ylabel('Amplitude');

subplot(3,1,3); % 定位到第3个子图
stem(y3, 'filled'); % 绘制y3的离散图形，并填充
title('y3 using conv');
xlabel('Sample');
ylabel('Amplitude');