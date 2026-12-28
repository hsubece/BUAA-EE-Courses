function [binseq] = hex2bin(hexchar)
% 十六进制转二进制
L = length(hexchar);
nbits = L*4;
binseq = zeros(1,nbits);
for i = 1 : L
    c = hexchar(i);
    c = hex2dec(c);
    s = de2bi(c,4,'left-msb');
    binseq((i-1)*4+1:i*4) = s;
end