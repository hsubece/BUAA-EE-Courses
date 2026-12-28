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
from torch.utils.tensorboard import SummaryWriter
import os

if __name__ == "__main__":
    train_loss = []
    valid_loss = []
    train_acc = []
    valid_acc = []
    
    # GPU计算
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    
    # 训练总轮数
    total_epochs = 5
    # 每次取出样本数
    batch_size = 128
    # 初始学习率
    Lr = 0.1

    # 修改为你的实际数据集路径
    DATASET_PATH = 'C:/Users/86134/Desktop/cifar-10-batches-py'  # 更新为你的实际路径
    SAVE_PATH = './kaggle/working/'
    os.makedirs(SAVE_PATH, exist_ok=True)  # 确保保存路径存在
    filename = os.path.join(SAVE_PATH, 'best_cnn_model')  # 使用os.path.join更安全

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
    
    # 准备数据集 - 使用本地数据
    print(f"正在从 {DATASET_PATH} 加载数据集...")
    try:
        image_datasets = {
            'train': CIFAR10(root=DATASET_PATH, train=True, transform=data_transforms['train'], download=False),
            'valid': CIFAR10(root=DATASET_PATH, train=False, transform=data_transforms['valid'], download=False)
        }
        print("数据集加载成功！")
    except RuntimeError as e:
        print(f"加载本地数据集失败: {e}")
        print("尝试自动下载数据集...")
        image_datasets = {
            'train': CIFAR10(root='./data', train=True, transform=data_transforms['train'], download=True),
            'valid': CIFAR10(root='./data', train=False, transform=data_transforms['valid'], download=True)
        }

    dataloaders = {
        x: DataLoader(
            image_datasets[x], batch_size=batch_size, 
            shuffle=True if x == 'train' else False,
            num_workers=4, pin_memory=True
        ) for x in ['train', 'valid']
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
                train_loss.append(epoch_loss)
                train_acc.append(epoch_acc.cpu().numpy())
            else:
                valid_loss.append(epoch_loss)
                valid_acc.append(epoch_acc.cpu().numpy())
            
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

    # 绘制曲线
    plt.figure(figsize=(12, 5))
    plt.subplot(1, 2, 1)
    plt.plot(range(1, total_epochs + 1), train_loss, label='train')
    plt.plot(range(1, total_epochs + 1), valid_loss, label='valid')
    plt.xlabel('Epoch')
    plt.ylabel('Loss')
    plt.legend()
    plt.title('Loss vs Epoch')

    plt.subplot(1, 2, 2)
    plt.plot(range(1, total_epochs + 1), train_acc, label='train')
    plt.plot(range(1, total_epochs + 1), valid_acc, label='valid')
    plt.xlabel('Epoch')
    plt.ylabel('Accuracy')
    plt.legend()
    plt.title('Accuracy vs Epoch')

    plt.tight_layout()
    plt.show()