clear;
x_list=[0,0,1,0,1];
h_list=[2,-1,1,3,2];

ans=conv(x_list,h_list);

n=linspace(0,8,9);

stem(n,ans,"filled");
xlabel('n');
ylabel('y[n]');