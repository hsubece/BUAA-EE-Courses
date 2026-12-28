#=--------------------------------------实验三要求及说明------------------------------------#
编程要求：
能够根据输入参数，构造校正后的系统，并求出校正后系统的5%调节时间ts1,2%调节时间ts2,超调量Mp,截止频率Wcp,相位裕度Pm,单位阶跃响应(不画图)。 

变量说明：
输入变量为flg,parameter1和parameter2，当flg为1时，系统为无校正系统；当flg为2时，系统为超前校正系统，parameter1与parameter2分别为a与
T；当flg为3时，系统为滞后校正系统，parameter1与parameter2分别为b与T。

脚本需要输出的变量与命名为：
5%调节时间应命名为ts1，2%调节时间应命名为ts2，超调量应命名为Mp，阶跃响应应命名为Y，
阶跃响应的时间轴即采样次数向量应命名为T(注意：Y与T应当为行向量，若得到的变量为列向量，请将其转置)，
截止频率命名为Wcp，相位裕度命名为Pm。

文件命名要求：文件命名为"学号_task_3.jl"，文件名及路径中不得出现中文
=#

#---------------------------------------实验三编程模板--------------------------------------#
 #flg=1;parameter1=0.12;parameter2=83.33; #输入变量，可修改，用于测试脚本，导入App前请将该行代码注释掉
if flg==1                          #无校正系统
    num0 = [4];
    den0 = [1, 1, 0];
    G0 = tf(num0, den0);
    numh = [1];
    denh = [1];
    H = tf(numh, denh);
    sys = feedback(G0, H);
    T = 0:0.002:400;
    y,T,X= step(sys, T, fig = false); #求阶跃响应
    T = T';
    #5%调节时间
    s = 200001;
    while y[s] > 0.95 && y[s] < 1.05
        global s = s - 1;
    end
    ts1 = T[s+1];
    #2%调节时间
    s = 200001;
    while y[s] > 0.98 && y[s] < 1.02
        global s = s - 1
    end
    ts2 = T[s+1]
    #超调量
    ymax = maximum(y);
    Mp = ymax-1;
    #截止频率，相位裕度
    using TyControlSystems
    Gm, Pm, Wcg, Wcp = margin(sys, fig = false);
    Wcp = Wcp[1];
    Pm = Pm[1];
    
     #Y = Y';
     fprintf("5调节时间ts1：%f\n 2调节时间ts2：%f\n 超调量Mp:%f\n 截止频率Wcp:%f\n 相位裕度Pm:%f\n",ts1,ts2,Mp,Wcp,Pm);
elseif flg==2                       #超前校正系统
    a=parameter1;                   #参数a
    T=parameter2;                   #参数T
    num0 = [4];
    den0 = [1, 1, 0];
    G0 = tf(num0, den0);
    numc = [a*T,1];
    denc = [T,1];
    Gc = tf(numc, denc);
    G = series(G0, Gc);
    numh = [1];
    denh = [1];
    H = tf(numh, denh);
    sys = feedback(G, H);

    T = 0:0.002:400;
    y, T, X = step(sys, T, fig=false); #求阶跃响应

    #5%调节时间
    s = 200001;
    while y[s] > 0.95 && y[s] < 1.05
        global s = s - 1;
    end
    ts1 = T[s+1];
    #2%调节时间
    s = 200001;
    while y[s] > 0.98 && y[s] < 1.02
        global s = s - 1;
    end
    ts2 = T[s+1];
    #超调量
    ymax = maximum(y);
    Mp = ymax - 1;
    #截止频率，相位裕度
    using TyControlSystems;
    Gm, Pm, Wcg, Wcp = margin(sys, fig=false);
    Wcp = Wcp[1];
    Pm = Pm[1];
    T = T';
    #Y = Y';
    fprintf("5调节时间ts1：%f\n 2调节时间ts2：%f\n 超调量Mp:%f\n 截止频率Wcp:%f\n 相位裕度Pm:%f\n", ts1, ts2, Mp, Wcp, Pm);
elseif flg==3                       #滞后校正系统
    b=parameter1;                   #参数b
    T=parameter2;                   #参数T
    num0 = [4];
    den0 = [1, 1, 0];
    G0 = tf(num0, den0);
    numc = [b * T, 1];
    denc = [T, 1];
    Gc = tf(numc, denc);
    G = series(G0, Gc);
    numh = [1];
    denh = [1];
    H = tf(numh, denh);
    sys = feedback(G, H);

    T = 0:0.002:400;
    y, T, X = step(sys, T, fig=false); #求阶跃响应

    #5%调节时间
    s = 200001;
    while y[s] > 0.95 && y[s] < 1.05
        global s = s - 1;
    end
    ts1 = T[s+1];
    #2%调节时间
    s = 200001;
    while y[s] > 0.98 && y[s] < 1.02
        global s = s - 1;
    end
    ts2 = T[s+1];
    #超调量
    ymax = maximum(y);
    Mp = ymax - 1;
    #截止频率，相位裕度
    using TyControlSystems;
    Gm, Pm, Wcg, Wcp = margin(sys, fig=false);
    Wcp = Wcp[1];
    Pm = Pm[1];
    T = T';
    #Y = Y';
    fprintf("5调节时间ts1：%f\n 2调节时间ts2：%f\n 超调量Mp:%f\n 截止频率Wcp:%f\n 相位裕度Pm:%f\n", ts1, ts2, Mp, Wcp, Pm);
end


