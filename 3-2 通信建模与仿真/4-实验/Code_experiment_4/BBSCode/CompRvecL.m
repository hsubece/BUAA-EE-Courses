function [eq] = CompRvecL(a,b)
c = (a==b);
eq = true;
for i = 1:length(c)
    eq = eq&&c(i);
end