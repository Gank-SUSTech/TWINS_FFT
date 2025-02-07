% 示例数据
x = 1:10;
y = sin(x);

% 插值点
xi = 1:0.1:10;

% 不同插值方法
yi_pchip = interp1(x, y, xi, 'pchip');
yi_cubic = interp1(x, y, xi, 'cubic');
yi_v5cubic = interp1(x, y, xi, 'v5cubic');
yi_makima = interp1(x, y, xi, 'makima');
yi_spline = interp1(x, y, xi, 'spline');

% 绘图
figure;
plot(x, y, 'ko', 'MarkerSize', 10); hold on;
plot(xi, yi_pchip, 'r-', 'LineWidth', 2);
plot(xi, yi_cubic, 'g-', 'LineWidth', 2);
plot(xi, yi_v5cubic, 'b-', 'LineWidth', 2);
plot(xi, yi_makima, 'm-', 'LineWidth', 2);
plot(xi, yi_spline, 'c-', 'LineWidth', 2);
legend('原始数据', 'pchip', 'cubic', 'v5cubic', 'makima', 'spline');
title('不同插值方法对比');
xlabel('x');
ylabel('y');
grid on;

% 创建一个行向量
row_vector = [1, 2, 3, 4, 5;6, 7, 8, 9, 10];
% 使用fliplr函数倒置行向量
flipped_row_vector = fliplr(row_vector);
disp(flipped_row_vector); % 输出: [5, 4, 3, 2, 1]

% 创建一个列向量
col_vector = [1, 2, 3, 4, 5;6, 7, 8, 9, 10];
% 使用flipud函数倒置列向量
flipped_col_vector = flipud(col_vector);
disp(flipped_col_vector); % 输出: [5; 4; 3; 2; 1]

% 使用flip函数倒置行向量
flipped_row_vector_flip = flip(row_vector);
disp(flipped_row_vector_flip); % 输出: [5, 4, 3, 2, 1]

% 使用flip函数倒置列向量
flipped_col_vector_flip = flip(col_vector);
disp(flipped_col_vector_flip); % 输出: [5; 4; 3; 2; 1