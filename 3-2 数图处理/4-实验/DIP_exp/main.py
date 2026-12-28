import sys
import os
import webbrowser
from PyQt5.QtWidgets import (
    QApplication, QMainWindow, QWidget, QVBoxLayout, QHBoxLayout, QLabel,
    QPushButton, QTabWidget, QFileDialog, QMenuBar, QAction, QStatusBar,
    QMessageBox, QDesktopWidget
)
from PyQt5.QtGui import QIcon, QPixmap, QFont
from PyQt5.QtCore import Qt


class ImageProcessingFramework(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("数字图像处理实验平台")
        self.setGeometry(100, 100, 800, 600)
        self.center_window()

        # 设置应用图标
        if os.path.exists("icon.png"):
            self.setWindowIcon(QIcon("icon.png"))
        else:
            # 如果没有图标文件，使用默认图标
            pass

        # 创建菜单栏
        self.create_menus()

        # 创建主界面
        self.central_widget = QWidget()
        self.setCentralWidget(self.central_widget)
        main_layout = QVBoxLayout(self.central_widget)
        main_layout.setAlignment(Qt.AlignCenter)

        # 标题
        title_label = QLabel("数字图像处理实验平台")
        title_label.setFont(QFont("Arial", 24, QFont.Bold))
        title_label.setAlignment(Qt.AlignCenter)
        title_label.setStyleSheet("color: #2c3e50; margin-bottom: 30px;")

        # 实验按钮
        buttons_layout = QVBoxLayout()
        buttons_layout.setSpacing(20)

        exp1_btn = self.create_experiment_button("实验一：图像变换实验", "#3498db")
        exp1_btn.clicked.connect(self.run_experiment1)

        exp2_btn = self.create_experiment_button("实验二：图像增强复原实验", "#2ecc71")
        exp2_btn.clicked.connect(self.run_experiment2)

        exp3_btn = self.create_experiment_button("实验三：CIFAR-10物体识别", "#9b59b6")
        exp3_btn.clicked.connect(self.run_experiment3)

        exp4_btn = self.create_experiment_button("实验四：图像分割处理实验", "#e74c3c")
        exp4_btn.clicked.connect(self.run_experiment4)

        buttons_layout.addWidget(exp1_btn)
        buttons_layout.addWidget(exp2_btn)
        buttons_layout.addWidget(exp3_btn)
        buttons_layout.addWidget(exp4_btn)

        # 添加到主布局
        main_layout.addWidget(title_label)
        main_layout.addLayout(buttons_layout)
        main_layout.addStretch()

        # 状态栏
        self.status_bar = QStatusBar()
        self.setStatusBar(self.status_bar)
        self.status_bar.showMessage("就绪")

    def center_window(self):
        """将窗口居中显示"""
        screen = QDesktopWidget().screenGeometry()
        size = self.geometry()
        self.move((screen.width() - size.width()) // 2,
                  (screen.height() - size.height()) // 2)

    def create_menus(self):
        """创建菜单栏"""
        menubar = self.menuBar()

        # 文件菜单
        file_menu = menubar.addMenu("文件")

        exit_action = QAction("退出", self)
        exit_action.triggered.connect(self.close)
        file_menu.addAction(exit_action)

        # 帮助菜单
        help_menu = menubar.addMenu("帮助")

        about_action = QAction("关于", self)
        about_action.triggered.connect(self.show_about)
        help_menu.addAction(about_action)

    def create_experiment_button(self, text, color):
        """创建实验按钮"""
        button = QPushButton(text)
        button.setFont(QFont("Arial", 14))
        button.setStyleSheet(
            f"QPushButton {{"
            f"  background-color: {color};"
            f"  color: white;"
            f"  border-radius: 10px;"
            f"  padding: 15px;"
            f"  min-width: 300px;"
            f"}}"
            f"QPushButton:hover {{"
            f"  background-color: #34495e;"
            f"}}"
        )
        return button

    def run_experiment1(self):
        """运行实验一：图像变换实验"""
        self.status_bar.showMessage("正在运行实验一：图像变换实验...")
        QApplication.processEvents()  # 更新UI

        try:
            # 动态导入实验一模块
            import experiment1

            # 检查是否有main函数
            if hasattr(experiment1, 'main'):
                experiment1.main()
                self.status_bar.showMessage("实验一完成！结果已保存为 image_transforms_results.png")

                # 询问是否打开结果图像
                reply = QMessageBox.question(
                    self, "实验一完成",
                    "实验一已完成！是否打开结果图像？",
                    QMessageBox.Yes | QMessageBox.No
                )

                if reply == QMessageBox.Yes:
                    # 打开结果图像
                    if os.path.exists("image_transforms_results.png"):
                        webbrowser.open("image_transforms_results.png")
                    else:
                        QMessageBox.warning(self, "警告", "未找到结果图像文件")
            else:
                # 如果没有main函数，尝试运行原始函数
                if hasattr(experiment1, 'experiment1'):
                    experiment1.experiment1()
                    self.status_bar.showMessage("实验一完成！结果已显示")
                else:
                    QMessageBox.warning(self, "警告", "实验一代码缺少可执行函数")
        except Exception as e:
            QMessageBox.critical(self, "错误", f"运行实验一时出错:\n{str(e)}")
            self.status_bar.showMessage("实验一运行失败")

    def run_experiment2(self):
        """运行实验二：图像增强复原实验"""
        self.status_bar.showMessage("正在运行实验二：图像增强复原实验...")
        QApplication.processEvents()  # 更新UI

        try:
            import experiment2

            if hasattr(experiment2, 'main'):
                experiment2.main()
                self.status_bar.showMessage("实验二完成！结果已显示")
            else:
                if hasattr(experiment2, 'experiment2'):
                    experiment2.experiment2()
                    self.status_bar.showMessage("实验二完成！结果已显示")
                else:
                    QMessageBox.warning(self, "警告", "实验二代码缺少可执行函数")
        except Exception as e:
            QMessageBox.critical(self, "错误", f"运行实验二时出错:\n{str(e)}")
            self.status_bar.showMessage("实验二运行失败")

    def run_experiment3(self):
        """运行实验三：CIFAR-10物体识别"""
        self.status_bar.showMessage("正在运行实验三：CIFAR-10物体识别...")
        QApplication.processEvents()  # 更新UI

        try:
            import experiment3

            if hasattr(experiment3, 'main'):
                experiment3.main()
                self.status_bar.showMessage("实验三完成！结果已显示")
            else:
                if hasattr(experiment3, 'experiment3'):
                    experiment3.experiment3()
                    self.status_bar.showMessage("实验三完成！结果已显示")
                else:
                    QMessageBox.warning(self, "警告", "实验三代码缺少可执行函数")
        except Exception as e:
            QMessageBox.critical(self, "错误", f"运行实验三时出错:\n{str(e)}")
            self.status_bar.showMessage("实验三运行失败")

    def run_experiment4(self):
        """运行实验四：图像分割处理实验"""
        self.status_bar.showMessage("正在运行实验四：图像分割处理实验...")
        QApplication.processEvents()  # 更新UI

        try:
            import experiment4

            if hasattr(experiment4, 'main'):
                experiment4.main()
                self.status_bar.showMessage("实验四完成！结果已保存")

                # 询问是否打开结果图像
                reply = QMessageBox.question(
                    self, "实验四完成",
                    "实验四已完成！是否打开结果图像？",
                    QMessageBox.Yes | QMessageBox.No
                )

                if reply == QMessageBox.Yes:
                    # 打开结果图像
                    if os.path.exists("traditional_segmentation_results.png"):
                        webbrowser.open("traditional_segmentation_results.png")
                    if os.path.exists("mask_rcnn_results.png"):
                        webbrowser.open("mask_rcnn_results.png")
            else:
                if hasattr(experiment4, 'experiment4'):
                    experiment4.experiment4()
                    self.status_bar.showMessage("实验四完成！结果已显示")
                else:
                    QMessageBox.warning(self, "警告", "实验四代码缺少可执行函数")
        except Exception as e:
            QMessageBox.critical(self, "错误", f"运行实验四时出错:\n{str(e)}")
            self.status_bar.showMessage("实验四运行失败")

    def show_about(self):
        """显示关于对话框"""
        QMessageBox.about(self, "关于",
                          "数字图像处理实验平台\n\n"
                          "版本: 1.0\n"
                          "作者: hzm\n"
                          "日期: 2025年6月\n\n"
                          "本平台集成数字图像处理课程的四个实验：\n"
                          "1. 图像变换实验\n"
                          "2. 图像增强复原实验\n"
                          "3. CIFAR-10物体识别\n"
                          "4. 图像分割处理实验"
                          )


if __name__ == "__main__":
    app = QApplication(sys.argv)

    # 设置应用样式
    app.setStyle("Fusion")

    # 检查并创建实验文件
    experiments = {
        "experiment1.py": "experiment1",
        "experiment2.py": "experiment2",
        "experiment3.py": "experiment3",
        "experiment4.py": "experiment4"
    }

    for filename, func_name in experiments.items():
        if not os.path.exists(filename):
            with open(filename, "w", encoding="utf-8") as f:
                f.write(f"# {filename.replace('.py', '')} 代码\n\n")
                f.write("import numpy as np\n")
                f.write("import cv2\n")
                f.write("import matplotlib.pyplot as plt\n\n")
                f.write(f"def {func_name}():\n")
                f.write(f"    \"\"\"执行{filename.replace('.py', '')}实验\"\"\"\n")
                f.write("    print(f\"正在运行{filename.replace('.py', '')}...\")\n")
                f.write("    # 在这里添加实验代码\n")
                f.write("    plt.figure()\n")
                f.write("    plt.title('实验结果')\n")
                f.write("    plt.show()\n\n")
                f.write(f"def main():\n")
                f.write(f"    {func_name}()\n\n")
                f.write("if __name__ == \"__main__\":\n")
                f.write("    main()\n")

    window = ImageProcessingFramework()
    window.show()
    sys.exit(app.exec_())