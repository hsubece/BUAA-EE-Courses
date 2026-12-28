function [M] = MtxLgcSimp(Mtx)
% 将输入矩阵化为最简型
M = Mtx;
row = size(M,1); 
col = size(M,2);
% 先化为行阶梯型
rcmin = min(row,col);
rscan = 1;
cscan = 1;
switchr = false(1,col);
while (rscan<=rcmin&&cscan<=rcmin)
    while (~M(rscan,cscan))
        if (rscan + 1 <= row)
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
        else
            break
        end
        if (cscan>rcmin)
            break
        end
    end
    if(rscan<rcmin&&cscan<rcmin)
      if (M(rscan,cscan))
        for i = (rscan+1):row
          if (M(i,cscan))
            M(i,:) = bitxor(M(rscan,:),M(i,:));
          end
        end
          rscan = rscan+1;
          cscan = cscan+1;
      end
    else
        break
    end
end
% 此时的M是行阶梯型，继续化成左边单位阵形式
% 先找到最后一个非零行的首个元素 scan = [rscan,cscan]
rscan = row;
while (rscan >= 2)
    rsum = sum(double(M(rscan,:)),2);
    if (rsum == 0)
        rscan = rscan - 1;
    else
        break
    end
end
cscan = 1;
for j = 1:col
    if (M(rscan,j))
        cscan = j;
        break
    end
end
% 然后开始逐个消除直至左边化成单位阵
while (rscan >= 2 && cscan >= 2)
    if (M(rscan,cscan))
        for i = 1 : rscan - 1
            if (M(i,cscan))
                M(i,:) = bitxor(M(rscan,:),M(i,:));
            end
        end
        rscan = rscan - 1;
        cscan = cscan - 1;
    else
        cscan = cscan - 1;
    end
end