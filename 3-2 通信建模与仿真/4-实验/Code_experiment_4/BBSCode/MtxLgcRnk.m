function [r] = MtxLgcRnk(Mtx)
% 对输入比特矩阵求秩
% 行初等变换法——使用与运算和异或运算
M = Mtx;
%读取行数和列数
row = size(M,1);
col = size(M,2);
rcmin = min(row,col);
% 逐行开始处理
rscan = 1;
cscan = 1;
switchr = false(1,col);
while (rscan<=rcmin&&cscan<=rcmin)
    while (~M(rscan,cscan))
        for i = (rscan+1):row
            if (M(i,cscan))
                switchr(1,:) = M(rscan,:);
                M(rscan,:) = M(i,:);
                M(i,:) = switchr(1,:);
                switchr = false(1,col);
                break;
            elseif (i==row)
                cscan = cscan+1;
            end
        end
        if (cscan>rcmin)
            break;
        end
    end
    if(rscan<=rcmin&&cscan<=rcmin)
        if (M(rscan,cscan))
            for i = (rscan+1):row
                if (M(i,cscan))
                    M(i,:) = bitxor(M(rscan,:),M(i,:));
                end
            end
            rscan = rscan+1;
            cscan = cscan+1;
        end
    end
end
% 已得到的M是行最简型
r = 0;
% 统计非零行数
for i = 1:row
    if (~CompRvecL(M(i,:),false(1,col)))
        r = r + 1;
    end
end