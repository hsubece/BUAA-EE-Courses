function [Sigd,bgnlist,endlist] = SigDetect(Sigo,DePara)
% 基于能量检测法的信号检测
% 输入结构体DePara包含的成员有：
% ——成员1，windL，表示信号检测窗长
% ——成员2，lowerlimit，表示信号检测下限
%                     复信号的模高于lowerlimit时认为信号存在
% ——成员3，minlimit，用于细检测信号起止点
% ——成员4，fs，表示信号采样率
% ——成员5，drwpic，信号检测完成后是否画图
% 细检测思路：当窗长windL的条件满足时
% 向窗外延申至复信号的模小于minlimit，作为信号起止点
% 输出变量Sigd为检测后的信号（信号不存在的区间置零）
% 输出变量bgnlist,endlist为信号存在区间的起止点列表
% 首先提取信号模的包络
s = abs(Sigo);
w = DePara.windL;
ns = DePara.lowerlimit;
nd = DePara.minlimit;
L = length(s); n = mod(L,w);
if (n > 0)
    s = [s;zeros(n,1)];
end
L = length(s); g = L / w;
for i = 1 : g
    s((i-1)*w+1:i*w) = max(s((i-1)*w+1:i*w)) * ones(w,1);
end
% 粗检测信号起止点
bgnlist = zeros(g,1);
endlist = zeros(g,1);
i = 1; n = 1;
while (i < g - 1)
    ind1 = (i-1) * w + 1;
    ind2 = i * w + 1;
    if (s(ind2) - s(ind1) > 0.5 * s(ind1) && s(ind1) <= ns && s(ind2) >= ns)
        j = i + 1;
        while (j + 2 < g - 1)
            ind3 = (j-1) * w + 1;
            ind4 = j * w + 1;
            if (s(ind3) - s(ind4) > 0.5 * s(ind4) && s(ind3) >= ns && s(ind4) <= ns)
                bgnlist(n) = ind2;
                endlist(n) = ind4;
                n = n + 1;
                i = j + 1;
                break
            else
                j = j + 1;
            end
        end
    else
        i = i + 1;
    end
end
i = 1;
while (i < n)
    ind1 = bgnlist(i) - w; ind2 = bgnlist(i); ind4 = endlist(i);
    cond1 = max(s(ind2:ind4)) - min(s(ind2:ind4)) >= (s(ind2) - s(ind1));
    cond2 = max(s(ind2:ind4)) < ns;
    if (~cond1 || cond2)
        bgnlist(i) = [];
        endlist(i) = [];
        n = n - 1;
    else
        i = i + 1;
    end
end
bgnlist = bgnlist(1:n-1);
endlist = endlist(1:n-1);
% 细检测信号起止点
for i = 1 : n - 1
    inds = bgnlist(i); inde = endlist(i);
    k = inds; 
    while (k < (inds+inde)/2)
        if (abs(Sigo(k)) >= ns)
            j = k;
            while (j >= inds)
                if (abs(Sigo(j)) <= nd)
                    bgnlist(i) = j;
                    break
                else
                    j = j - 1;
                end
            end
            break
        else
            k = k + 1;
        end
    end
    k = inde;
    while (k > (inds+inde)/2)
        if (abs(Sigo(k)) >= ns)
            j = k;
            while (j <= inde)
                if (abs(Sigo(j)) <= nd)
                    endlist(i) = j;
                    break
                else
                    j = j + 1;
                end
            end
            break
        else
            k = k - 1;
        end
    end
end
b = zeros(numel(Sigo),1); Sigd = b;
for i = 1 : numel(bgnlist)
    inds = bgnlist(i); inde = endlist(i);
    b(inds:inde) = 0.016 * ones(inde-inds+1,1);
    Sigd(inds:inde) = Sigo(inds:inde);
end
if (DePara.drwpic)
    figh = figure;
    n = 1 : numel(Sigo);
    n = n / DePara.fs;
    plot(n,abs(Sigo));
    hold on
    p = plot(n,b);
    p.LineWidth = 1.6;
    ax = figh.CurrentAxes;
    ax.YLim = [0 0.018];
end