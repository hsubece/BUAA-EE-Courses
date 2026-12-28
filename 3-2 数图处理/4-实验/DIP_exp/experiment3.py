# 实验三代码将放置在这里
# ResNet-18
import time
import copy
import numpy as np
import torch
import torchvision.models
from tqdm import tqdm
from torchvision.transforms import transforms
from torch import nn, optim
from torch.utils.data import DataLoader
from torchvision.datasets import CIFAR10
import matplotlib.pyplot as plt
import torchvision
from torch.utils.tensorboard import SummaryWriter


def add_salt_and_pepper_noise(image, noise_level=0.1):
    # 生成随机噪声
    salt_pepper_noise = torch.rand_like(image)

    # 创建噪声掩码
    salt_mask = salt_pepper_noise < (noise_level / 2)
    pepper_mask = salt_pepper_noise > (1 - noise_level / 2)

    # 添加椒盐噪声
    noisy_image = image.clone()
    noisy_image[salt_mask] = 1.0  # 添加盐噪声（最大值）
    noisy_image[pepper_mask] = 0.0  # 添加椒噪声（最小值）

    return noisy_image


def add_salt_and_pepper_noise_to_dataset(dataset, noise_levels):
    noisy_datasets = {}
    for noise_level in noise_levels:
        noisy_data = []
        for image, label in dataset:
            noisy_image = add_salt_and_pepper_noise(image, noise_level)
            noisy_data.append((noisy_image, label))
        noisy_datasets[noise_level] = noisy_data
    return noisy_datasets


