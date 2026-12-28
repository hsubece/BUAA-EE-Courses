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


# ====================
# 传统图像分割方法
# ====================
def traditional_segmentation(image_path):
    # 读取图像
    img = cv2.imread(image_path, cv2.IMREAD_GRAYSCALE)
    if img is None:
        raise FileNotFoundError(f"Image not found at {image_path}")

    # 1. 中值滤波对比
    plt.figure(figsize=(15, 10))

    # 原始图像
    plt.subplot(2, 3, 1)
    plt.imshow(img, cmap='gray')
    plt.title('Original Image')

    # 不同窗口大小的中值滤波
    windows = [3, 5, 7]
    filtered_imgs = []
    for i, window in enumerate(windows):
        filtered = cv2.medianBlur(img, window)
        filtered_imgs.append(filtered)
        plt.subplot(2, 3, i + 2)
        plt.imshow(filtered, cmap='gray')
        plt.title(f'Median Filter {window}x{window}')

    # 2. Otsu阈值分割
    plt.subplot(2, 3, 5)
    _, otsu_thresh = cv2.threshold(filtered_imgs[1], 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    plt.imshow(otsu_thresh, cmap='gray')
    plt.title('Otsu Thresholding')

    # 3. 形态学处理
    plt.subplot(2, 3, 6)
    kernel_sizes = [1, 3, 5]
    morph_results = []

    for r in kernel_sizes:
        kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
        # 先腐蚀后膨胀（开运算）
        cleaned = cv2.morphologyEx(otsu_thresh, cv2.MORPH_OPEN, kernel)
        morph_results.append(cleaned)

    # 显示r=3的效果
    plt.imshow(morph_results[1], cmap='gray')
    plt.title('Morphology (r=3)')

    plt.tight_layout()
    plt.savefig('traditional_segmentation_results.png')
    plt.show()

    return {
        'filtered': filtered_imgs,
        'otsu': otsu_thresh,
        'morphology': morph_results
    }


# ====================
# Mask R-CNN 分割
# ====================
class MaskRCNN_Segmenter:
    def __init__(self):
        self.device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
        self.model = maskrcnn_resnet50_fpn(pretrained=True).to(self.device)
        self.model.eval()
        self.coco_names = [
            'BG', 'person', 'bicycle', 'car', 'motorcycle', 'airplane', 'bus',
            'train', 'truck', 'boat', 'traffic light', 'fire hydrant', 'stop sign',
            'parking meter', 'bench', 'bird', 'cat', 'dog', 'horse', 'sheep', 'cow',
            'elephant', 'bear', 'zebra', 'giraffe', 'backpack', 'umbrella', 'handbag',
            'tie', 'suitcase', 'frisbee', 'skis', 'snowboard', 'sports ball', 'kite',
            'baseball bat', 'baseball glove', 'skateboard', 'surfboard', 'tennis racket',
            'bottle', 'wine glass', 'cup', 'fork', 'knife', 'spoon', 'bowl', 'banana',
            'apple', 'sandwich', 'orange', 'broccoli', 'carrot', 'hot dog', 'pizza',
            'donut', 'cake', 'chair', 'couch', 'potted plant', 'bed', 'dining table',
            'toilet', 'tv', 'laptop', 'mouse', 'remote', 'keyboard', 'cell phone',
            'microwave', 'oven', 'toaster', 'sink', 'refrigerator', 'book', 'clock',
            'vase', 'scissors', 'teddy bear', 'hair drier', 'toothbrush'
        ]

    def segment(self, image_path, confidence=0.7):
        # 加载图像
        img = Image.open(image_path).convert("RGB")
        img_tensor = F.to_tensor(img).unsqueeze(0).to(self.device)

        # 预测
        with torch.no_grad():
            predictions = self.model(img_tensor)

        # 处理预测结果
        pred = predictions[0]
        masks = pred['masks'].cpu().numpy()
        scores = pred['scores'].cpu().numpy()
        labels = pred['labels'].cpu().numpy()

        # 筛选高置信度结果
        valid_detections = scores > confidence
        masks = masks[valid_detections]
        labels = labels[valid_detections]
        scores = scores[valid_detections]

        # 创建彩色分割图
        segmented = np.zeros(img.size[::-1] + (3,), dtype=np.uint8)
        color_mask = np.zeros((*img.size[::-1], 3), dtype=np.uint8)

        for i, (mask, label_id) in enumerate(zip(masks, labels)):
            mask = mask[0] > 0.5  # 二值化掩模
            color = np.random.randint(0, 255, 3)
            color_mask[mask] = color
            segmented[mask] = color

            # 在图像上标注类别和置信度
            y, x = np.where(mask)
            if len(x) > 0 and len(y) > 0:
                text = f"{self.coco_names[label_id]}: {scores[i]:.2f}"
                cv2.putText(segmented, text, (min(x), min(y) - 10),
                            cv2.FONT_HERSHEY_SIMPLEX, 0.5, (255, 255, 255), 1)

        # 与原图叠加
        img_np = np.array(img)
        blended = cv2.addWeighted(img_np, 0.7, segmented, 0.3, 0)

        # 可视化
        plt.figure(figsize=(15, 5))
        plt.subplot(1, 3, 1)
        plt.imshow(img_np)
        plt.title('Original Image')

        plt.subplot(1, 3, 2)
        plt.imshow(segmented)
        plt.title('Segmentation Masks')

        plt.subplot(1, 3, 3)
        plt.imshow(blended)
        plt.title('Blended Result')

        plt.tight_layout()
        plt.savefig('mask_rcnn_results.png')
        plt.show()

        return {
            'masks': masks,
            'labels': labels,
            'scores': scores,
            'segmented': segmented,
            'blended': blended
        }


# ====================
# 噪声强度测试
# ====================
def noise_test(image_path, model):
    img = cv2.imread(image_path, cv2.IMREAD_GRAYSCALE)
    noise_levels = [0, 0.05, 0.1, 0.2, 0.3, 0.5]
    accuracies = []

    for level in noise_levels:
        # 添加高斯噪声
        noisy = img.copy()
        noise = np.random.normal(0, level * 255, img.shape)
        noisy = np.clip(noisy + noise, 0, 255).astype(np.uint8)

        # 传统方法处理
        filtered = cv2.medianBlur(noisy, 5)
        _, thresh = cv2.threshold(filtered, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)

        # 评估准确性（假设纯净图像为ground truth）
        _, clean_thresh = cv2.threshold(img, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
        tn, fp, fn, tp = confusion_matrix(clean_thresh.flatten() // 255, thresh.flatten() // 255).ravel()
        accuracy = (tp + tn) / (tp + tn + fp + fn)
        accuracies.append(accuracy)

    # 绘制噪声-准确率曲线
    plt.figure(figsize=(10, 6))
    plt.plot(noise_levels, accuracies, 'bo-')
    plt.title('Noise Intensity vs Segmentation Accuracy')
    plt.xlabel('Noise Level (σ/255)')
    plt.ylabel('Accuracy')
    plt.grid(True)
    plt.savefig('noise_accuracy_curve.png')
    plt.show()


# ====================
# 主程序
# ====================
if __name__ == "__main__":
    image_path = "test_seg.png"  # 替换为你的图像路径

    print("=" * 50)
    print("传统图像分割方法处理中...")
    traditional_results = traditional_segmentation(image_path)

    print("=" * 50)
    print("Mask R-CNN 分割处理中...")
    segmenter = MaskRCNN_Segmenter()
    maskrcnn_results = segmenter.segment(image_path)

    print("=" * 50)
    print("噪声强度测试中...")
    noise_test(image_path, traditional_segmentation)

    print("=" * 50)
    print("所有实验已完成！结果已保存为PNG文件")