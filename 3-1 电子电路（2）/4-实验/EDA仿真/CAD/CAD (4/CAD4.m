b=0:0.1:180;
a0=(sin(b/180*pi)-(b/180*pi).*cos(b/180*pi))./(pi*(1-cos(b/180*pi)));
a1=(b/180*pi-sin(b/180*pi).*cos(b/180*pi))./(pi*(1-cos(b/180*pi)));
a2=2*(sin(2*b/180*pi).*cos(b/180*pi)-2*cos(2*b/180*pi).*sin(b/180*pi))./(2*pi*3*(1-cos(b/180*pi)));
a3=2*(sin(3*b/180*pi).*cos(b/180*pi)-3*cos(3*b/180*pi).*sin(b/180*pi))./(3*pi*8*(1-cos(b/180*pi)));
n=((b/180*pi-sin(b/180*pi).*cos(b/180*pi))./(pi*(1-cos(b/180*pi))))./((sin(b/180*pi)-(b/180*pi).*cos(b/180*pi))./(pi*(1-cos(b/180*pi))));

figure(1)
plot(b,a0,'b',b,a1,'y',b,a2,'r',b,a3,'g');
axis([0 180 -0.1 0.6]);
xlabel('b');
ylabel('a');
title('余弦脉冲的谐波分解系数');
legend('a0','a1','a2','a3');

figure(2)
plot(b,n,'b');
axis([0 180 0 2.5]);
xlabel('b');
ylabel('a1/a0');
title('基波和直流的比值');