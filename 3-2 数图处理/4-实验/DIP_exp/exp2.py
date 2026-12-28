import numpy as np
import cv2
import matplotlib.pyplot as plt
from matplotlib.font_manager import FontProperties
from matplotlib.table import Table
from skimage.util import random_noise
from scipy.ndimage import median_filter

# 设置中文字体
try:
    font = FontProperties(fname=r"c:\windows\fonts\simsun.ttc", size=12)
except:
    font = FontProperties(size=12)


# PSNR计算函数
def calculate_psnr(img1, img2):
    img1 = img1.astype(np.float64)
    img2 = img2.astype(np.float64)
    mse = np.mean((img1 - img2) ** 2)
    if mse == 0:
        return float('inf')
    max_pixel = 255.0
    psnr = 20 * np.log10(max_pixel / np.sqrt(mse))
    return psnr


# 添加高斯噪声
def add_gaussian_noise(image, mean=0, var=0.01):
    image_normalized = image / 255.0
    noisy = random_noise(image_normalized, mode='gaussian', mean=mean, var=var)
    noisy = (noisy * 255).astype(np.uint8)
    return noisy


# 添加椒盐噪声 - 修复参数问题
def add_salt_pepper_noise(image, salt_prob=0.05, pepper_prob=0.05):
    """
    添加椒盐噪声
    :param image: 输入图像
    :param salt_prob: 盐噪声概率
    :param pepper_prob: 椒噪声概率
    :return: 加噪后的图像
    """
    # 计算总噪声比例
    amount = salt_prob + pepper_prob

    # 计算盐噪声在总噪声中的比例
    salt_vs_pepper = salt_prob / (salt_prob + pepper_prob) if amount > 0 else 0.5

    image_normalized = image / 255.0
    noisy = random_noise(image_normalized, mode='s&p', amount=amount, salt_vs_pepper=salt_vs_pepper)
    noisy = (noisy * 255).astype(np.uint8)
    return noisy


# 均值滤波
def mean_filter(image, kernel_size=3):
    return cv2.blur(image, (kernel_size, kernel_size))


# 中值滤波
def median_filter_custom(image, kernel_size=3):
    return median_filter(image, size=kernel_size)


# 读取实验一重建的图像
recon_images = {
    "FFT": cv2.imread("fft_reconstructed.jpg", cv2.IMREAD_GRAYSCALE),
    "DCT": cv2.imread("dct_reconstructed.jpg", cv2.IMREAD_GRAYSCALE),
    "Hadamard": cv2.imread("hadamard_reconstructed.jpg", cv2.IMREAD_GRAYSCALE)
}

# 检查图像是否加载成功
for name, img in recon_images.items():
    if img is None:
        print(f"错误: {name}重建图像未找到! 将使用默认图像")
        # 创建默认图像
        recon_images[name] = np.zeros((256, 256), dtype=np.uint8)
        cv2.putText(recon_images[name], f"{name} Image", (30, 128),
                    cv2.FONT_HERSHEY_SIMPLEX, 1, 255, 2)

# 设置噪声参数 - 使用 salt_prob 和 pepper_prob
gaussian_params = {'mean': 0, 'var': 0.02}
salt_pepper_params = {'salt_prob': 0.05, 'pepper_prob': 0.05}  # 5%盐噪声，5%椒噪声

# 滤波器大小列表
kernel_sizes = [3, 5, 7, 9]

# 存储所有结果
all_results = {}

