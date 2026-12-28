try:
    with open('计算热机效率的吸放热问题浅析-汪迪.docx','rb') as fs1:
        data=fs1.read()
        print(type(data))
    with open('copied.docx','wb') as fs2:
        fs2.write(data)
except FileNotFoundError as e:
    print('指定文件无法打开.')
except IOError as e:
    print('读写文件时出现错误.')
print('程序执行结束.')