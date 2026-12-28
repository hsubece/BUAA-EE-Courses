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
#flag=2;parameter1=1;parameter2=0.707; #输入变量，可修改，用于测试脚本，导入App前请将该行代码注释掉
if flag == 1                          #一阶系统
    K = parameter1                   #参数K
    Ts = parameter2                  #参数T
    #= ……
    请补全剩下的代码
    …… =#
    num = [K]
    den = [Ts, 1]
    G = tf(num, den) #构造闭环传递函数
    #step(G); #绘制单位阶跃响应曲线
    t = 0:0.001:20
    T = transpose(t)
    Y, t, x = step(G, t, fig=false) #求阶跃响应
    #5%过渡时间
    s1 = 20001
    while Y[s1] > 0.95 && Y[s1] < 1.05
        global s1 = s1 - 1
    end
    ts1 = T[s1+1]
    #2%过渡时间
    s2 = 20001
    while Y[s2] > 0.98 && Y[s2] < 1.02
        global s2 = s2 - 1
    end
    ts2 = T[s2+1]

    fprintf("过渡时间（0.02）：%f\n 过渡时间（0.05）：%f\n", ts2, ts1)
elseif flag == 2                      #二阶系统
    w = parameter1                   #参数ωn
    q = parameter2                   #参数ξ
    #= ……
    请补全剩下的代码
    …… =#
    num = [w^2]
    den = [1, 2 * w * q, 0]
    G = tf(num, den)#开环
    sys = feedback(G)#闭环
    # step(sys);
    #单位阶跃响应
    t = 0:0.005:400
    T = transpose(t)
    Y, t, x = step(sys, t, fig=false)
    #超调量
    ymax = maximum(Y)
    Mp = ymax - 1
    #5%过渡时间
    s1 = 80001
    while Y[s1] > 0.95 && Y[s1] < 1.05
        global s1 = s1 - 1
    end
    ts1 = T[s1+1]
    #2%过渡时间
    s2 = 80001
    while Y[s2] > 0.98 && Y[s2] < 1.02
        global s2 = s2 - 1
    end
    ts2 = T[s2+1]
    fprintf("超调量：%f\n 过渡时间（0.02）：%f\n 过渡时间（0.05）：%f\n", Mp, ts2, ts1)
end

