function [hexchar] = bin2hex(binseq)
% 二进制转十六进制
L = length(binseq);
nchar = L/4;
hexchar = char(zeros(1,nchar));
for i = 1 : nchar
    s = binseq((i-1)*4+1:i*4);
    c = bi2de(s,'left-msb');
    c = dec2hex(c);
    hexchar(i) = c;
end