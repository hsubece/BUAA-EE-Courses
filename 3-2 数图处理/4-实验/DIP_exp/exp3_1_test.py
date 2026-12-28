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

if __name__ == "__main__":

    # 这里面的变量都相当于全局变量 ！！

    # GPU计算
    device = torch.device("cpu")

    #  训练总轮数
    total_epochs = 0
    # 每次取出样本数
    batch_size = 128
    # 初始学习率
    Lr = 0.1

    DATASET_PATH = './data'
    SAVE_PATH = './kaggle/working/'
    filename = '{}best_cnn_model'.format(SAVE_PATH)  # 文件扩展名在保存时添加

    torch.backends.cudnn.benchmark = True

    # 准备数据
    data_transforms = {
        'train': transforms.Compose([
            transforms.ToTensor()
            , transforms.RandomCrop(32, padding=4)  # 先四周填充0，在吧图像随机裁剪成32*32
            , transforms.RandomHorizontalFlip(p=0.5)  # 随机水平翻转 选择一个概率概率
            , transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])  # 均值，标准差
        ]),
        'valid': transforms.Compose([
            transforms.ToTensor()
            , transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])
        ]),
    }
    # 准备数据 这里将训练集和验证集写到了一个list里 否则后面的训练与验证阶段重复代码太多
    image_datasets = {
        x: CIFAR10(DATASET_PATH, train=True if x == 'train' else False,
                   transform=data_transforms[x], download=False) for x in ['train', 'valid']}

    dataloaders: dict = {
        x: torch.utils.data.DataLoader(
            image_datasets[x], batch_size=batch_size, shuffle=True if x == 'train' else False
        ) for x in ['train', 'valid']
    }

    # 定义模型
    model_ft = torchvision.models.resnet18(pretrained=False)

    # 修改模型
    model_ft.conv1 = nn.Conv2d(3, 64, 3, stride=1, padding=1, bias=False)  # 首层改成3x3卷积核
    model_ft.maxpool = nn.MaxPool2d(1, 1, 0)  # 图像太小 本来就没什么特征 所以这里通过1x1的池化核让池化层失效
    num_ftrs = model_ft.fc.in_features  # 获取（fc）层的输入的特征数
    model_ft.fc = nn.Linear(num_ftrs, 10)

    model_ft.to(device)
    # 创建损失函数
    loss_fn = nn.CrossEntropyLoss()
    loss_fn.to(device)

    # 训练模型
    # 显示要训练的模型
    print("==============当前模型要训练的层==============")
    for name, params in model_ft.named_parameters():
        if params.requires_grad:
            print(name)

    # 训练模型所需参数
    # 用于记录损失值未发生变化batch数
    counter = 0
    # 记录训练次数
    total_step = {
        'train': 0, 'valid': 0
    }
    # 记录开始时间
    since = time.time()
    # 记录当前最小损失值
    valid_loss_min = np.inf
    # 保存模型文件的尾标
    save_num = 0
    # 保存最优正确率
    best_acc = 0

    for epoch in range(total_epochs):
        # 动态调整学习率
        if counter / 10 == 1:
            counter = 0
            Lr = Lr * 0.5

        # 在每个epoch里重新创建优化器？？？
        optimizer = optim.SGD(model_ft.parameters(), lr=Lr, momentum=0.9, weight_decay=5e-4)

        print('Epoch {}/{}'.format(epoch + 1, total_epochs))
        print('-' * 10)
        print()
        # 训练和验证 每一轮都是先训练train 再验证valid
        for phase in ['train', 'valid']:
            # 调整模型状态
            if phase == 'train':
                model_ft.train()  # 训练
            else:
                model_ft.eval()  # 验证

            # 记录损失值
            running_loss = 0.0
            # 记录正确个数
            running_corrects = 0

            # 一次读取一个batch里面的全部数据
            for inputs, labels in tqdm(dataloaders[phase]):
                inputs = inputs.to(device)
                labels = labels.to(device)

                # 梯度清零
                optimizer.zero_grad()
                # 只有训练的时候计算和更新梯度
                with torch.set_grad_enabled(phase == 'train'):
                    outputs = model_ft(inputs)
                    loss = loss_fn(outputs, labels)

                    # torch.max() 返回的是一个元组 第一个参数是返回的最大值的数值 第二个参数是最大值的序号
                    _, preds = torch.max(outputs, 1)  # 前向传播 这里可以测试 在valid时梯度是否变化

                    # 训练阶段更新权重
                    if phase == 'train':
                        loss.backward()  # 反向传播
                        optimizer.step()  # 优化权重
                        # TODO:在SummaryWriter中记录学习率
                        # ....

                # 计算损失值
                running_loss += loss.item() * inputs.size(0)  # loss计算的是平均值，所以要乘上batch-size，计算损失的总和
                running_corrects += (preds == labels).sum()  # 计算预测正确总个数
                # 每个batch加1次
                total_step[phase] += 1

            # 一轮训练完后计算损失率和正确率
            epoch_loss = running_loss / len(dataloaders[phase].sampler)  # 当前轮的总体平均损失值
            epoch_acc = float(running_corrects) / len(dataloaders[phase].sampler)  # 当前轮的总正确率

            time_elapsed = time.time() - since
            print()
            print('当前总耗时 {:.0f}m {:.0f}s'.format(time_elapsed // 60, time_elapsed % 60))
            print('{} Loss: {:.4f}[{}] Acc: {:.4f}'.format(phase, epoch_loss, counter, epoch_acc))

            if phase == 'valid':
                # 得到最好那次的模型
                if epoch_loss < valid_loss_min:  # epoch_acc > best_acc:

                    best_acc = epoch_acc

                    # 保存当前模型
                    best_model_wts = copy.deepcopy(model_ft.state_dict())
                    state = {
                        'state_dict': model_ft.state_dict(),
                        'best_acc': best_acc,
                        'optimizer': optimizer.state_dict(),
                    }
                    # 只保存最近2次的训练结果
                    save_num = 0 if save_num > 1 else save_num
                    save_name_t = '{}_{}.pth'.format(filename, save_num)
                    torch.save(state, save_name_t)  # \033[1;31m 字体颜色：红色\033[0m
                    print(
                        "已保存最优模型，准确率:\033[1;31m {:.2f}%\033[0m，文件名：{}".format(best_acc * 100, save_name_t))
                    save_num += 1
                    valid_loss_min = epoch_loss
                    counter = 0
                else:
                    counter += 1

        print()
        print('当前学习率 : {:.7f}'.format(optimizer.param_groups[0]['lr']))
        print()

    # 训练结束
    time_elapsed = time.time() - since
    print()

    save_num = save_num - 1
    save_num = save_num if save_num < 0 else 1
    save_name_t = '{}_{}.pth'.format(filename, save_num)

    checkpoint = torch.load('./kaggle/working/best_cnn_model_1.pth', map_location=torch.device('cpu'))
    model_ft.load_state_dict(checkpoint['state_dict'])
    model_ft.eval()

    model_ft.to(device)

    # 定义损失函数
    loss_fn = nn.CrossEntropyLoss()

    # 测试集上的预测
    test_loss = 0.0
    correct = 0
    num_samples = 0

    with torch.no_grad():
        for inputs, labels in dataloaders['valid']:
            inputs, labels = inputs.to(device), labels.to(device)
            outputs = model_ft(inputs)
            loss = loss_fn(outputs, labels)
            test_loss += loss.item()
            _, predicted = torch.max(outputs, 1)
            correct += (predicted == labels).sum().item()
            num_samples += labels.size(0)

    test_loss /= len(dataloaders['valid'])
    accuracy = correct / num_samples

    print(f'Test Loss: {test_loss:.4f}, Accuracy: {accuracy:.4f}')

    classes = ['airplane', 'automobile', 'bird', 'cat', 'deer', 'dog', 'frog', 'horse', 'ship', 'truck']

    model_ft.eval()
    test_loader = DataLoader(image_datasets['valid'], batch_size=30, shuffle=True)

    with torch.no_grad():
        for inputs, labels in test_loader:
            inputs, labels = inputs.to(device), labels.to(device)
            outputs = model_ft(inputs)
            _, predicted = torch.max(outputs, 1)

            plt.figure(figsize=(15, 15))
            for i in range(inputs.size(0)):
                img = inputs[i].cpu().numpy().transpose((1, 2, 0))
                plt.subplot(5, 6, i + 1)
                img = (img - np.min(img)) / (np.max(img) - np.min(img))  # 将图像数据归一化到 [0, 1] 范围
                plt.imshow(img)
                plt.axis('off')
                plt.title(f'Predicted: {classes[predicted[i]]}\nActual: {classes[labels[i]]}')
            plt.show()
            break  # 只显示一次


    noise_levels = [0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.3]
    noisy_datasets = add_salt_and_pepper_noise_to_dataset(image_datasets['valid'], noise_levels)

    accuracies = []

    for noise_level, noisy_data in noisy_datasets.items():
        noisy_loader = DataLoader(noisy_data, batch_size=128, shuffle=False)

        correct = 0
        total = 0

        with torch.no_grad():
            for inputs, labels in noisy_loader:
                inputs, labels = inputs.to(device), labels.to(device)
                outputs = model_ft(inputs)
                _, predicted = torch.max(outputs, 1)
                total += labels.size(0)
                correct += (predicted == labels).sum().item()

        with torch.no_grad():
            for inputs, labels in noisy_loader:
                inputs, labels = inputs.to(device), labels.to(device)
                outputs = model_ft(inputs)
                _, predicted = torch.max(outputs, 1)

                plt.figure(figsize=(15, 18))
                plt.axis('off')
                plt.title(f'Adding Noise Intensity with :{noise_level}')
                for i in range(30):
                    img = inputs[i].cpu().numpy().transpose((1, 2, 0))
                    plt.subplot(5, 6, i + 1)
                    img = (img - np.min(img)) / (np.max(img) - np.min(img))  # 将图像数据归一化到 [0, 1] 范围
                    plt.imshow(img)
                    plt.axis('off')
                    plt.title(f'Predicted: {classes[predicted[i]]}\nActual: {classes[labels[i]]}')
                plt.show()
                break  # 只显示一次

        accuracy = correct / total
        accuracies.append(accuracy)
        print(f"Noise Level: {noise_level}, Accuracy: {accuracy:.4f}")

    # 绘制噪声强度与准确率的曲线
    plt.plot(noise_levels, accuracies, marker='o')
    plt.xlabel('Noise Level')
    plt.ylabel('Accuracy')
    plt.title('Noise Level vs Accuracy')
    plt.ylim([0, 1])
    plt.grid(True)
    plt.show()