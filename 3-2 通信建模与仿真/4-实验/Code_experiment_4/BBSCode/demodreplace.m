function [demodrx] = demodreplace(demodrx,frm,ModPara)
% 将已有的基带信号中的基带波形替换
% figure; plot(demodrx);
% step 1 寻找替换段下标
indxmid = round(length(demodrx)*0.4);
lowlimit = max(abs(demodrx(indxmid-50:indxmid+50)));
highlimit = max(abs(demodrx(indxmid:end)));
midlimit = mean([lowlimit,highlimit]);
for i = indxmid : length(demodrx)
    if (demodrx(i) > midlimit)
        j = i - 1;
        while ( j > indxmid)
            if (demodrx(j) > lowlimit)
                j = j - 1;
                indxstart = 0;
            else
                indxstart = j;
                break
            end
        end
        break
    end
end
if (size(frm,1) > size(frm,2))
    frm = frm.';
end
if (length(frm) == 144)
    frm = [[1 1 0 0],frm,[1 1]];
elseif (length(frm) == 148)
    frm = [frm,[1 1]];
end
fs = ModPara.fs;
Rb = ModPara.Rb;
Tsym = floor(fs/Rb);
data = frm * 2 - 1;
% step 2 形成基带波形
data = reshape(ones(Tsym,1)*data,[],1);
% L = length(data) * Tsym;
% n = (1 : L) / Tsym; figure; plot(n,data);
% step 3 通过高斯滤波器
FilterPara = struct('BTb', 0.5 ,'Tb', 1/Rb,...
    'fs',fs,'drwpic',false);
[datafilt] = GaussianFilter(data.',FilterPara);
if (size(datafilt,1) > size(datafilt,2))
    datafilt = datafilt.';
end
datafilt = datafilt / max(datafilt) * highlimit;
% step 4 替换
demodrx(indxstart:indxstart+length(datafilt)-1) = datafilt;