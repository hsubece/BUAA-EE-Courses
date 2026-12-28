import numpy as np
import cv2
import matplotlib.pyplot as plt
from scipy.fftpack import dct, idct, fft2, ifft2, fftshift
from scipy.linalg import hadamard
from matplotlib.font_manager import FontProperties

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


# 读取图像（灰度模式）
image = cv2.imread("lena/lena.jpg", cv2.IMREAD_GRAYSCALE)
if image is None:
    print("未找到指定图像，将使用测试图像...")
    # 创建测试灰度图像
    image = np.zeros((256, 256), dtype=np.uint8)
    cv2.rectangle(image, (64, 64), (192, 192), 255, -1)
    cv2.rectangle(image, (80, 80), (176, 176), 200, -1)
    cv2.rectangle(image, (96, 96), (160, 160), 150, -1)

# 调整图像大小
n = 256
image = cv2.resize(image, (n, n))
image_float = image.astype(np.float32)


# 变换函数（处理灰度图像）
def perform_transforms(img):
    # 傅立叶变换
    fft_coeff = fft2(img)
    fft_shifted = fftshift(fft_coeff)

    # DCT变换
    dct_coeff = dct(dct(img.T, norm='ortho').T, norm='ortho')

    # 哈达玛变换
    hadamard_trans = hadamard(n)
    hadamard_coeff = hadamard_trans @ img @ hadamard_trans / n

    return fft_shifted, dct_coeff, hadamard_coeff


# 对灰度图像进行变换
fft_s, dct_c, hadamard_c = perform_transforms(image_float)


# 重建图像（添加95%系数置零的压缩步骤）
def reconstruct_image(coeff, transform_type, threshold_percent=95):
    # 计算阈值
    abs_coeff = np.abs(coeff)
    sorted_coeff = np.sort(abs_coeff.flatten())
    threshold = sorted_coeff[int(len(sorted_coeff) * threshold_percent / 100)]

    # 将小系数置零
    compressed_coeff = np.where(abs_coeff < threshold, 0, coeff)

    # 逆变换
    if transform_type == 'fft':
        recon = np.abs(ifft2(fftshift(compressed_coeff)))  # 注意需要先进行逆平移
    elif transform_type == 'dct':
        recon = idct(idct(compressed_coeff.T, norm='ortho').T, norm='ortho')
    elif transform_type == 'hadamard':
        recon = hadamard(n) @ compressed_coeff @ hadamard(n) / n

    # 归一化到0-255
    recon = np.clip(recon, 0, 255).astype(np.uint8)

    # 计算PSNR
    psnr = calculate_psnr(image, recon)

    # 计算保留系数百分比
    kept_percent = 100 * np.count_nonzero(compressed_coeff) / compressed_coeff.size

    return recon, psnr, kept_percent


# 重建三种变换的图像
fft_recon, fft_psnr, fft_kept = reconstruct_image(fft_s, 'fft')
dct_recon, dct_psnr, dct_kept = reconstruct_image(dct_c, 'dct')
hadamard_recon, hadamard_psnr, hadamard_kept = reconstruct_image(hadamard_c, 'hadamard')

# 保存重建后的图像
cv2.imwrite("fft_reconstructed.jpg", fft_recon)
cv2.imwrite("dct_reconstructed.jpg", dct_recon)
cv2.imwrite("hadamard_reconstructed.jpg", hadamard_recon)

print(f"FFT重建图像已保存，PSNR: {fft_psnr:.2f} dB，保留系数: {fft_kept:.2f}%")
print(f"DCT重建图像已保存，PSNR: {dct_psnr:.2f} dB，保留系数: {dct_kept:.2f}%")
print(f"哈达玛重建图像已保存，PSNR: {hadamard_psnr:.2f} dB，保留系数: {hadamard_kept:.2f}%")


# 创建频谱可视化函数
def create_spectrum(coeff):
    mag = np.log(1 + np.abs(coeff))
    mag_normalized = (mag - np.min(mag)) / (np.max(mag) - np.min(mag) + 1e-8)
    return mag_normalized


# 创建频谱图像
fft_spectrum = create_spectrum(fft_s)
dct_spectrum = create_spectrum(dct_c)
hadamard_spectrum = create_spectrum(hadamard_c)

# 创建可视化图像
plt.figure(figsize=(14, 10))

# 原始图像
plt.subplot(3, 4, 1)
plt.imshow(image, cmap='gray')
plt.title('原始图像', fontproperties=font)
plt.axis('off')

# FFT变换
plt.subplot(3, 4, 2)
plt.imshow(fft_spectrum, cmap='jet')
plt.title('FFT频谱', fontproperties=font)
plt.axis('off')

plt.subplot(3, 4, 3)
plt.imshow(fft_recon, cmap='gray')
plt.title(f'FFT重建图像\nPSNR: {fft_psnr:.2f} dB', fontproperties=font)
plt.axis('off')

# DCT变换
plt.subplot(3, 4, 5)
plt.imshow(image, cmap='gray')
plt.title('原始图像', fontproperties=font)
plt.axis('off')

plt.subplot(3, 4, 6)
plt.imshow(dct_spectrum, cmap='inferno')
plt.title('DCT频谱', fontproperties=font)
plt.axis('off')

plt.subplot(3, 4, 7)
plt.imshow(dct_recon, cmap='gray')
plt.title(f'DCT重建图像\nPSNR: {dct_psnr:.2f} dB', fontproperties=font)
plt.axis('off')

# 哈达玛变换
plt.subplot(3, 4, 9)
plt.imshow(image, cmap='gray')
plt.title('原始图像', fontproperties=font)
plt.axis('off')

plt.subplot(3, 4, 10)
plt.imshow(hadamard_spectrum, cmap='plasma')
plt.title('哈达玛频谱', fontproperties=font)
plt.axis('off')

plt.subplot(3, 4, 11)
plt.imshow(hadamard_recon, cmap='gray')
plt.title(f'哈达玛重建图像\nPSNR: {hadamard_psnr:.2f} dB', fontproperties=font)
plt.axis('off')

# 添加比较表格
ax_table = plt.subplot(3, 1, 3)
ax_table.axis('off')
table_data = [
    ["变换类型", "PSNR (dB)", "保留系数百分比 (%)"],
    ["傅立叶变换", f"{fft_psnr:.2f}", f"{fft_kept:.2f}"],
    ["DCT变换", f"{dct_psnr:.2f}", f"{dct_kept:.2f}"],
    ["哈达玛变换", f"{hadamard_psnr:.2f}", f"{hadamard_kept:.2f}"]
]

table = ax_table.table(
    cellText=table_data,
    loc='center',
    cellLoc='center',
    colWidths=[0.3, 0.3, 0.3]
)

table.auto_set_font_size(False)
table.set_fontsize(12)
table.scale(1, 2)

# 设置表格样式
for i in range(1, len(table_data)):
    for j in range(len(table_data[0])):
        table.get_celld()[(i, j)].set_facecolor('#f0f0f0')

table.get_celld()[(0, 0)].set_facecolor('#dddddd')
table.get_celld()[(0, 1)].set_facecolor('#dddddd')
table.get_celld()[(0, 2)].set_facecolor('#dddddd')

plt.suptitle("2025数字图像处理-实验一：图像变换实验", fontproperties=font, fontsize=16)
plt.tight_layout(rect=[0, 0, 1, 0.95])
plt.subplots_adjust(top=0.9, hspace=0.3)



plt.savefig('image_transforms_results.png', dpi=300, bbox_inches='tight')
plt.show()