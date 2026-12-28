function [eq] = CompRvec(a,b)
%比较两个行向量是否完全相等
if (length(a)~=length(b))
eq = false;
else
eq = true;
end
c = (a==b);
for i = 1:length(c)
    if (c(i)==false)
        eq = false;
        break
    end
end