import os
import matplotlib.pyplot as plt

# 获取当前工作目录
current_directory = os.getcwd()

# 读取answer.txt文件
data = []

# 构建完整路径
file_path = 'D:\\VS_CODE\\exp-2-1\\1-1 answer.txt'

with open(file_path, 'r', encoding='utf-8') as file:
    for line in file:
        if line.startswith('节点'):
            parts = line.split(', ')
            node = int(parts[0].split(' ')[1])
            degree = int(parts[1].split(' ')[1])
            clustering_coefficient = float(parts[2].split(' ')[1])
            data.append((node, degree, clustering_coefficient))

# 提取度和聚类系数数据
degrees = [d[1] for d in data]
clustering_coefficients = [d[2] for d in data]

# 绘制散点图
plt.scatter(degrees, clustering_coefficients)
plt.xlabel('Degree')
plt.ylabel('Clustering Coefficient')
plt.title('Scatter Plot of Degree vs Clustering Coefficient')
plt.show()
