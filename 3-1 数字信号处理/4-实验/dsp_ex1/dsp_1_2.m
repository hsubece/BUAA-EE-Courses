clear all;
close all;

x_sim=[0,0,1,0,1];
h_sim=[2,-1,1,3,2];

y=conv(x_sim,h_sim);

display(y);

n=0:(length(y)-1);

figure;
stem(n,y);
xlabel('n');
ylabel('y_sim');
grid on;