def experiment3():
    """执行CIFAR-10物体识别实验"""
    # GPU计算
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"使用设备: {device}")

    # 训练总轮数
    total_epochs = 10  # 实际运行时设置为10或更多
    # 每次取出样本数
    batch_size = 128
    # 初始学习率
    Lr = 0.1

    DATASET_PATH = './data'
    SAVE_PATH = './kaggle/working/'
    filename = f'{SAVE_PATH}best_cnn_model'

    torch.backends.cudnn.benchmark = True

    # 准备数据
    data_transforms = {
        'train': transforms.Compose([
            transforms.ToTensor(),
            transforms.RandomCrop(32, padding=4),
            transforms.RandomHorizontalFlip(p=0.5),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])
        ]),
        'valid': transforms.Compose([
            transforms.ToTensor(),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])
        ]),
    }

    # 准备数据集
    print("加载CIFAR-10数据集...")
    try:
        image_datasets = {
            'train': CIFAR10(DATASET_PATH, train=True, transform=data_transforms['train'], download=True),
            'valid': CIFAR10(DATASET_PATH, train=False, transform=data_transforms['valid'], download=True)
        }
    except:
        # 如果下载失败，尝试使用本地数据
        image_datasets = {
            'train': CIFAR10(DATASET_PATH, train=True, transform=data_transforms['train'], download=False),
            'valid': CIFAR10(DATASET_PATH, train=False, transform=data_transforms['valid'], download=False)
        }

    dataloaders = {
        x: DataLoader(image_datasets[x], batch_size=batch_size, shuffle=(x == 'train'))
        for x in ['train', 'valid']
    }

    # 定义模型
    model_ft = torchvision.models.resnet18(pretrained=False)
    model_ft.conv1 = nn.Conv2d(3, 64, 3, stride=1, padding=1, bias=False)
    model_ft.maxpool = nn.MaxPool2d(1, 1, 0)
    num_ftrs = model_ft.fc.in_features
    model_ft.fc = nn.Linear(num_ftrs, 10)
    model_ft = model_ft.to(device)

    # 创建损失函数
    loss_fn = nn.CrossEntropyLoss().to(device)

    # 训练模型
    print("==============当前模型要训练的层==============")
    for name, params in model_ft.named_parameters():
        if params.requires_grad:
            print(name)

    # 训练参数
    counter = 0
    total_step = {'train': 0, 'valid': 0}
    since = time.time()
    valid_loss_min = np.inf
    save_num = 0
    best_acc = 0

    # 存储训练指标
    train_losses = []
    valid_losses = []
    train_accs = []
    valid_accs = []

    for epoch in range(total_epochs):
        if counter / 10 == 1:
            counter = 0
            Lr = Lr * 0.5

        optimizer = optim.SGD(model_ft.parameters(), lr=Lr, momentum=0.9, weight_decay=5e-4)

        print(f'Epoch {epoch + 1}/{total_epochs}')
        print('-' * 10)

        for phase in ['train', 'valid']:
            model_ft.train() if phase == 'train' else model_ft.eval()
            running_loss = 0.0
            running_corrects = 0

            for inputs, labels in tqdm(dataloaders[phase], desc=f'{phase} epoch {epoch + 1}'):
                inputs, labels = inputs.to(device), labels.to(device)
                optimizer.zero_grad()

                with torch.set_grad_enabled(phase == 'train'):
                    outputs = model_ft(inputs)
                    loss = loss_fn(outputs, labels)
                    _, preds = torch.max(outputs, 1)

                    if phase == 'train':
                        loss.backward()
                        optimizer.step()

                running_loss += loss.item() * inputs.size(0)
                running_corrects += torch.sum(preds == labels.data)
                total_step[phase] += 1

            epoch_loss = running_loss / len(dataloaders[phase].dataset)
            epoch_acc = running_corrects.double() / len(dataloaders[phase].dataset)

            if phase == 'train':
                train_losses.append(epoch_loss)
                train_accs.append(epoch_acc.cpu().numpy())
            else:
                valid_losses.append(epoch_loss)
                valid_accs.append(epoch_acc.cpu().numpy())

            time_elapsed = time.time() - since
            print(f'{phase} Loss: {epoch_loss:.4f} Acc: {epoch_acc:.4f}')
            print(f'耗时: {time_elapsed // 60:.0f}m {time_elapsed % 60:.0f}s')

            if phase == 'valid' and epoch_loss < valid_loss_min:
                best_acc = epoch_acc
                best_model_wts = copy.deepcopy(model_ft.state_dict())
                state = {
                    'state_dict': model_ft.state_dict(),
                    'best_acc': best_acc,
                    'optimizer': optimizer.state_dict(),
                }
                save_name = f'{filename}_{save_num % 2}.pth'
                torch.save(state, save_name)
                print(f"保存最优模型，准确率: {best_acc * 100:.2f}%，文件名: {save_name}")
                valid_loss_min = epoch_loss
                counter = 0
                save_num += 1
            elif phase == 'valid':
                counter += 1

        print(f'当前学习率: {optimizer.param_groups[0]["lr"]:.7f}\n')

    time_elapsed = time.time() - since
    print(f'训练完成，总耗时: {time_elapsed // 60:.0f}m {time_elapsed % 60:.0f}s')
    print(f'最高验证集准确率: {best_acc:.4f}')
    print(f'最优模型保存在: {filename}_{(save_num - 1) % 2}.pth')

    # 绘制训练曲线
    plt.figure(figsize=(12, 5))
    plt.subplot(1, 2, 1)
    plt.plot(range(1, total_epochs + 1), train_losses, label='Train loss')
    plt.plot(range(1, total_epochs + 1), valid_losses, label='Verification loss')
    plt.xlabel('Round')
    plt.ylabel('Loss')
    plt.legend()
    plt.title('Loss vs Round')

    plt.subplot(1, 2, 2)
    plt.plot(range(1, total_epochs + 1), train_accs, label='Train accuracy')
    plt.plot(range(1, total_epochs + 1), valid_accs, label='Verification accuracy')
    plt.xlabel('Round')
    plt.ylabel('Accuracy')
    plt.legend()
    plt.title('Accuracy vs Round')

    plt.tight_layout()
    plt.savefig('training_curves.png')
    plt.show()

    # 加载最优模型
    model_ft.load_state_dict(torch.load(f'{filename}_{(save_num - 1) % 2}.pth', map_location=device)['state_dict'])
    model_ft.eval()

    # 测试集性能
    test_loss = 0.0
    correct = 0
    total = 0

    with torch.no_grad():
        for inputs, labels in dataloaders['valid']:
            inputs, labels = inputs.to(device), labels.to(device)
            outputs = model_ft(inputs)
            loss = loss_fn(outputs, labels)
            test_loss += loss.item()
            _, predicted = torch.max(outputs, 1)
            total += labels.size(0)
            correct += (predicted == labels).sum().item()

    test_loss /= len(dataloaders['valid'])
    accuracy = correct / total
    print(f'Test set loss: {test_loss:.4f}, Accuracy: {accuracy:.4f}')

    # 可视化测试结果
    classes = ['Airplane', 'Car', 'Bird', 'Cat', 'Deer', 'Dog', 'Frog', 'Horse', 'Boat', 'Truck']
    test_loader = DataLoader(image_datasets['valid'], batch_size=30, shuffle=True)

    with torch.no_grad():
        for inputs, labels in test_loader:
            inputs, labels = inputs.to(device), labels.to(device)
            outputs = model_ft(inputs)
            _, predicted = torch.max(outputs, 1)

            plt.figure(figsize=(15, 15))
            for i in range(min(30, inputs.size(0))):
                plt.subplot(5, 6, i + 1)
                # 反归一化图像
                img = inputs[i].cpu().numpy().transpose((1, 2, 0))
                mean = np.array([0.485, 0.456, 0.406])
                std = np.array([0.229, 0.224, 0.225])
                img = std * img + mean
                img = np.clip(img, 0, 1)

                plt.imshow(img)
                plt.axis('off')
                plt.title(f'Predicted: {classes[predicted[i]]}\nActual: {classes[labels[i]]}', fontsize=8)
            plt.suptitle('Visualization of CIFAR-10 test results', fontsize=16)
            plt.tight_layout()
            plt.savefig('test_results.png')
            plt.show()
            break

    # 噪声鲁棒性测试
    noise_levels = [0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.3]
    print("\n测试模型在不同噪声水平下的鲁棒性...")
    accuracies = []

    for noise_level in noise_levels:
        correct = 0
        total = 0

        with torch.no_grad():
            for inputs, labels in dataloaders['valid']:
                # 添加椒盐噪声
                noisy_inputs = add_salt_and_pepper_noise(inputs, noise_level)
                noisy_inputs = noisy_inputs.to(device)
                labels = labels.to(device)

                outputs = model_ft(noisy_inputs)
                _, predicted = torch.max(outputs, 1)
                total += labels.size(0)
                correct += (predicted == labels).sum().item()

        accuracy = correct / total
        accuracies.append(accuracy)
        print(f"Noise level: {noise_level}, Accuracy: {accuracy:.4f}")

    # 绘制噪声-准确率曲线
    plt.figure(figsize=(10, 6))
    plt.plot(noise_levels, accuracies, 'bo-')
    plt.title('Noise Level vs Accuracy')
    plt.xlabel('Noise Level')
    plt.ylabel('Accuracy')
    plt.grid(True)
    plt.ylim(0, 1)
    plt.savefig('noise_robustness.png')
    plt.show()


def main():
    """主函数，用于独立运行实验三"""
    experiment3()


if __name__ == "__main__":
    main()