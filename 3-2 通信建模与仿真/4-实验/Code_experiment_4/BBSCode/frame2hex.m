function [framehex] = frame2hex(frame)
numfrm = size(frame,1);
L = size(frame,2)/4;
deCodedhexD = char(zeros(numfrm,L));
for i = 1 : numfrm
    binseq = logical(frame(i,:));
    [hexchar] = bin2hex(binseq);
    deCodedhexD(i,:) = hexchar;
end
framehex = deCodedhexD;