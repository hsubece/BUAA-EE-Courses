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
//void Smooth(float* input, float* output, int length, int w_smooth) {
//	int half = w_smooth / 2;
//	int subw;
//	for (int i = 0; i < length; i++)
//	{
//		output[i] = 0.f;//初始化
//		if (i < half)
//		{
//			subw = 2 * i + 1;//以点i为中心局部平均
//			for (int j = 0; j < subw; j++)
//			{
//				output[i] = output[i] + input[j];
//			}
//			output[i] = output[i] / subw;
//		}
//		else if (i < length - half)
//		{
//			for (int j = i - half; j < i + half; j++)
//			{
//				output[i] = output[i] + input[j];
//			}
//			output[i] = output[i] / w_smooth;
//		}
//		else
//		{
//			subw = 2 * (length - 1 - i) + 1;
//			for (int j = length - subw; j < length; j++)
//			{
//				output[i] = output[i] + input[j];
//			}
//			output[i] = output[i] / subw;
//		}
//	}
//}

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

void GetLpCoe(int lp_len, float* lp_core, float bw, float fs) {
	float omega = 2 * PI * bw / fs;
	for (int i = 0; i < lp_len; i++) {
		float window = 0.42 - 0.5 * cos(2 * PI * i / (lp_len - 1)) + 0.08 * cos(4 * PI * i / (lp_len - 1)); //时域窗函数，此处为Blackman窗
		float lp_temp = Div(lp_len, omega, i); // h_d[n]时域结果（已经右移M/2）
		lp_core[i] = lp_temp * window; //得到时域滤波器系数，窗长为lp_len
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
//rx_signal:输入信号x[n]
//lp_out:滤波输出y[n]
//fft_coe:滤波器频域响应H[n]
//fft_buf:长度为num_fft的中间变量
//fft_plan:对num_fft点信号进行FFT
//ifft_plan:对频域相乘的结果进行IFFT
//output_len:输出长度 y[n]之长
//num_fft:块卷积分段长度 L
//lp_len:滤波器冲激响应长度 h[n]之长P
// 
void LowPassPaddingWithFFT(fftwf_complex* rx_signal, fftwf_complex* lp_out,
	fftwf_complex* fft_coe, fftwf_complex* fft_buf,
	fftwf_plan fft_plan, fftwf_plan ifft_plan,
	int output_len, int num_fft, int lp_len) {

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
			fft_buf[i][0] = fft_coe[i][0] * buf_re - fft_coe[i][1] * buf_im; // 虚数相乘的交叉过程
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


/*Lab8 - 获取采样时刻表和重构滤波器系数表*/
//weight:重构滤波器系数表
//resample_len:新采样率数据长度
//t:旧采样时刻表
//rho:采样率转换因子
//
//void GetResampleWeights(float* weight, int resample_len, int* t, float rho){}
void GetResampleWeights(float* weight, int resample_len, int* t_list, float rho) {
	float omega_c, vx;
	omega_c = PI;
	for (int i = 0; i < resample_len; i++) { // i即为指导书中的m
		float re = 0;
		float im = 0;
		float tc = i * rho; // tc即为指导书中的mr
		int t = roundf(tc); // t即为指导书中的[mr]

		t_list[i] = t; // 将[mr]存入旧采样时刻表

		/*=============================直接截短==============================*/
		//for (int j = t - PADDING_RESAMPLE_LEN; j < t; j++) {
		//	vx = tc - j;
		//	weight[j - (t - PADDING_RESAMPLE_LEN)] = sinf(omega_c * vx) / (PI * vx);
		//}
		//// 中间一个点单独考虑，因为这个点对应的vx可能等于0
		//vx = tc - t;
		//if (fabsf(vx) < TINY)
		//	weight[PADDING_RESAMPLE_LEN] = 1.f;
		//else
		//	weight[PADDING_RESAMPLE_LEN] = sinf(omega_c * vx) / (PI * vx);
		//for (int j = t + 1; j <= t + PADDING_RESAMPLE_LEN; j++) {
		//	vx = tc - j;
		//	weight[j - (t - PADDING_RESAMPLE_LEN)] = sinf(omega_c * vx) / (PI * vx);
		//}

		/*===========================加窗抑制旁瓣============================*/
		float n = 0;
		float window = 0;
		for (int j = t - PADDING_RESAMPLE_LEN; j < t; j++) { // j即为指导书中的n,从[mr]-L一直取到[mr]+L，PADDING_RESAMPLE_LEN即为L
			vx = tc - j; // vx即为指导书中的mr-n,用于代入sin(pi*n)/(pi*n)计算理想低通滤波器单位脉冲响应，取值范围[-L,L]
			n = vx + PADDING_RESAMPLE_LEN; // n即为指导书中的mr-n+L，用于计算窗函数各点值，+L是为了确保n的取值范围为[0,2L]
			window = 0.42 - 0.5 * cos(2 * PI * n / (RESAMPLE_LEN - 1)) + 0.08 * cos(4 * PI * n / (RESAMPLE_LEN - 1));
			weight[j - (t - PADDING_RESAMPLE_LEN)] = window * sinf(omega_c * vx) / (PI * vx); // weight的下标[0,L-1]
		}
		// 中间一个点单独考虑，因为这个点对应的vx可能等于0
		vx = tc - t;
		n = vx + PADDING_RESAMPLE_LEN;
		window = 0.42 - 0.5 * cos(2 * PI * n / (RESAMPLE_LEN - 1)) + 0.08 * cos(4 * PI * n / (RESAMPLE_LEN - 1));
		if (fabsf(vx) < TINY)
			weight[PADDING_RESAMPLE_LEN] = window * 1.f;
		else
			weight[PADDING_RESAMPLE_LEN] = window * sinf(omega_c * vx) / (PI * vx); // weight的下标L
		// 处理后半部分
		for (int j = t + 1; j <= t + PADDING_RESAMPLE_LEN; j++) {
			vx = tc - j;
			n = vx + PADDING_RESAMPLE_LEN;
			window = 0.42 - 0.5 * cos(2 * PI * n / (RESAMPLE_LEN - 1)) + 0.08 * cos(4 * PI * n / (RESAMPLE_LEN - 1));
			weight[PADDING_RESAMPLE_LEN + j - t] = window * sinf(omega_c * vx) / (PI * vx);
		}

		weight += RESAMPLE_LEN; // 已计算出第i点的重构滤波器的21（2L+1）个点数，weight的地址往后移21（RESAMPLE_LEN）点
	}
}

/*Lab8 - 利用两系数表进行重采样*/
//rx_signal:旧采样率数据
//resample_output:新采样率数据
//output_len:新采样率数据长度
//weight:重构滤波器系数表
//t_list:旧采样时刻表
// 
void ResamplePaddingWithWeights(fftwf_complex* rx_signal, fftwf_complex* resample_output, int output_len, float* weight, int* t_list) {
	for (int i = 0; i < output_len; i++) {
		float re = 0;
		float im = 0;
		float temp = 0;
		int t = t_list[i];

		if (i == output_len - 1)
		{
			temp += 1;
		}

		// 处理前半部分
		for (int j = t - PADDING_RESAMPLE_LEN; j < t; j++) { // j即为指导书中的n,从[mr]-L一直取到[mr]+L，PADDING_RESAMPLE_LEN即为L

			re += weight[j - (t - PADDING_RESAMPLE_LEN)] * rx_signal[j + PADDING_RESAMPLE_LEN][0]; // rx_signal下标
			im += weight[j - (t - PADDING_RESAMPLE_LEN)] * rx_signal[j + PADDING_RESAMPLE_LEN][1];
		}

		// 中间一个点单独考虑，因为这个点对应的vx可能等于0
		re += weight[PADDING_RESAMPLE_LEN] * rx_signal[t + PADDING_RESAMPLE_LEN][0];
		im += weight[PADDING_RESAMPLE_LEN] * rx_signal[t + PADDING_RESAMPLE_LEN][1];

		// 处理后半部分
		for (int j = t + 1; j <= t + PADDING_RESAMPLE_LEN; j++) {

			re += weight[j - t + PADDING_RESAMPLE_LEN] * rx_signal[j + PADDING_RESAMPLE_LEN][0];
			im += weight[j - t + PADDING_RESAMPLE_LEN] * rx_signal[j + PADDING_RESAMPLE_LEN][1];
		}
		weight += RESAMPLE_LEN;
		resample_output[i][0] = re;
		resample_output[i][1] = im;
	}
}

/*Lab9 - 实数线性卷积,重叠保留,用作音频低通滤波*/
//input:输入信号
//core:滤波器系数
//output:输出信号
//core_len:滤波器长度
//length:信号长度
//通过一个外部remain数组实现连续的重叠保留，要求core_len<500
// 
void LinearConv(float* input, float* core, float* output, int core_len, int length) {
	int idx = 0;
	for (int i = 0; i < length; i++)
	{
		output[i] = 0.f;//初始化
		for (int j = 0; j < core_len; j++)
		{
			if (i < j) {
				output[i] += core[j] * remain[j - i];
			}
			else {
				output[i] += core[j] * input[i - j];
			}
		}
	}
	for (int i = 0; i < core_len; i++) {
		remain[i] = input[length - core_len + i];
	}
}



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

void get_spread_spec(fftwf_complex* rx_signal, fftwf_complex* fft_signal, fftwf_plan spec_update_plan, int fft_len, float fs, float resolution2, SpectrumData* specfig,
	float* spread_spec_s, int n_spread, int move_param, int cnt_spread) {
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
	for (int i = 0; i < N2; i++) {
		if (spec_s[i] > 100 && i > 100) {
			spread_spec_s[(((move_param + (n_spread - 1) / 2) + n_spread - 1) % n_spread) * N2 + i] = (spec_s[i - 1] + spec_s[i - 2] + spec_s[i - 3]) / 3;
		}
		else {
			spread_spec_s[(((move_param + (n_spread - 1) / 2) + n_spread - 1) % n_spread) * N2 + i] = spec_s[i];
		}
	}

	if (cnt_spread % n_spread == 0) {
		float filter_temp = 0;

		for (int k = 1; k < 5; k++) {
			for (int m = -2; m < 3; m++) {
				filter_temp = 0;
				for (int n = 1; n < 6; n++) {
					filter_temp += spread_spec_s[0 + k * N2 + m - n];
				}
				spread_spec_s[0 + k * N2 + m] = filter_temp / 5;
			}
		} //总频谱衔接处的简易滤波，提升显示效果

		for (int i = 0; i < N2 * n_spread; i++) {
			fft_signal[i][0] = spread_spec_s[i];
		}

		specfig->N2 = N2 * n_spread;//频谱点数
		specfig->fs = fs;//采样率
		specfig->resolution2 = resolution2;//分辨率
		specfig->_spec_dat.allocate(N2 * n_spread);//申请内存
		specfig->_spec_dat.data_cpy(spread_spec_s, N2 * n_spread);//拷贝数据
	}

	free(spec);//释放内存
	free(spec_s);
	free(spec_downs);
}
 


void Stero_Process(float* real_signal, float* Stero_out, int Inputnum, int Audio_Dtimes, float* core) {

	double Audio_fs = 250e3;
	double LPF_bw = 5e3;
	double f1 = 19e3;
	double cor_time = 10 * 1e-3; // 相关时间（意为：1ms）
	int LP_LEN_STERO = 255;


	//获取blackman LPF Core
	float* lp_core_blackman = (float*)malloc(LP_LEN_STERO * sizeof(float));
	GetLpCoe(LP_LEN_STERO, lp_core_blackman, LPF_bw, Audio_fs); // blackman LPF带宽5k, 采样率250e3

	//低通滤波获取基带的和信号
	float* FMrx_sum_signal = (float*)malloc(Inputnum * sizeof(float));
	LowPassFilter(real_signal, FMrx_sum_signal, lp_core_blackman, Inputnum, LP_LEN_STERO);
	//Smooth(real_signal, FMrx_sum_signal, Inputnum, 20);

	//250k信号与本地19k复信号做相关
	int length_theta = (Inputnum / Audio_fs) * (1 / cor_time); // 默认相邻相位的跳跃间隔为相关时间cor_time
	int cor_num = Audio_fs * cor_time; //相关点数
	float omega = 2 * PI * f1 / Audio_fs;
	fftwf_complex* cor_result = (fftwf_complex*)malloc(length_theta * sizeof(fftwf_complex));

	for (int i = 0; i < length_theta; i++) {

		cor_result[0][i] = 0.f; //初始化
		cor_result[1][i] = 0.f; 

		for (int j = 0; j < cor_num; j++) {
			cor_result[0][i] += real_signal[i * cor_num + j] * cosf(omega * j);
			cor_result[1][i] += real_signal[i * cor_num + j] * -sinf(omega * j);
		}
	}

	//提取导频相位（已实现相位乘2，并加 PI/2）
	float* theta_phase = (float*)malloc(length_theta * sizeof(float));
	Phase_Extract(cor_result, theta_phase, length_theta);

	//解调差信号,并低通滤波
	float* FMrx_38down = (float*)malloc(Inputnum * sizeof(float));
	float temp_theta = 0.f;

	for (int i = 0; i < Inputnum; i++) {
		float omega_down = 2 * PI * 2 * f1 / Audio_fs;
		temp_theta = omega_down * i + theta_phase[i / cor_num];
		FMrx_38down[i] = real_signal[i] * -sinf(temp_theta) * 2; //幅度乘2
	}

	float* FMrx_diff_signal = (float*)malloc(Inputnum * sizeof(float));
	LowPassFilter(FMrx_38down, FMrx_diff_signal, lp_core_blackman, Inputnum, LP_LEN_STERO);
	//Smooth(FMrx_38down, FMrx_diff_signal, Inputnum, 20);

	//获取左右声道信号
	float* FMrx_left = (float*)malloc(Inputnum * sizeof(float));
	float* FMrx_right = (float*)malloc(Inputnum * sizeof(float));
	for (int i = 0; i < Inputnum; i++) {
		FMrx_left[i] = FMrx_sum_signal[i] + FMrx_diff_signal[i];
		FMrx_right[i] = FMrx_sum_signal[i] - FMrx_diff_signal[i];
	}

	//音频降采样

	int Steronum = Inputnum / Audio_Dtimes; //降采样后信号点数
	float* rx_fm_left = (float*)malloc(Steronum * sizeof(float));
	float* rx_fm_right = (float*)malloc(Steronum * sizeof(float));
	for (int i = 0; i < Steronum; i++) {
		rx_fm_left[i] = FMrx_left[i * Audio_Dtimes];
		rx_fm_right[i] = FMrx_right[i * Audio_Dtimes];
	}


	//合成双声道音频数据
	for (int i = 0; i < Steronum; i++) {
		Stero_out[i * 2] = rx_fm_left[i];
		Stero_out[i * 2 + 1] = rx_fm_right[i];
	}

}


void LowPassFilter(float* input, float* output, float* core_lp, int Inputnum, int lp_len) {
	int half = lp_len / 2;
	int subw;
	for (int i = 0; i < Inputnum; i++)
	{
		output[i] = 0.f;//初始化
		if (i < half)
		{
			subw = 2 * i + 1;//以点i为中心局部平均
			for (int j = 0; j < subw; j++)
			{
				output[i] += core_lp[lp_len / 2 - subw / 2 + j] * input[j];
			}
		}
		else if (i < Inputnum - half)
		{
			for (int j = i - half; j < i + half; j++)
			{
				output[i] += core_lp[j - i + half] * input[j];
			}
		}
		else
		{
			subw = 2 * (Inputnum - 1 - i) + 1;
			for (int j = Inputnum - subw; j < Inputnum; j++)
			{
				output[i] += core_lp[lp_len / 2 - subw / 2 + j - (Inputnum - subw)] * input[j];
			}
		}
	}
}

void Phase_Extract(fftwf_complex* Input_signal, float* Output_phase, int length) {

	Output_phase[0] = 2 * atan2f(Input_signal[1][0], Input_signal[0][0]) + PI / 2;
	float temp_phase = Output_phase[0];
	for (int i = 1; i < length; i++) {

		temp_phase += 2 * atan2((Input_signal[0][i - 1] * Input_signal[1][i] - Input_signal[0][i] * Input_signal[1][i - 1]),
			(Input_signal[0][i - 1] * Input_signal[0][i] + Input_signal[1][i] * Input_signal[1][i - 1])); // 在此实现相位乘2倍
		Output_phase[i] = temp_phase;
	}

}

