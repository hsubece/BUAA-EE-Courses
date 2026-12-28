#include "Decode.h"

namespace ns_filters {
	float remain[500] = { 0 };
}
using namespace ns_filters;

/*Lab2 - 频谱平滑*/
//input:输入
//output:平滑输出
//length:输入长度
//w_smooth:平滑窗长
// 
void Smooth(float* input, float* output, int length, int w_smooth) {
	int half = w_smooth / 2;
	int subw;
	for (int i = 0; i < length; i++)
	{
		output[i] = 0.f;//初始化
		if (i < half)
		{
			subw = 2 * i + 1;//以点i为中心局部平均
			for (int j = 0; j < subw; j++)
			{
				output[i] = output[i] + input[j];
			}
			output[i] = output[i] / subw;
		}
		else if (i < length - half)
		{
			for (int j = i - half; j < i + half; j++)
			{
				output[i] = output[i] + input[j];
			}
			output[i] = output[i] / w_smooth;
		}
		else
		{
			subw = 2 * (length - 1 - i) + 1;
			for (int j = length - subw; j < length; j++)
			{
				output[i] = output[i] + input[j];
			}
			output[i] = output[i] / subw;
		}
	}
}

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

	//for (int n = 0; n < fft_len ; n++) {
	//	real = fft_signal[n][0];
	//	imag = fft_signal[n][1];
	//	spec[n] = 10 * log10f(real * real + imag * imag);//功率谱
	//}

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

/*Lab5 - 下变频*/
//rx_signal:输入中频信号,同时为输出
//signal_len:输入信号点数
//omega_c:中频角频率/采样率=2pi*fc/fs
//offset:为了保证数据块之间的连续性,offset以前的输入数据不做下变频
// 
void DownConverts(fftwf_complex* rx_signal, int signal_len, float omega_c, int offset) {
	for (int i = offset; i < signal_len; i++)
	{
		float comp_re = cosf(omega_c * i);
		float comp_im = -sinf(omega_c * i);
		float re = rx_signal[i][0];
		float im = rx_signal[i][1];
		rx_signal[i][0] = re * comp_re - im * comp_im;
		rx_signal[i][1] = re * comp_im + im * comp_re;
	}
}


/*Lab5 - 生成LPF系数*/
//lp_len:滤波器冲激响应长度
//lp_core:LPF系数数组的首地址
//bw:滤波器单边带宽
//fs:采样率
// 
//sinc函数
inline float Div(int lp_len, float omega, int i);
//窗函数法
void GetLpCoe(int lp_len, float* lp_core, float bw, float fs) {
	float omega = 2 * PI * bw / fs;
	for (int i = 0; i < lp_len; i++) {
		float window = 0.42 - 0.5 * cos(2 * PI * i / (lp_len - 1)) + 0.08 * cos(4 * PI * i / (lp_len - 1));
		float lp_temp = Div(lp_len, omega, i);
		lp_core[i] = lp_temp * window;
	}
}

inline float Div(int lp_len, float omega, int i) {
	if (i == (lp_len - 1) / 2) {
		return omega / PI;
	}
	else
	{
		return sin(omega * (i - (lp_len - 1) / 2)) / (PI * (i - (lp_len - 1) / 2));
	}
}

/*Lab6 - 时域卷积低通滤波*/
//rx_signal:输入信号
//lp_out:滤波输出
//output_len:输出长度
//core_lp:LPF系数数组首地址
//lp_len:滤波器冲激响应长度
// 
void LowPassPadding(fftwf_complex* rx_signal, fftwf_complex* lp_out, int output_len, float* core_lp, int lp_len) {
	// 低通滤波器
	for (int i = 0; i < output_len; i++)
	{
		float re = 0;
		float im = 0;
		for (int j = 0; j < lp_len; j++)
		{
			re += core_lp[j] * rx_signal[i + lp_len - 1 - j][0];
			im += core_lp[j] * rx_signal[i + lp_len - 1 - j][1];
		}

		lp_out[i][0] = re;
		lp_out[i][1] = im;
	}
}

/*Lab7 - 基于FFT低通滤波*/
//rx_signal:输入信号
//lp_out:滤波输出
//fft_coe:滤波器频域响应
//fft_buf:长度为num_fft的中间变量
//fft_plan:对num_fft点信号进行FFT
//ifft_plan:对频域相乘的结果进行IFFT
//output_len:输出长度
//num_fft:块卷积分段长度
//lp_len:滤波器冲激响应长度
// 
void LowPassPaddingWithFFT(fftwf_complex* rx_signal, fftwf_complex* lp_out, 
	fftwf_complex* fft_coe,fftwf_complex* fft_buf, 
	fftwf_plan fft_plan, fftwf_plan ifft_plan, 
	int output_len, int num_fft,int lp_len) {
	
	int num_block_output = num_fft - lp_len + 1;
	int iter_num = output_len / num_block_output + 1;

	// mid block
	for (int i = 0; i < iter_num - 1; i++) {
		int start_idx = i * num_block_output;
		for (int j = 0; j < num_fft; j++) {
			fft_buf[j][0] = rx_signal[start_idx][0];
			fft_buf[j][1] = rx_signal[start_idx++][1];
		}
		// fftwf_execute(fft_plan);
		fftwf_execute_dft(fft_plan, fft_buf, fft_buf);
		for (int i = 0; i < num_fft; i++)
		{
			float buf_re = fft_buf[i][0];
			float buf_im = fft_buf[i][1];
			fft_buf[i][0] = fft_coe[i][0] * buf_re - fft_coe[i][1] * buf_im;
			fft_buf[i][1] = fft_coe[i][0] * buf_im + fft_coe[i][1] * buf_re;
		}
		// fftwf_execute(ifft_plan);
		fftwf_execute_dft(ifft_plan, fft_buf, fft_buf);
		memcpy(lp_out + i * num_block_output, fft_buf, num_block_output * sizeof(fftwf_complex));
	}

	//last block
	int start_idx = (iter_num - 1) * num_block_output;
	int num_remain = output_len - start_idx;
	memset(fft_buf, 0, sizeof(fftwf_complex) * num_fft);
	//+ LP_LEN - 1
	for (int i = 0; i < num_remain + LP_LEN - 1; i++) {
		fft_buf[i][0] = rx_signal[start_idx][0];
		fft_buf[i][1] = rx_signal[start_idx++][1];
	}
	fftwf_execute_dft(fft_plan, fft_buf, fft_buf);
	for (int i = 0; i < num_fft; i++)
	{
		float buf_re = fft_buf[i][0];
		float buf_im = fft_buf[i][1];
		fft_buf[i][0] = fft_coe[i][0] * buf_re - fft_coe[i][1] * buf_im;
		fft_buf[i][1] = fft_coe[i][0] * buf_im + fft_coe[i][1] * buf_re;
	}
	fftwf_execute_dft(ifft_plan, fft_buf, fft_buf);
	memcpy(lp_out + (iter_num - 1) * num_block_output, fft_buf, num_remain * sizeof(fftwf_complex));

}