# 对每种重建图像进行处理
for transform_name, recon_img in recon_images.items():
    print(f"\n处理 {transform_name} 重建图像...")

    # 添加噪声
    gaussian_noisy = add_gaussian_noise(recon_img, **gaussian_params)
    salt_pepper_noisy = add_salt_pepper_noise(recon_img, **salt_pepper_params)

    # 存储结果
    results = {
        'gaussian': {'mean': [], 'median': []},
        'salt_pepper': {'mean': [], 'median': []}
    }

    # 处理高斯噪声图像
    print("处理高斯噪声图像...")
    for size in kernel_sizes:
        # 均值滤波
        mean_filtered = mean_filter(gaussian_noisy, size)
        psnr_mean = calculate_psnr(recon_img, mean_filtered)
        results['gaussian']['mean'].append((size, mean_filtered, psnr_mean))

        # 中值滤波
        median_filtered = median_filter_custom(gaussian_noisy, size)
        psnr_median = calculate_psnr(recon_img, median_filtered)
        results['gaussian']['median'].append((size, median_filtered, psnr_median))

        print(f"  滤波器大小: {size}x{size} | "
              f"均值滤波PSNR: {psnr_mean:.2f} dB | "
              f"中值滤波PSNR: {psnr_median:.2f} dB")

    # 处理椒盐噪声图像
    print("处理椒盐噪声图像...")
    for size in kernel_sizes:
        # 均值滤波
        mean_filtered = mean_filter(salt_pepper_noisy, size)
        psnr_mean = calculate_psnr(recon_img, mean_filtered)
        results['salt_pepper']['mean'].append((size, mean_filtered, psnr_mean))

        # 中值滤波
        median_filtered = median_filter_custom(salt_pepper_noisy, size)
        psnr_median = calculate_psnr(recon_img, median_filtered)
        results['salt_pepper']['median'].append((size, median_filtered, psnr_median))

        print(f"  Filter Size: {size}x{size} | "
              f"Mean Filtering PSNR: {psnr_mean:.2f} dB | "
              f"Median Filtering PSNR: {psnr_median:.2f} dB")

    all_results[transform_name] = results

# 可视化结果
plt.figure(figsize=(18, 20))
plt.suptitle("2025数字图像处理-实验二：图像增强复原实验",
             fontproperties=font, fontsize=20)

# 显示重建图像
plt.subplot(5, 4, 1)
plt.imshow(recon_images["FFT"], cmap='gray')
plt.title('FFT重建图像', fontproperties=font)
plt.axis('off')

plt.subplot(5, 4, 2)
plt.imshow(recon_images["DCT"], cmap='gray')
plt.title('DCT重建图像', fontproperties=font)
plt.axis('off')

plt.subplot(5, 4, 3)
plt.imshow(recon_images["Hadamard"], cmap='gray')
plt.title('哈达玛重建图像', fontproperties=font)
plt.axis('off')

# 显示噪声图像示例
plt.subplot(5, 4, 4)
plt.imshow(gaussian_noisy, cmap='gray')
plt.title(f'高斯噪声示例\n(均值={gaussian_params["mean"]}, 方差={gaussian_params["var"]})',
          fontproperties=font)
plt.axis('off')

# 计算椒盐噪声的总比例
total_sp_noise = salt_pepper_params["salt_prob"] + salt_pepper_params["pepper_prob"]
salt_percent = salt_pepper_params["salt_prob"] / total_sp_noise * 100 if total_sp_noise > 0 else 50

plt.subplot(5, 4, 8)
plt.imshow(salt_pepper_noisy, cmap='gray')
plt.title(f'椒盐噪声示例\n(总噪声比例={total_sp_noise * 100:.1f}%, 盐噪声比例={salt_percent:.1f}%)',
          fontproperties=font)
plt.axis('off')

