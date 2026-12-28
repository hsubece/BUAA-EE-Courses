import numpy as np
import cv2
import matplotlib.pyplot as plt
from matplotlib.font_manager import FontProperties
from matplotlib.colors import LinearSegmentedColormap
import argparse

# 设置中文字体
try:
    font = FontProperties(fname=r"c:\windows\fonts\simsun.ttc", size=12)
    title_font = FontProperties(fname=r"c:\windows\fonts\simsun.ttc", size=16)
except:
    font = FontProperties(size=12)
    title_font = FontProperties(size=16)


# 自定义颜色映射（用于噪声可视化）
def create_custom_cmap():
    colors = [(0, 0, 0.5), (0, 0, 1), (0, 0.5, 1),
              (0, 1, 1), (0.5, 1, 0.5), (1, 1, 0),
              (1, 0.5, 0), (1, 0, 0), (0.5, 0, 0)]
    return LinearSegmentedColormap.from_list('custom_cmap', colors, N=256)


# 添加高斯噪声
def add_gaussian_noise(image, mean=0, var=0.01):
    image = image.astype(np.float32) / 255.0
    noise = np.random.normal(mean, var ** 0.5, image.shape)
    noisy = np.clip(image + noise, 0, 1.0)
    return (noisy * 255).astype(np.uint8), noise


# 添加椒盐噪声
def add_salt_pepper_noise(image, salt_prob=0.01, pepper_prob=0.01):
    noisy = np.copy(image)
    total_pixels = image.size

    # 添加盐噪声（白点）
    salt_pixels = int(total_pixels * salt_prob)
    salt_coords = [np.random.randint(0, i - 1, salt_pixels) for i in image.shape]
    noisy[salt_coords[0], salt_coords[1]] = 255

    # 添加椒噪声（黑点）
    pepper_pixels = int(total_pixels * pepper_prob)
    pepper_coords = [np.random.randint(0, i - 1, pepper_pixels) for i in image.shape]
    noisy[pepper_coords[0], pepper_coords[1]] = 0

    # 创建噪声可视化
    noise_mask = np.zeros_like(image, dtype=np.float32)
    noise_mask[pepper_coords[0], pepper_coords[1]] = -1  # 椒噪声
    noise_mask[salt_coords[0], salt_coords[1]] = 1  # 盐噪声

    return noisy, noise_mask


# 空间均值滤波
def mean_filter(image, kernel_size=3):
    return cv2.blur(image, (kernel_size, kernel_size))

# 空间中值滤波
def median_filter(image, kernel_size=3):
    return cv2.medianBlur(image, kernel_size)

# 计算PSNR
def calculate_psnr(img1, img2):
    img1 = img1.astype(np.float64)
    img2 = img2.astype(np.float64)
    mse = np.mean((img1 - img2) ** 2)
    if mse == 0:
        return float('inf')
    max_pixel = 255.0
    return 20 * np.log10(max_pixel / np.sqrt(mse))


