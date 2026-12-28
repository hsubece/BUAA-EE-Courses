#=--------------------------------------实验一要求及说明------------------------------------#
编程要求：
能够根据输入参数，构造一阶或二阶传递函数，对一阶系统，要求其单位阶跃响应(不用画图)及2%,5%过渡时间；
对于二阶系统，要求其单位阶跃响应，超调量及2%,5%过渡时间。 

变量说明：
输入变量为flag,parameter1和parameter2，当flag为1时，系统为一阶，parameter1与parameter2分别为K与
T；当flag为2时，系统为二阶，parameter1与parameter2分别为ωn与ξ。

输出变量中，5%过渡时间应命名为ts1，2%过渡时间应命名为ts2，二阶系统的超调量应命名为Mp，阶跃响应应命
名为Y，阶跃响应的时间轴即采样次数向量应命名为T(注意：Y与T应当为行向量，若得到的变量为列向量，请将其
转置)。

文件命名要求：文件命名为"学号_task_1.jl"，文件名及路径中不得出现中文
=#

#---------------------------------------实验一编程模板--------------------------------------#
flag=1;parameter1=1;parameter2=0.25; #输入变量，可修改，用于测试脚本，导入App前请将该行代码注释掉
if flag==1                          #一阶系统
    K=parameter1;                   #参数K
    Ts=parameter2;                  #参数T
    #= ……
    请补全剩下的代码
    …… =#
    num = [K];
    den = [Ts, 1];
    T = tf(num,den); #构造开环传递函数
    sys = feedback(T); #构造闭环传递函数
    step(T); #绘制单位阶跃响应曲线
    # t = 0:0.02:20;
    # y, t, x = step(sys, t, fig = false); #求阶跃响应
    # #计算ts(2%)
    # s = 999
    # while y[s] != 0.98
    #     global s = s - 1
    # end
    # ts = t[s];
    # print("系统闭环传递函数为：\n")
    # print(sys)
    # fprintf("ts = %f\n",ts)
elseif flag==2                      #二阶系统
    w=parameter1;                   #参数ωn
    q=parameter2;                   #参数ξ
    #= ……
    请补全剩下的代码
    …… =#
    num = [w^2];
    den = [1, 2*w*q, 0];
    G = tf(num, den);
    sys = feedback(G);
    step(sys);
    #单位阶跃响应
    t = 0:0.02:20;
    y,t,x = step(sys,t,fig=false);
    #超调量
    ymax = maximum(y);
    Mp = ymax-1;
    #2%过渡时间
    s = 1001
    while y[s] > 0.95 && y[s] < 1.05
        global s = s - 1
    end
    ts = t[s+1];
    fprintf("超调量：%f\n 过渡时间：%f\n",Mp,ts)
end


