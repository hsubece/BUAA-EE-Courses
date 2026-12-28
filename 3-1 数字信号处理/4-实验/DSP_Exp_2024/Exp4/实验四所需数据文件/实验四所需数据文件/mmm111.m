% 确保数据文件存在
datafile = 'mmW_IQdata.mat';  % 假设数据保存在这个文件中

% 加载数据文件，如果文件不存在则报错
if exist(datafile, 'file') == 2
    load(datafile, 'mmW_IQdata');  % 加载 IQdata 变量
else
    error('文件 %s 不存在，请检查文件路径。', datafile);
end

% 检查 IQdata 是否已经加载
if exist('mmW_IQdata', 'var')
    % 获取数据长度
    N = length(mmW_IQdata);
    
    % 输出数据长度
    fprintf('IQdata 的长度为: %d\n', N);
    
    % 假设你想要进一步处理 IQdata，比如计算它的 FFT
    % 如果 IQdata 是复数数据，可以对其进行傅里叶变换：
    Y = fft(mmW_IQdata);
    
    % 绘制其频谱
    f = (0:N-1) * (1 / N);  % 频率轴
    plot(f, abs(Y));  % 画出幅度谱
    xlabel('频率');
    ylabel('幅度');
    title('IQdata 的频谱');
else
    error('IQdata 变量未定义，请检查数据文件。');
end
