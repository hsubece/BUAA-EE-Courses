function [Checkbits] = LinearCheckDomin(variedbits,dRank0indx)
% 同时处于线性域和变化域的是线性校验域
Checkbits = zeros(1,numel(variedbits));
r = 1;
for i = 1 : numel(variedbits)
    if (ismember(variedbits(i),dRank0indx))
        Checkbits(r) = variedbits(i);
        r = r + 1;
    end
end
Checkbits = Checkbits(1:r-1);
% disp('线性校验域的比特位置有：')
% disp(Checkbits)