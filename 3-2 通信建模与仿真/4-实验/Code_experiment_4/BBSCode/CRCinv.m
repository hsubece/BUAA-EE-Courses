function [k,r,n,F,P,polyhex] = CRCinv(Mtx,CRCinvPara)
% 尝试从接收比特推导CRC多项式
% step1 当指定需进行秩统计分析时，
% 首先进行秩统计得到信息位数k，校验位数r，总位数n
Mtx = logical(Mtx);
MSimp = MtxLgcSimp(Mtx);
if (strcmp(CRCinvPara.mode,'rank'))
    frmlength = size(Mtx,2);
    frameRank = zeros(1,frmlength);
    dRank = zeros(1,frmlength);
    dRank(1,1) = 0;
    for j = 1:frmlength
        frameRank(j) = MtxLgcRnk(Mtx(:,1:j));
        if(j>=2)
            dRank(1,j) = frameRank(j) - frameRank(j-1);
        end
    end
    n = size(dRank,2);
    r = 0; j = n;
    while (j >= 1)
        if (dRank(j) == 0)
            r = r + 1;
            j = j - 1;
        else
            break
        end
    end
    k = n - r;
else
    % 否则总长、信息位数、校验位数由CRCinvPara指定
    n = CRCinvPara.n;
    k = CRCinvPara.k;
    r = CRCinvPara.r;
end
% step2 再从化简阵MSimp中提取F矩阵和帧检验序列
F = MSimp(1:k,k+1:n)';
if (k <= r)
    P = MSimp(k,k+1:n);
    minDigits = (2^ceil(log2(r)))/4;
    polydec = bi2de(P,'left-msb');
    polyhex = dec2hex(polydec,minDigits);
else
    % P = MSimp(k,k+1:n); % 疑似不对
    P = F(:,r+1).'; r0 = r;
    while(isequal(P,zeros(size(P))) && r > 0)
        r = r - 1;
        P = F(:,r+1).';
    end
    minDigits = (2^ceil(log2(r)))/4;
    polydec = bi2de(P,'left-msb');
    polyhex = dec2hex(polydec,minDigits);
end
disp(['信息位数k = ',num2str(k),', 校验位数r = ',num2str(r0),', 总位数n = ',num2str(n),'.']);
disp(['CRC多项式的十六进制简记式为0x',polyhex,'.']);