# 为每种变换创建结果展示
row_idx = 5
for transform_idx, (transform_name, results) in enumerate(all_results.items()):
    # 高斯噪声的最佳结果
    best_gauss_mean = max(results['gaussian']['mean'], key=lambda x: x[2])
    best_gauss_median = max(results['gaussian']['median'], key=lambda x: x[2])

    # 椒盐噪声的最佳结果
    best_sp_mean = max(results['salt_pepper']['mean'], key=lambda x: x[2])
    best_sp_median = max(results['salt_pepper']['median'], key=lambda x: x[2])

    # 计算子图位置
    start_col = 1
    start_row = row_idx

    # 添加标题
    plt.subplot(5, 4, start_row)
    plt.axis('off')
    plt.text(0.5, 0.5, f"{transform_name} 重建图像处理结果",
             fontsize=14, ha='center', va='center', fontproperties=font)

    # 高斯噪声-均值滤波
    plt.subplot(5, 4, start_row + 1)
    plt.imshow(best_gauss_mean[1], cmap='gray')
    plt.title(f'高斯:均值滤波({best_gauss_mean[0]}x{best_gauss_mean[0]})\nPSNR:{best_gauss_mean[2]:.2f}dB',
              fontproperties=font)
    plt.axis('off')

    # 高斯噪声-中值滤波
    plt.subplot(5, 4, start_row + 2)
    plt.imshow(best_gauss_median[1], cmap='gray')
    plt.title(f'高斯:中值滤波({best_gauss_median[0]}x{best_gauss_median[0]})\nPSNR:{best_gauss_median[2]:.2f}dB',
              fontproperties=font)
    plt.axis('off')

    # 椒盐噪声-均值滤波
    plt.subplot(5, 4, start_row + 5)
    plt.imshow(best_sp_mean[1], cmap='gray')
    plt.title(f'椒盐:均值滤波({best_sp_mean[0]}x{best_sp_mean[0]})\nPSNR:{best_sp_mean[2]:.2f}dB',
              fontproperties=font)
    plt.axis('off')

    # 椒盐噪声-中值滤波
    plt.subplot(5, 4, start_row + 6)
    plt.imshow(best_sp_median[1], cmap='gray')
    plt.title(f'椒盐:中值滤波({best_sp_median[0]}x{best_sp_median[0]})\nPSNR:{best_sp_median[2]:.2f}dB',
              fontproperties=font)
    plt.axis('off')

    row_idx += 4

# 添加PSNR比较表格
ax_table = plt.axes([0.1, 0.05, 0.8, 0.2])
ax_table.axis('off')
ax_table.set_title('不同变换重建图像的滤波PSNR比较 (dB)', fontproperties=font, fontsize=14)

# 创建表格数据
table_data = [['Method', 'Noise Type', 'Filter Type'] + [f'{size}x{size}' for size in kernel_sizes]]

# 添加数据
for transform_name in recon_images.keys():
    if transform_name not in all_results:
        continue

    results = all_results[transform_name]

    # 高斯噪声-均值滤波
    row = [transform_name, 'Gaussian', '均值滤波']
    row += [f'{psnr:.2f}' for _, _, psnr in results['gaussian']['mean']]
    table_data.append(row)

    # 高斯噪声-中值滤波
    row = [transform_name, 'Gaussian', '中值滤波']
    row += [f'{psnr:.2f}' for _, _, psnr in results['gaussian']['median']]
    table_data.append(row)

    # 椒盐噪声-均值滤波
    row = [transform_name, 'Salt', '均值滤波']
    row += [f'{psnr:.2f}' for _, _, psnr in results['salt_pepper']['mean']]
    table_data.append(row)

    # 椒盐噪声-中值滤波
    row = [transform_name, 'Salt', '中值滤波']
    row += [f'{psnr:.2f}' for _, _, psnr in results['salt_pepper']['median']]
    table_data.append(row)

# 创建表格
table = ax_table.table(
    cellText=table_data,
    loc='center',
    cellLoc='center',
    colWidths=[0.1, 0.1, 0.1] + [0.1] * len(kernel_sizes)
)

# 设置表格样式
table.auto_set_font_size(False)
table.set_fontsize(9)
table.scale(1, 1.5)

# 设置表头背景色
for j in range(len(table_data[0])):
    table.get_celld()[(0, j)].set_facecolor('#AAAAAA')

# 设置变换类型行背景色
for i in range(1, len(table_data)):
    if table_data[i][0] != table_data[i - 1][0] or i == 1:
        for j in range(len(table_data[0])):
            table.get_celld()[(i, j)].set_facecolor('#DDDDDD')

# 添加实验结论
plt.figtext(0.1, 0.01,
            '实验结论:\n'
            '1. 对于高斯噪声，均值滤波效果优于中值滤波\n'
            '2. 对于椒盐噪声，中值滤波效果远优于均值滤波\n'
            '3. 滤波器大小对去噪效果有显著影响，5x5滤波器通常表现最佳\n'
            '4. 不同变换重建的图像对滤波响应相似，但PSNR值有差异',
            fontproperties=font,
            fontsize=10,
            bbox=dict(facecolor='#f0f0f0', alpha=0.5))

plt.tight_layout(rect=[0, 0.25, 1, 0.95])
plt.subplots_adjust(top=0.95, bottom=0.25)
plt.savefig('image_enhancement_results.png', dpi=300, bbox_inches='tight')
plt.show()