% 题目1: 第一类贝塞尔函数与 mF 的函数关系图
mF = linspace(0, 10, 100);  % mF 的范围为 0 到 10

% 绘制阶数从 0 到 10 的第一类贝塞尔函数
figure;
hold on;  % 保持当前图像，叠加多条曲线
for n = 0:10
    J = besselj(n, mF);   % 计算第一类贝塞尔函数 Jn(mF)
    plot(mF, J, 'LineWidth', 2, 'DisplayName', ['J_' num2str(n) '(mF)']);  % 绘制不同阶数的曲线
end
hold off;
xlabel('mF');
ylabel('J_n(mF)');
title('第一类贝塞尔函数 J_n(mF) 与 mF 的关系图');
legend('show');  % 显示图例，标明每条曲线的阶数
grid on;
