% frameCheck.m
load('framedemod.mat')
frameDiff = frame;
load('frameCreate.mat')
frame = frame(:,1:148);
N = size(frame,1);
M = size(frameDiff,1);
num = zeros(N,1);
for i = 1 : N
    frm = frame(i,:);
    for j = 1 : M
        frmD = frameDiff(j,:);
        if (sum(bitxor(frm,frmD)) == 0)
            num(i) = j;
            break
        end
    end
end
% for i = 1 : 1
%     frm = frame(i,:);
%     X = bitxor(ones(M,1) * frm,frameDiff);
%     c = sum(X,2);
% end