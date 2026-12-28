import os
import cv2
import numpy as np
import matplotlib.pyplot as plt
from skimage import io, color, measure
from sklearn.metrics import confusion_matrix
import torch
import torchvision
from torchvision.models.detection import maskrcnn_resnet50_fpn
from torchvision.transforms import functional as F
from PIL import Image
from ultralytics import YOLO
from PyQt5.QtWidgets import QFileDialog, QMessageBox


# ====================
# 传统图像分割方法
# ====================
def traditional_segmentation(img):
    """执行传统图像分割方法"""
    # 如果传入的是彩色图像，转换为灰度图
    if len(img.shape) == 3:
        img = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    results = {}

    # 1. 中值滤波对比
    windows = [3, 5, 7]
    filtered_imgs = []
    for window in windows:
        filtered = cv2.medianBlur(img, window)
        filtered_imgs.append(filtered)
        results[f'median_{window}'] = filtered

    # 2. Otsu阈值分割 - 使用5x5中值滤波后的图像
    _, otsu_thresh = cv2.threshold(filtered_imgs[1], 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    results['otsu'] = otsu_thresh

    # 3. 形态学处理
    kernel_sizes = [1, 3, 5]
    morph_results = []
    for r in kernel_sizes:
        kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
        cleaned = cv2.morphologyEx(otsu_thresh, cv2.MORPH_OPEN, kernel)
        morph_results.append(cleaned)
        results[f'morph_{r}'] = cleaned

    # 返回所有处理结果
    return results


# ====================
# 深度学习分割方法
# ====================
def deep_learning_segmentation(image_path):
    """使用YOLO进行图像分割"""
    # 加载模型
    model = YOLO("yolo11x-seg.pt")  # 加载官方模型

    # 预测图像
    results = model.predict(image_path)

    # 保存并返回结果路径
    base_name = os.path.basename(image_path)
    name, ext = os.path.splitext(base_name)
    result_path = f"{name}_dl_result{ext}"

    for result in results:
        result.save(filename=result_path)

    return result_path


# ====================
# Mask R-CNN分割方法
# ====================
def mask_rcnn_segmentation(image_path):
    """使用Mask R-CNN进行图像分割"""
    # 加载预训练的Mask R-CNN模型
    model = maskrcnn_resnet50_fpn(pretrained=True)
    model.eval()

    # 加载图像
    img = Image.open(image_path).convert("RGB")
    img_tensor = F.to_tensor(img)

    # 使用模型进行预测
    with torch.no_grad():
        prediction = model([img_tensor])

    # 获取掩码
    masks = prediction[0]['masks']
    scores = prediction[0]['scores']
    labels = prediction[0]['labels']

    # 只保留高置信度的掩码
    keep = scores > 0.7
    masks = masks[keep]
    labels = labels[keep]

    # 创建空白掩码图像
    mask_img = np.zeros((img.height, img.width), dtype=np.uint8)

    # 为每个实例分配不同的颜色
    for i, mask in enumerate(masks):
        mask = mask[0].mul(255).byte().cpu().numpy()
        mask_img = np.where(mask > 128, (i + 1) * 50, mask_img)

    # 保存结果
    base_name = os.path.basename(image_path)
    name, ext = os.path.splitext(base_name)
    result_path = f"{name}_rcnn_result{ext}"
    cv2.imwrite(result_path, mask_img)

    return result_path


# ====================
# 主实验函数
# ====================
def experiment4():
    """执行图像分割处理实验"""
    print("正在运行实验四：图像分割处理实验...")

    # 使用文件对话框选择图像
    file_path, _ = QFileDialog.getOpenFileName(
        None, "选择要分割的图像", "", "图像文件 (*.jpg *.jpeg *.png)"
    )

    if not file_path:
        print("未选择图像，取消操作")
        return None

    # 读取原始图像
    original_img = cv2.imread(file_path)
    if original_img is None:
        QMessageBox.critical(None, "错误", f"无法读取图像: {file_path}")
        return None

    # 执行传统图像分割
    traditional_results = traditional_segmentation(original_img.copy())

    # 执行深度学习分割
    dl_result_path = deep_learning_segmentation(file_path)

    # 执行Mask R-CNN分割
    rcnn_result_path = mask_rcnn_segmentation(file_path)

    # 读取结果图像
    dl_result_img = cv2.imread(dl_result_path)
    rcnn_result_img = cv2.imread(rcnn_result_path)

    # 创建综合结果图
    plt.figure(figsize=(18, 12))

    # 原始图像
    plt.subplot(2, 4, 1)
    plt.imshow(cv2.cvtColor(original_img, cv2.COLOR_BGR2RGB))
    plt.title("Original Image")
    plt.axis('off')

    # 传统分割结果 - 中值滤波 (5x5)
    plt.subplot(2, 4, 2)
    plt.imshow(traditional_results['median_5'], cmap='gray')
    plt.title("Median Filtering (5x5)")
    plt.axis('off')

    # 传统分割结果 - Otsu阈值
    plt.subplot(2, 4, 3)
    plt.imshow(traditional_results['otsu'], cmap='gray')
    plt.title("Otsu Threshold Segmentation")
    plt.axis('off')

    # 传统分割结果 - 形态学处理 (r=3)
    plt.subplot(2, 4, 4)
    plt.imshow(traditional_results['morph_3'], cmap='gray')
    plt.title("Morphological Processing (r=3)")
    plt.axis('off')

    # 深度学习分割结果 (YOLO)
    plt.subplot(2, 4, 5)
    if dl_result_img is not None:
        plt.imshow(cv2.cvtColor(dl_result_img, cv2.COLOR_BGR2RGB))
    plt.title("YOLO Segmentation")
    plt.axis('off')

    # Mask R-CNN分割结果
    plt.subplot(2, 4, 6)
    if rcnn_result_img is not None:
        plt.imshow(cv2.cvtColor(rcnn_result_img, cv2.COLOR_BGR2RGB))
    plt.title("Mask R-CNN Segmentation")
    plt.axis('off')

    # 比较图1
    plt.subplot(2, 4, 7)
    plt.imshow(cv2.cvtColor(original_img, cv2.COLOR_BGR2RGB))
    plt.title("Traditional vs YOLO")
    plt.axis('off')

    # 比较图2
    plt.subplot(2, 4, 8)
    plt.imshow(cv2.cvtColor(original_img, cv2.COLOR_BGR2RGB))
    plt.title("Traditional vs Mask R-CNN")
    plt.axis('off')

    # 保存综合结果
    base_name = os.path.basename(file_path)
    name, ext = os.path.splitext(base_name)
    combined_path = f"{name}_combined_results{ext}"
    plt.tight_layout()
    plt.savefig(combined_path, bbox_inches='tight')

    # 显示结果
    plt.show()

    return combined_path


def main():
    """主函数，用于直接运行此脚本"""
    experiment4()


if __name__ == "__main__":
    main()