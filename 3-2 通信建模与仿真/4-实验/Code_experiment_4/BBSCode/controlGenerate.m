function [controldata] = controlGenerate(NonlinearByte)
% 产生摇杆控制数据
controldata1 = (0 : 2 : 98).';
controldata2 = 98 * ones(150,1);
controldata3 = (98 : -2 : -127).';
controldata4 = -127 * ones(87,1);
controldata = [controldata1;controldata2;...
    controldata3;controldata4];
controldata1 = (0 : 1 : 127).';
controldata2 = (90 : 1 : 127).';
controldata = [controldata1;controldata2;...
    flipud(controldata2);controldata2;flipud(controldata2);controldata2;...
    flipud(controldata2);controldata2;flipud(controldata2)];
controldata = controldata(1:400);
% figure; plot(controldata,'-o');
% 非线性控制字节中未记录的替换为附近已记录的
dm = 10;
numData = numel(controldata);
for i = 1 : numData
    d = controldata(i);
    n = bi2de(NonlinearByte(d+128,:));
    if (n == 0)
        j = 1; j1 = 0; j2 = 0;
        while(d-j >= -127)
            n1 = bi2de(NonlinearByte(d-j+128,:));
            if (n1 ~= 0)
                j1 = j;
                break
            else
                j = j + 1;
            end
        end
        j = 1;
        while(d+j <= 127)
            n2 = bi2de(NonlinearByte(d+j+128,:));
            if (n2 ~= 0)
                j2 = j;
                break
            else
                j = j + 1;
            end
        end
        if (j1 > dm)
            j1 = 0;
        end
        if (j2 > dm)
            j2 = 0;
        end
        if (j1 ~= 0 && j2 ~= 0)
            if (j1 < j2)
                controldata(i) = d - j1;
            else
                controldata(i) = d + j2;
            end
        elseif (j1 == 0)
            controldata(i) = d + j2;
        elseif (j2 == 0)
            controldata(i) = d - j1;
        end
    end
end