# 主实验函数
def run_image_restoration_experiment(image_path=None):
    """执行图像增强复原实验，可接受图像路径参数"""
    # 读取图像
    if image_path:
        original_img = cv2.imread(image_path, cv2.IMREAD_GRAYSCALE)
    else:
        original_img = None

    if original_img is None:
        print("未找到指定图像，将使用测试图像...")
        original_img = np.zeros((256, 256), dtype=np.uint8)
        cv2.putText(original_img, "测试图像", (50, 128),
                    cv2.FONT_HERSHEY_SIMPLEX, 1, 255, 2)

    # 调整图像大小
    n = 256
    original_img = cv2.resize(original_img, (n, n))

    # 添加噪声
    gauss_noisy_img, gauss_noise = add_gaussian_noise(original_img, mean=0, var=0.02)
    saltpepper_noisy_img, saltpepper_noise = add_salt_pepper_noise(
        original_img, salt_prob=0.05, pepper_prob=0.05)

    # 滤波器大小列表
    kernel_sizes = [3, 5, 7, 9]

    # 存储结果
    results = {
        'gaussian': {'mean_psnr': [], 'median_psnr': []},
        'saltpepper': {'mean_psnr': [], 'median_psnr': []}
    }

    # 最佳复原结果存储
    best_results = {
        'gaussian': {'mean': None, 'median': None},
        'saltpepper': {'mean': None, 'median': None}
    }

    # 处理高斯噪声图像
    print("\n处理高斯噪声图像...")
    gauss_table_data = []
    for size in kernel_sizes:
        # 均值滤波
        mean_filtered = mean_filter(gauss_noisy_img, size)
        mean_psnr = calculate_psnr(original_img, mean_filtered)
        results['gaussian']['mean_psnr'].append(mean_psnr)
        if not best_results['gaussian']['mean'] or mean_psnr > best_results['gaussian']['mean'][0]:
            best_results['gaussian']['mean'] = (mean_psnr, size, mean_filtered)

        # 中值滤波
        median_filtered = median_filter(gauss_noisy_img, size)
        median_psnr = calculate_psnr(original_img, median_filtered)
        results['gaussian']['median_psnr'].append(median_psnr)
        if not best_results['gaussian']['median'] or median_psnr > best_results['gaussian']['median'][0]:
            best_results['gaussian']['median'] = (median_psnr, size, median_filtered)

        print(f"滤波器大小: {size}x{size} | 均值滤波PSNR: {mean_psnr:.2f} dB | 中值滤波PSNR: {median_psnr:.2f} dB")
        gauss_table_data.append([f"{size}x{size}", f"{mean_psnr:.2f} dB", f"{median_psnr:.2f} dB"])

    # 处理椒盐噪声图像
    print("\n处理椒盐噪声图像...")
    saltpepper_table_data = []
    for size in kernel_sizes:
        # 均值滤波
        mean_filtered = mean_filter(saltpepper_noisy_img, size)
        mean_psnr = calculate_psnr(original_img, mean_filtered)
        results['saltpepper']['mean_psnr'].append(mean_psnr)
        if not best_results['saltpepper']['mean'] or mean_psnr > best_results['saltpepper']['mean'][0]:
            best_results['saltpepper']['mean'] = (mean_psnr, size, mean_filtered)

        # 中值滤波
        median_filtered = median_filter(saltpepper_noisy_img, size)
        median_psnr = calculate_psnr(original_img, median_filtered)
        results['saltpepper']['median_psnr'].append(median_psnr)
        if not best_results['saltpepper']['median'] or median_psnr > best_results['saltpepper']['median'][0]:
            best_results['saltpepper']['median'] = (median_psnr, size, median_filtered)

        print(f"滤波器大小: {size}x{size} | 均值滤波PSNR: {mean_psnr:.2f} dB | 中值滤波PSNR: {median_psnr:.2f} dB")
        saltpepper_table_data.append([f"{size}x{size}", f"{mean_psnr:.2f} dB", f"{median_psnr:.2f} dB"])

    # 可视化结果
    plt.figure(figsize=(15, 14))

    # 自定义颜色映射
    custom_cmap = create_custom_cmap()

    # 第一行：原始图像和噪声图像
    plt.subplot(4, 4, 1)
    plt.imshow(original_img, cmap='gray')
    plt.title('原始图像', fontproperties=font)
    plt.axis('off')

    plt.subplot(4, 4, 2)
    plt.imshow(gauss_noisy_img, cmap='gray')
    plt.title(f'高斯噪声图像 (var=0.02)', fontproperties=font)
    plt.axis('off')

    plt.subplot(4, 4, 3)
    plt.imshow(saltpepper_noisy_img, cmap='gray')
    plt.title('椒盐噪声图像 (p=0.05)', fontproperties=font)
    plt.axis('off')

    plt.subplot(4, 4, 4)
    plt.imshow(saltpepper_noise, cmap=custom_cmap)
    plt.title('椒盐噪声分布 (蓝色:椒噪声, 红色:盐噪声)', fontproperties=font)
    plt.axis('off')

    # 第二行：高斯噪声的最佳复原结果
    plt.subplot(4, 4, 5)
    plt.imshow(best_results['gaussian']['mean'][2], cmap='gray')
    plt.title(
        f'高斯噪声-均值滤波最佳结果 ({best_results["gaussian"]["mean"][1]}x{best_results["gaussian"]["mean"][1]}, PSNR={best_results["gaussian"]["mean"][0]:.2f}dB)',
        fontproperties=font)
    plt.axis('off')

    plt.subplot(4, 4, 6)
    plt.imshow(best_results['gaussian']['median'][2], cmap='gray')
    plt.title(
        f'高斯噪声-中值滤波最佳结果 ({best_results["gaussian"]["median"][1]}x{best_results["gaussian"]["median"][1]}, PSNR={best_results["gaussian"]["median"][0]:.2f}dB)',
        fontproperties=font)
    plt.axis('off')

    plt.subplot(4, 4, 7)
    plt.imshow(best_results['saltpepper']['mean'][2], cmap='gray')
    plt.title(
        f'椒盐噪声-均值滤波最佳结果 ({best_results["saltpepper"]["mean"][1]}x{best_results["saltpepper"]["mean"][1]}, PSNR={best_results["saltpepper"]["mean"][0]:.2f}dB)',
        fontproperties=font)
    plt.axis('off')

    plt.subplot(4, 4, 8)
    plt.imshow(best_results['saltpepper']['median'][2], cmap='gray')
    plt.title(
        f'椒盐噪声-中值滤波最佳结果 ({best_results["saltpepper"]["median"][1]}x{best_results["saltpepper"]["median"][1]}, PSNR={best_results["saltpepper"]["median"][0]:.2f}dB)',
        fontproperties=font)
    plt.axis('off')

    # 第三行：PSNR比较图
    plt.subplot(4, 4, 9)
    plt.plot(kernel_sizes, results['gaussian']['mean_psnr'], 'o-', label='均值滤波')
    plt.plot(kernel_sizes, results['gaussian']['median_psnr'], 's-', label='中值滤波')
    plt.xlabel('滤波器大小', fontproperties=font)
    plt.ylabel('PSNR (dB)', fontproperties=font)
    plt.title('高斯噪声图像复原PSNR比较', fontproperties=font)
    plt.legend(prop=font)
    plt.grid(True)

    plt.subplot(4, 4, 10)
    plt.plot(kernel_sizes, results['saltpepper']['mean_psnr'], 'o-', label='均值滤波')
    plt.plot(kernel_sizes, results['saltpepper']['median_psnr'], 's-', label='中值滤波')
    plt.xlabel('滤波器大小', fontproperties=font)
    plt.ylabel('PSNR (dB)', fontproperties=font)
    plt.title('椒盐噪声图像复原PSNR比较', fontproperties=font)
    plt.legend(prop=font)
    plt.grid(True)

    # plt.subplots_adjust(hspace=0.5)  # 增加子图间的垂直间距

    # 第四行：PSNR结果表格
    # 高斯噪声PSNR结果表格
    plt.subplot(4, 4, 13)
    plt.axis('off')
    gauss_table_title = plt.title('高斯噪声图像PSNR结果', fontproperties=font, pad=0)
    gauss_table = plt.table(
        cellText=gauss_table_data,
        colLabels=['Filter Size', 'Mean', 'Median'],
        loc='center',
        cellLoc='center'
    )
    gauss_table.auto_set_font_size(False)
    gauss_table.set_fontsize(10)
    gauss_table.scale(1, 1.5)

    # 椒盐噪声PSNR结果表格
    plt.subplot(4, 4, 14)
    plt.axis('off')
    saltpepper_table_title = plt.title('椒盐噪声图像PSNR结果', fontproperties=font, pad=0)
    saltpepper_table = plt.table(
        cellText=saltpepper_table_data,
        colLabels=['Filter Size', 'Mean', 'Median'],
        loc='center',
        cellLoc='center'
    )
    saltpepper_table.auto_set_font_size(False)
    saltpepper_table.set_fontsize(10)
    saltpepper_table.scale(1, 1.5)

    # 添加总结表格
    plt.subplot(4, 4, (15, 16))
    plt.axis('off')

    # 最佳结果数据
    summary_data = [
        ["Noise Type", "Filter Type", "Optimal PSNR(dB)", "Optimal Filter Size"],
        ["Gaussian", "Median",
         f"{best_results['gaussian']['mean'][0]:.2f}",
         f"{best_results['gaussian']['mean'][1]}x{best_results['gaussian']['mean'][1]}"],
        ["Gaussian", "Median",
         f"{best_results['gaussian']['median'][0]:.2f}",
         f"{best_results['gaussian']['median'][1]}x{best_results['gaussian']['median'][1]}"],
        ["Pepper&Salt", "Mean",
         f"{best_results['saltpepper']['mean'][0]:.2f}",
         f"{best_results['saltpepper']['mean'][1]}x{best_results['saltpepper']['mean'][1]}"],
        ["Pepper&Salt", "Mean",
         f"{best_results['saltpepper']['median'][0]:.2f}",
         f"{best_results['saltpepper']['median'][1]}x{best_results['saltpepper']['median'][1]}"]
    ]

    summary_table = plt.table(
        cellText=summary_data,
        loc='center',
        cellLoc='center'
    )
    summary_table.auto_set_font_size(False)
    summary_table.set_fontsize(10)
    summary_table.scale(1, 1.5)
    plt.title('最佳复原结果总结', fontproperties=font, pad=0)

    plt.suptitle("2025数字图像处理-实验二：图像增强复原", fontproperties=title_font)
    plt.tight_layout(rect=[0, 0.03, 1, 0.95])
    plt.subplots_adjust(top=0.92, hspace=0.3, wspace=0.3)

    # 保存结果图像
    plt.savefig('image_restoration_results.png', dpi=150, bbox_inches='tight')

    # 显示所有图像
    plt.show()

    # 返回结果文件名
    return 'image_restoration_results.png'


# 原始实验函数保持兼容
def experiment2():
    return run_image_restoration_experiment(image_path="lena/lena.jpg")


# 独立运行入口
if __name__ == "__main__":
    # 添加简单的命令行参数支持
    parser = argparse.ArgumentParser(description='图像增强复原实验')
    parser.add_argument('--image', type=str, default=None, help='输入图像路径')
    args = parser.parse_args()

    # 运行实验
    run_image_restoration_experiment(image_path="lena/lena.jpg")


if __name__ == "__main__":
    main()