import cv2
import numpy as np
import matplotlib.pyplot as plt
from scipy.linalg import hadamard
from tqdm import tqdm


def getthreshold(imgfft, percent):
    sortedfft = np.sort(imgfft.flatten(), kind='quicksort')
    idx = int(imgfft.size * percent)
    return sortedfft[idx]


def calc_psnr(a, b):
    if a.shape != b.shape:
        assert 'a.shape should be exactly same as b.shape'
    H, W = a.shape
    MSE = np.sum(np.square(a.astype(np.float64) - b.astype(np.float64))) / H / W
    PSNR = 10 * np.log10(255 * 255 / MSE)
    return PSNR


def fourier(img, percent):
    fft_img = np.fft.fftshift(np.fft.fft2(img))
    fft_abs_img = np.abs(fft_img)
    fft_abs_img = 20 * np.log10(fft_abs_img + 1)
    clearthreshold = getthreshold(fft_abs_img, percent)
    fft_abs_img_proc = fft_abs_img.copy()
    fft_img[fft_abs_img <= clearthreshold] = 0
    fft_abs_img_proc[fft_abs_img <= clearthreshold] = 0
    img_proc = np.abs(np.fft.ifft2(np.fft.ifftshift(fft_img)))
    psnr = calc_psnr(img, img_proc)
    return fft_abs_img.astype(np.uint8), \
        fft_abs_img_proc.astype(np.uint8), \
        img_proc.astype(np.uint8), \
        psnr


def dct(img, percent):
    dct_img = cv2.dct(img.astype(np.float32))
    dct_img_show = 80 * np.log10(np.abs(dct_img) + 1)
    clearthreshold = getthreshold(dct_img_show, percent)
    dct_img_proc = dct_img.copy()
    dct_img_proc[dct_img_show <= clearthreshold] = 0
    img_proc = cv2.idct(dct_img_proc)
    dct_img_proc = 80 * np.log10(np.abs(dct_img_proc) + 1)
    psnr = calc_psnr(img, img_proc)
    return dct_img_show.astype(np.uint8), \
        dct_img_proc.astype(np.uint8), \
        img_proc.astype(np.uint8), \
        psnr


def do_hadamard(img):
    img = np.float32(img) / 255.0
    w = img.shape[0]
    hadamard_mat = hadamard(w)
    wht_img = np.matmul(np.matmul(hadamard_mat, img), hadamard_mat)
    wht_img = wht_img / np.float32(w)
    return wht_img


def wht(img, percent):
    dct_img = do_hadamard(img)
    dct_img_show = 512 * np.abs(dct_img)
    clearthreshold = getthreshold(dct_img_show, percent)
    dct_img_proc = dct_img.copy()
    dct_img_proc[dct_img_show <= clearthreshold] = 0
    img_proc = do_hadamard(dct_img_proc) * 512 * 128
    dct_img_proc = 512 * np.abs(dct_img_proc)
    psnr = calc_psnr(img, img_proc)
    return dct_img_show.astype(np.uint8), \
        dct_img_proc.astype(np.uint8), \
        img_proc.astype(np.uint8), \
        psnr


def get_nonzero_vs_psnr(img):
    psrr_list = []
    for i in tqdm(range(1, 99)):
        percent = 1.0 - float(i) * 0.01
        _, _, _, fft_psrr = fourier(img, percent)
        _, _, _, dct_psrr = dct(img, percent)
        _, _, _, wht_psrr = wht(img, percent)
        psrr_list.append([fft_psrr, dct_psrr, wht_psrr])
    psrr_list = np.array(psrr_list)

    xaxis = np.arange(1, 99).astype(np.float32)
    xaxis = 512.0 * 512.0 * xaxis * 0.01
    plt.plot(psrr_list[:, 0], xaxis, label='DFT')
    plt.plot(psrr_list[:, 1], xaxis, label='DCT')
    plt.plot(psrr_list[:, 2], xaxis, label='WHT')
    plt.legend()
    plt.xlabel('PSNR')
    plt.ylabel('non zero element count')
    plt.title('non-zero element vs PSNR')
    plt.savefig('non-zero_vs_PSNR.png')
    plt.show()


if __name__ == "__main__":
    image = cv2.imread("D:\download\lena\lena.jpg", cv2.IMREAD_GRAYSCALE)
    print(f'image shape: {image.shape}')
    fft_image, fft_image_proc, image_proc, psnr = wht(image, 0.950)
    cv2.imshow('Original', image)
    cv2.imshow('Transformed', fft_image)
    cv2.imwrite('tmp/t.png', fft_image)
    cv2.imshow('Processed transformed', fft_image_proc)
    cv2.imwrite('tmp/pt.png', fft_image_proc)
    cv2.imshow('Processed', image_proc)
    cv2.imwrite('tmp/p.png', image_proc)
    print(f'psnr = {psnr}')
    cv2.waitKey(0)
    cv2.destroyAllWindows()

    # get_nonzero_vs_psnr(image)

def setup_image_displays(self):
    # 原始图像
    self.lbl_orig = tk.Label(self.frame, text="原始图像")
    self.lbl_orig.grid(row=1, column=0)
    self.canvas_orig = tk.Canvas(self.frame, width=256, height=256)
    self.canvas_orig.grid(row=2, column=0)

    # 各变换结果显示（傅立叶、DCT、哈达玛）
    transforms = ['傅立叶变换', 'DCT变换', '哈达玛变换']
    for i, name in enumerate(transforms, start=1):
        lbl = tk.Label(self.frame, text=name)
        lbl.grid(row=1, column=i*2-1, columnspan=2)
        
        # 频谱图
        canvas_spec = tk.Canvas(self.frame, width=256, height=256)
        canvas_spec.grid(row=2, column=i*2-1)
        
        # 重建图像
        canvas_recon = tk.Canvas(self.frame, width=256, height=256)
        canvas_recon.grid(row=2, column=i*2)
        
        # PSNR显示
        lbl_psnr = tk.Label(self.frame, text="PSNR: -")
        lbl_psnr.grid(row=3, column=i*2-1, columnspan=2)
        
        # 存储到对象属性
        setattr(self, f'canvas_{name}_spec', canvas_spec)
        setattr(self, f'canvas_{name}_recon', canvas_recon)
        setattr(self, f'lbl_{name}_psnr', lbl_psnr)

        