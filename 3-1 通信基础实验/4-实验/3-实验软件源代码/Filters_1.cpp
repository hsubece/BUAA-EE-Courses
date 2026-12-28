#include "Decode.h"

/*Lab2 - 频谱分析*/
//rx_signal:时域信号
//fft_signal:执行FFT之后的频域响应
//spec_update_plan:执行FFT的fftwf_plan
//fft_len:时域信号点数
//fs:时域信号采样率
//resolution2:显示频谱时,降采样至该分辨率
//specfig:用于显示的SpectrumData实例
// 
void get_spec(fftwf_complex* rx_signal, fftwf_complex* fft_signal, fftwf_plan spec_update_plan, int fft_len, float fs, float resolution2, SpectrumData* specfig) {
	fftwf_execute_dft(spec_update_plan, rx_signal, fft_signal);
	float real = 0, imag = 0;
	float* spec = (float*)malloc(fft_len * sizeof(float));
	//fftshift
	for (int n = 0; n < fft_len / 2; n++) {
		real = fft_signal[n + fft_len / 2][0];
		imag = fft_signal[n + fft_len / 2][1];
		spec[n] = 10 * log10f(real * real + imag * imag);//功率谱
		real = fft_signal[n][0];
		imag = fft_signal[n][1];
		spec[n + fft_len / 2] = 10 * log10f(real * real + imag * imag);
	}
	spec[fft_len / 2] = spec[fft_len / 2 + 1];//去直流偏置

	float resolution1 = fs / fft_len;//原始频率分辨率1/T
	int N2, decimation_factor;
	//数据抽取因子
	decimation_factor = int(resolution2 / resolution1);
	//降采样后的数据长度
	N2 = fft_len / decimation_factor;
	//因为数据抽取因子经过取整，所以resolution2与设定值可能有微小差异
	resolution2 = resolution1 * decimation_factor;

	//以降采样倍数为间隔取最大值
	float current_value, max_value;
	float* spec_downs = (float*)malloc(N2 * sizeof(float));
	for (int n = 0; n < N2; n++)
	{
		max_value = -INFINITY;
		for (int i = 0; i < decimation_factor; i++)
		{
			current_value = spec[n * decimation_factor + i];
			if (current_value > max_value)
				max_value = current_value;
		}
		spec_downs[n] = max_value;
	}

	//平滑
	float* spec_s = (float*)malloc(N2 * sizeof(float));
	Smooth(spec_downs, spec_s, N2, 10);
	specfig->N2 = N2;//频谱点数
	specfig->fs = fs;//采样率
	specfig->resolution2 = resolution2;//分辨率
	specfig->_spec_dat.allocate(N2);//申请内存
	specfig->_spec_dat.data_cpy(spec_s, N2);//拷贝数据
	free(spec);//释放内存
	free(spec_s);
	free(spec_downs);
}

