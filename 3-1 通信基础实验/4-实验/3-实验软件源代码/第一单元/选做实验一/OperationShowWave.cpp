#pragma execution_character_set("utf-8")

#include "OperationShowWave.h"
#include "Figure\DisplayData.h"
#include "Decode\Decode.h"

#define MIN(a,b) (((a)<(b))?(a):(b))
#define MAX(a,b) (((a)>(b))?(a):(b))

//extern DisplayDataCollection* displayDataCollection;
//extern float* demod_bits;

int spread_frequency_flag = 1; //选做实验一 是否进行频谱分析范围扩展的标志位
int n_spread = 5; //选做实验一 频谱扩展倍数

int OperationShowWave::setup() {
	globalParams->signal_vanishes = false;
	fs = globalParams->fs;
	fft_len = fs * globalParams->analyze_time;
	wave_num = 20000; //ori: 20000

#if PROCESS_MODE == 0
	globalParams->Itimes = 3;
	globalParams->Dtimes = 2;
	Itimes = globalParams->Itimes;
	Dtimes = globalParams->Dtimes;
	fs_new = (float)Itimes / Dtimes * fs;
#elif PROCESS_MODE == 1
	globalParams->fs_new = 10e6 * sqrt(2); //ori: 10e6 * sqrt(2) 10e6表示10×10^6, 1e6 * 3.2
	fs_new = globalParams->fs_new;
#else
	Itimes = globalParams->Itimes;
	Dtimes = globalParams->Dtimes;
	fs_new = (float)Itimes / Dtimes * fs;
#endif
	
	displayDataCollection->LPwaveformData->Fs = fs;
	displayDataCollection->LPwaveformData->Nw = wave_num;
	displayDataCollection->LPwaveformData->chart()->axisX()->setRange(0, (double)(displayDataCollection->LPwaveformData->Nw - 1) * 1000.0 / fs);
	displayDataCollection->LPspectrumData->x_min = -fs / 2 / 1e6;
	displayDataCollection->LPspectrumData->chart()->axisX()->setRange(-fs / 2 / 1e6, fs / 2 / 1e6);

	displayDataCollection->waveformData->Fs = fs_new;
	displayDataCollection->waveformData->Nw = wave_num;
	displayDataCollection->waveformData->chart()->axisX()->setRange(0, (double)(displayDataCollection->waveformData->Nw - 1) * 1000.0 / fs_new);
	displayDataCollection->spectrumData->x_min = -fs_new / 2 / 1e6;
	displayDataCollection->spectrumData->chart()->axisX()->setRange(-fs_new / 2 / 1e6, fs_new / 2 / 1e6);	

	
#if PROCESS_MODE == 0
	//有理数倍重采样
	RXnum = fft_len + LP_LEN + ID_LP_LEN - 2;
	LPnum = fft_len + ID_LP_LEN - 1;
	Inum = Itimes * (fft_len + ID_LP_LEN - 1);
	ILPnum = Itimes * fft_len;
	IDnum = ((double)Itimes / Dtimes) * fft_len;
#elif PROCESS_MODE == 1
	//任意倍重采样
	rho = fs / fs_new;
	RXnum = fft_len + LP_LEN + RESAMPLE_LEN - 2;
	LPnum = fft_len + RESAMPLE_LEN - 1;
	Inum = 1 * LPnum;//只用于初始化rx_real等变量
	RSnum = fs_new * globalParams->analyze_time;
#else
	//FM解调
	RXnum = fft_len + LP_LEN - 1;
	LPnum = fft_len;
	Inum = 1 * LPnum;//只用于初始化rx_real等变量
	IDnum = ((double)Itimes / Dtimes) * fft_len;
	FMtimes = globalParams->audio_Dtimes;
	FMnum = IDnum / FMtimes;
	globalParams->write_ptr = FIFO_LEN / 2 * FMnum * sizeof(float);
	displayDataCollection->waveformData->Fs = fs_new / FMtimes;
	displayDataCollection->waveformData->Nw = FMnum < 11e3 ? FMnum : 5000;
	displayDataCollection->waveformData->chart()->axisX()->setRange(0, (double)(displayDataCollection->waveformData->Nw - 1) * 1000.0 / (fs_new / FMtimes));
#endif
	//低通滤波器
	core_lp = globalParams->core_lp;
	bw = globalParams->settingItemCollection.LPF_bw * 1e3;
	GetLpCoe(LP_LEN, core_lp, bw, fs);
	return ERR_OK;
}

int OperationShowWave::allocate_mem() {
	//实部/虚部/模值暂存用
	rx_real = (float*)malloc(Inum * sizeof(float));
	rx_imag = (float*)malloc(Inum * sizeof(float));
	rx_abs = (float*)malloc(Inum * sizeof(float));
	rx_tmp = (float*)malloc(Inum * sizeof(float));
	//初始接收数据
	rx_signal = fftwf_alloc_complex(RXnum);
	//LPF滤除带外干扰
	rx_signal_lp = fftwf_alloc_complex(LPnum);
	//LP后频谱
	//wave_num = fs * 2e-4;//or LPnum
	rx_wave = fftwf_alloc_complex(wave_num);
	rx_fft = fftwf_alloc_complex(wave_num);
	rx_fft_plan = fftwf_plan_dft_1d(wave_num, rx_wave, rx_fft, FFTW_FORWARD, FFTW_ESTIMATE);
	//基于FFT滤波
	fft_buf_unused = fftwf_alloc_complex(NUM_FFT_LP);
	fft_plan = fftwf_plan_dft_1d(NUM_FFT_LP, fft_buf_unused, fft_buf_unused, FFTW_FORWARD, FFTW_MEASURE);
	ifft_plan = fftwf_plan_dft_1d(NUM_FFT_LP, fft_buf_unused, fft_buf_unused, FFTW_BACKWARD, FFTW_MEASURE);
	//初始LPF时频域变换
	fft_buf = fftwf_alloc_complex(num_fft_lp);
	fft_coe = fftwf_alloc_complex(num_fft_lp);
	memset(fft_buf, 0, sizeof(fftwf_complex) * num_fft_lp);
	for (int i = 0; i < LP_LEN; i++) {
		// circshift 1
		int idx = (i + num_fft_lp - LP_LEN + 1) % num_fft_lp;
		fft_buf[idx][0] = core_lp[i];
	}
	fftwf_execute_dft(fft_plan, fft_buf, fft_buf);
	memcpy(fft_coe, fft_buf, sizeof(fftwf_complex) * num_fft_lp);
	for (int i = 0; i < num_fft_lp; i++) {
		fft_coe[i][0] /= num_fft_lp;
		fft_coe[i][1] /= num_fft_lp;
	}
	//初始LPF冲激响应和频谱
	displayDataCollection->filterImpulseData->Nw = LP_LEN;
	displayDataCollection->filterImpulseData->chart()->axisX()->setRange(0, LP_LEN);

	displayDataCollection->filterImpulseData->impulse = core_lp;
	displayDataCollection->filterImpulseData->plot_figure();
	for (int i = 0; i < NUM_FFT_LP; i++) {
		fft_buf_unused[i][0] = (i < LP_LEN ? globalParams->core_lp[i] : 0);
		fft_buf_unused[i][1] = 0;
	}
	fftwf_execute(fft_plan);
	displayDataCollection->filterSpecData->N2 = NUM_FFT_LP;
	displayDataCollection->filterSpecData->fs = fs;
	displayDataCollection->filterSpecData->resolution2 = fs / (NUM_FFT_LP);
	displayDataCollection->filterSpecData->lpf = fft_buf_unused;
	displayDataCollection->filterSpecData->plot_figure();
	globalParams->update_lpf = false;
#if PROCESS_MODE == 0
	//整数倍插值抽取
	Irx = fftwf_alloc_complex(Inum);
	Irx_lp = fftwf_alloc_complex(ILPnum);
	IDrx = fftwf_alloc_complex(IDnum);
	//ID后频谱
	fft_signal = fftwf_alloc_complex(IDnum);
	spec_update_plan = fftwf_plan_dft_1d(IDnum, IDrx, fft_signal, FFTW_FORWARD, FFTW_ESTIMATE);
	//重采样LPF系数生成及时频域变换
	core_rs = (float*)malloc(ID_LP_LEN * sizeof(float));
	GetLpCoe(ID_LP_LEN, core_rs, fs / 2 / MAX(Itimes, Dtimes), fs); //ori
	//GetLpCoe(ID_LP_LEN, core_rs, fs / 2 , fs); // 通过修改LP单边带宽为fs/2来实现插值和抽取之间的全通
	//重采样LPF时频域变换
	fft_buf_rs = fftwf_alloc_complex(num_fft_lp);
	fft_coe_rs = fftwf_alloc_complex(num_fft_lp);
	memset(fft_buf_rs, 0, sizeof(fftwf_complex) * num_fft_lp);
	for (int i = 0; i < ID_LP_LEN; i++) {
		// circshift 1                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
		int idx = (i + num_fft_lp - ID_LP_LEN + 1) % num_fft_lp;
		fft_buf_rs[idx][0] = core_rs[i];
	}
	fftwf_execute_dft(fft_plan, fft_buf_rs, fft_buf_rs);
	memcpy(fft_coe_rs, fft_buf_rs, sizeof(fftwf_complex) * num_fft_lp);
	for (int i = 0; i < num_fft_lp; i++) {
		fft_coe_rs[i][0] /= num_fft_lp / Itimes;//I倍增益
		fft_coe_rs[i][1] /= num_fft_lp / Itimes;
	}
#elif PROCESS_MODE == 1
	//任意倍采样率转换
	resample_weights = (float*)malloc(RSnum * RESAMPLE_LEN * sizeof(float)); //RSnum即P'=T/Ts', resample_weights数据规模为P'×21（新采样点数×LP长度2L+1）
	memset(resample_weights, 0, RSnum * RESAMPLE_LEN * sizeof(float));
	resample_t = (int*)malloc(RSnum * sizeof(int)); //resample_t: 共P'个采样时刻需要保存
	GetResampleWeights(resample_weights, RSnum, resample_t, rho);//内部使用的是commom中的RESAMPLE_LEN
	rs_signal = fftwf_alloc_complex(RSnum);
#else
	//整数倍插值抽取
	IDrx = fftwf_alloc_complex(IDnum);
	//ID后频谱
	fft_signal = fftwf_alloc_complex(IDnum);
	spec_update_plan = fftwf_plan_dft_1d(IDnum, IDrx, fft_signal, FFTW_FORWARD, FFTW_ESTIMATE);
	//FM解调
	FMrx = fftwf_alloc_complex(IDnum);
	rx_fm = (float*)malloc(Inum * sizeof(float));
	memset(FMrx, 0, sizeof(fftwf_complex) * IDnum);
	//用于对音频信号做低通
	core_rs = (float*)malloc(ID_LP_LEN * sizeof(float));
	GetLpCoe(ID_LP_LEN, core_rs, 16e3, fs_new);//for FM
#endif
	return ERR_OK;
}
//TODO UPDATE
void OperationShowWave::release_mem() {
	if (rx_signal) {
		fftwf_free(rx_signal);
		rx_signal = NULL;
	}
	if (rx_signal_lp) {
		fftwf_free(rx_signal_lp);
		rx_signal_lp = NULL;
	}
	if (fft_signal) {
		fftwf_free(fft_signal);
		fft_signal = NULL;
	}
	if (spec_update_plan) {
		fftwf_destroy_plan(spec_update_plan);
		spec_update_plan = NULL;
	}
	if (fft_plan) {
		fftwf_destroy_plan(fft_plan);
		fft_plan = NULL;
	}
	if (ifft_plan) {
		fftwf_destroy_plan(ifft_plan);
		ifft_plan = NULL;
	}
	if (fft_buf_unused) {
		fftwf_free(fft_buf_unused);
		fft_buf_unused = NULL;
	}
	free(rx_real);
	free(rx_imag);
	free(rx_abs);
	free(spec);
	rx_real = NULL;
	rx_imag = NULL;
	rx_abs = NULL;
	spec = NULL;
}

int OperationShowWave::start_operation() {
	flag_running = true;
	char* data_buffer = globalParams->data_buffer;
	int buf_idx = 1;
	int i = 0;
	int block_count = -1;
	float block_time = globalParams->analyze_time;
	LARGE_INTEGER ntime;
	LARGE_INTEGER begintime;
	LARGE_INTEGER endtime;
	LARGE_INTEGER process_begin;
	LARGE_INTEGER process_end;
	double time = 0;
	QueryPerformanceFrequency(&ntime);
	float tmp_re = 0;
	float tmp_im = 0;
	//FM write_ptr暂时放在FIFO中间
	globalParams->write_ptr = FMnum * sizeof(float) * FIFO_LEN / 2;


	//以下变量与语句仅在选做实验一：扩展频谱分析范围中使用
	int cnt_spread = 0;
	int move_param = 0;
	uint64_t freq_hz = globalParams->settingItemCollection.RF_freq * 1e6;
	int N2 = wave_num / 8; //降采样后的数据长度
	float* spread_spec_s = (float*)malloc(N2 * n_spread * sizeof(float));
	displayDataCollection->DCspectrumData->x_min = (double)(freq_hz - n_spread * fs / 2) / 1e6;
	displayDataCollection->DCspectrumData->x_max = (double)(freq_hz + n_spread * fs / 2) / 1e6;
	displayDataCollection->DCspectrumData->chart()->axisX()->setRange(displayDataCollection->DCspectrumData->x_min, displayDataCollection->DCspectrumData->x_max);
	globalParams->rf_freq_changed = true;
	//以上变量与语句仅在选做实验一：扩展频谱分析范围中使用


	FILE* fp;
	fp = fopen("audio_test8.bin", "ab");

	while (!globalParams->signal_vanishes) {

		float re_tmp;
		float im_tmp;
		block_count++;

		if (spread_frequency_flag == 1) {
			//计算搬移参量move_param
			move_param = (cnt_spread - 0) % n_spread - (n_spread - 1) / 2; // 第一个减1代表滞后错开一段
			//改变采样频点
			hackrf_set_freq(globalParams->RX_device, freq_hz + fs * move_param);
			cnt_spread++;
		}

		if (buf_idx) {
			while (globalParams->bufferA_state != IS_FULL) {
				msleep(10);
				//printf("waiting...\n");
				if (globalParams->flag_stop)
					break;
			}
			if (globalParams->flag_stop)
				break;
			globalParams->bufferA_state = IS_READING;
			//利用剩余数据做padding
			memcpy(rx_signal, rx_signal + fft_len, (RXnum - fft_len) * sizeof(fftwf_complex));
			//buffer_A
			for (i = 0; i < fft_len; i++) {
				rx_signal[i + (RXnum - fft_len)][0] = (float)*(data_buffer + 2 * i);
				rx_signal[i + (RXnum - fft_len)][1] = (float)*(data_buffer + 2 * i + 1);
			}
			globalParams->bufferA_state = IS_EMPTY;
		}
		else {
			while (globalParams->bufferB_state != IS_FULL) {
				msleep(10);
				//printf("waiting...\n");
				if (globalParams->flag_stop)
					break;
			}
			if (globalParams->flag_stop)
				break;
			globalParams->bufferB_state = IS_READING;
			//利用剩余数据做padding
			memcpy(rx_signal, rx_signal + fft_len, (RXnum - fft_len) * sizeof(fftwf_complex));
			//buffer_B
			for (i = 0; i < fft_len; i++) {
				rx_signal[i + (RXnum - fft_len)][0] = (float)*(data_buffer + 2 * (fft_len + i));
				rx_signal[i + (RXnum - fft_len)][1] = (float)*(data_buffer + 2 * (fft_len + i) + 1);
			}

			globalParams->bufferB_state = IS_EMPTY;
		}
		buf_idx = 1 - buf_idx;
		printf("===============[block:%d]===============\n", block_count);
		QueryPerformanceCounter(&process_begin);
		/*=========================滤波前信号频谱==========================*/
		for (int i = 0; i < wave_num; i++) {
			rx_wave[i][0] = rx_signal[i + wave_num][0];
			rx_wave[i][1] = rx_signal[i + wave_num][1];
		}
		// 滤波前信号频谱
		if (spread_frequency_flag == 1) {
			get_spread_spec(rx_wave, rx_fft, rx_fft_plan, wave_num, fs, fs / (wave_num / 8), displayDataCollection->DCspectrumData, spread_spec_s, n_spread, move_param, cnt_spread);
			if (cnt_spread % n_spread == 0) {
				OperationShowWave::wf_process_spread(rx_fft, wave_num / 8 * n_spread, FRAME_LEN);
			}
		}
		else
		{
			get_spec(rx_wave, rx_fft, rx_fft_plan, wave_num, fs, fs / (wave_num / 8), displayDataCollection->DCspectrumData); //分析原始信号频谱
			//瀑布图,可调显示频率范围
			wf_process(rx_fft, wave_num * WF_FREQ / 125, FRAME_LEN);
		}
		/*=============================下变频==============================*/
		DownConverts(rx_signal, RXnum, 2 * M_PI * globalParams->fc / fs, RXnum - fft_len); //下变频值fc,由UI中的下变频项确定
		/*============================频域低通=============================*/
		QueryPerformanceCounter(&begintime);
		LowPassPaddingWithFFT(rx_signal, rx_signal_lp, fft_coe, fft_buf, fft_plan, ifft_plan, LPnum, num_fft_lp, LP_LEN);
		QueryPerformanceCounter(&endtime);
		time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
		printf("[%.3f ms]:LPFwithFFT\n", time);
		/*============================时域低通=============================*/
		//QueryPerformanceCounter(&begintime);
		//LowPassPadding(rx_signal, rx_signal_lp, LPnum, core_lp, LP_LEN);
		//QueryPerformanceCounter(&endtime);
		//time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
		//printf("LPF time is %f ms\n", time);
		/*============================绘制频谱=============================*/

		//fwrite(rx_signal_lp, sizeof(LPnum * sizeof(fftw_complex)), sizeof(rx_signal_lp), fp);
		//fclose(fp);

		QueryPerformanceCounter(&begintime);
		for (int i = 0; i < wave_num; i++) {
			rx_real[i] = rx_signal_lp[i][0];
			rx_imag[i] = rx_signal_lp[i][1];
			rx_wave[i][0] = rx_signal_lp[i][0]; 
			rx_wave[i][1] = rx_signal_lp[i][1];
		}
		// 滤波后信号波形
		displayDataCollection->LPwaveformData->_wave.allocate(wave_num);
		displayDataCollection->LPwaveformData->_wave.data_cpy(rx_real, wave_num);
		// 滤波后信号频谱
		get_spec(rx_wave, rx_fft, rx_fft_plan, wave_num, fs, fs / (wave_num / 8), displayDataCollection->LPspectrumData); //分析LP信号频谱
		QueryPerformanceCounter(&endtime);
		time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
		printf("[%.3f ms]:Spectrum painting\n", time);

		/*=======================更新LPF时频域响应=========================*/
		if (globalParams->update_lpf) {
			//滤波器时频域变换
			memset(fft_buf, 0, sizeof(fftwf_complex) * num_fft_lp);
			for (int i = 0; i < LP_LEN; i++) {
				// circshift 1
				int idx = (i + num_fft_lp - LP_LEN + 1) % num_fft_lp;
				fft_buf[idx][0] = core_lp[i];
			}
			fftwf_execute_dft(fft_plan, fft_buf, fft_buf);
			memcpy(fft_coe, fft_buf, sizeof(fftwf_complex) * num_fft_lp);
			for (int i = 0; i < num_fft_lp; i++) {
				fft_coe[i][0] /= num_fft_lp;
				fft_coe[i][1] /= num_fft_lp;
			}
			//画图
			displayDataCollection->filterImpulseData->impulse = core_lp;
			displayDataCollection->filterImpulseData->plot_figure();
			//padding with 0
			for (int i = 0; i < NUM_FFT_LP; i++) {
				fft_buf_unused[i][0] = (i < LP_LEN ? globalParams->core_lp[i] : 0);
				fft_buf_unused[i][1] = 0;
			}
			fftwf_execute(fft_plan);
			displayDataCollection->filterSpecData->N2 = NUM_FFT_LP;
			displayDataCollection->filterSpecData->fs = fs;
			displayDataCollection->filterSpecData->resolution2 = fs / (NUM_FFT_LP);
			displayDataCollection->filterSpecData->lpf = fft_buf_unused;
			displayDataCollection->filterSpecData->plot_figure();
			globalParams->update_lpf = false;
		}
#if   PROCESS_MODE == 0
		/*========================整数倍插值+抽取==========================*/
		QueryPerformanceCounter(&begintime);
		OperationShowWave::IDResample();
		QueryPerformanceCounter(&endtime);
		time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
		printf("[%.3f ms]:Interpolation and decimation\n", time);
		/*========================重采样信号频谱===========================*/
		for (int i = 0; i < wave_num; i++) {
			rx_wave[i][0] = IDrx[i][0];
			rx_wave[i][1] = IDrx[i][1];
			rx_real[i] = IDrx[i][0];
		}
		get_spec(rx_wave, rx_fft, rx_fft_plan, wave_num, fs_new, fs_new / (wave_num / 8), displayDataCollection->spectrumData);
		// IDrx显示在解调信号频谱一栏
		displayDataCollection->waveformData->_wave.allocate(wave_num);
		displayDataCollection->waveformData->_wave.data_cpy(rx_real, wave_num);

#elif PROCESS_MODE == 1
		/*==========================任意倍重采样============================*/
		QueryPerformanceCounter(&begintime);
		ResamplePaddingWithWeights(rx_signal_lp, rs_signal, RSnum, resample_weights, resample_t);
		QueryPerformanceCounter(&endtime);
		time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
		printf("[%.3f ms]:Resample\n", time);
		/*========================重采样信号频谱===========================*/
		for (int i = 0; i < wave_num; i++) {
			rx_wave[i][0] = rs_signal[i][0];
			rx_wave[i][1] = rs_signal[i][1];
			rx_real[i] = rs_signal[i][0];
		}
		get_spec(rx_wave, rx_fft, rx_fft_plan, wave_num, fs_new, fs_new / (wave_num / 8), displayDataCollection->spectrumData);
		displayDataCollection->waveformData->_wave.allocate(wave_num);
		displayDataCollection->waveformData->_wave.data_cpy(rx_real, wave_num);
#else
		/*============================FM解调===============================*/
		QueryPerformanceCounter(&begintime);
		OperationShowWave::Dec_demodFM();
		//平滑
		for (int i = 0; i < IDnum; i++)
			rx_abs[i] = FMrx[i][0];
		Smooth(rx_abs, rx_tmp, IDnum, 10); // 指导书中的 对m(n)的分母部分进行平滑。结果保存在rx_tmp中。
		for (int i = 0; i < IDnum; i++) {
			FMrx[i][0] = atan2f(FMrx[i][1], rx_tmp[i]);
		}
		QueryPerformanceCounter(&endtime);
		time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
		printf("[%.3f ms]:Demodulation and FM demod\n", time);
		/*=========================解调信号频谱============================*/
		QueryPerformanceCounter(&begintime);
		get_spec(FMrx, fft_signal, spec_update_plan, IDnum, fs_new, 250, displayDataCollection->spectrumData);
		for (i = 0; i < IDnum; i++) {
			rx_real[i] = FMrx[i][0];
			rx_imag[i] = FMrx[i][1];
		}

		fwrite(rx_real, sizeof(float), IDnum, fp);

		int stero_flag = 1;

		if (stero_flag == 1) {
			int Audio_Dtimes = 5; //立体声音频降采样倍数
			int Steronum = 2 * IDnum / Audio_Dtimes; //降采样并合并立体声音频后信号点数
			float* FMstero = (float*)malloc(Steronum * sizeof(float));
			Stero_Process(rx_real, FMstero, IDnum, Audio_Dtimes, core_rs);
			memcpy(globalParams->audio_fifo + globalParams->write_ptr, FMstero, Steronum * sizeof(float));

			globalParams->write_ptr += Steronum * sizeof(float);
			globalParams->write_ptr %= FIFO_LEN * Steronum * sizeof(float);
			displayDataCollection->waveformData->_wave.allocate(Steronum);
			displayDataCollection->waveformData->_wave.data_cpy(rx_fm, Steronum);
			QueryPerformanceCounter(&endtime);
			time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
			printf("[%.3f ms]:Audio data decimation and transfer\n", time);
		}
		else {
			QueryPerformanceCounter(&endtime);
			time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
			printf("[%.3f ms]:Demodulated signal spectrum painting\n", time);
			/*============================平滑=================================*/
			//Smooth(rx_real, rx_fm, IDnum, 15);
			/*============================低通=================================*/
			QueryPerformanceCounter(&begintime);
			LinearConv(rx_real, core_rs, rx_fm, ID_LP_LEN, IDnum);//LPF
			QueryPerformanceCounter(&endtime);
			time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
			printf("[%.3f ms]:Demodulated signal LPF\n", time);
			/*===========================降采样================================*/
			QueryPerformanceCounter(&begintime);
			for (int i = 0; i < FMnum; i++) {//降采样
				rx_fm[i] = rx_fm[i * FMtimes];
			}
			memcpy(globalParams->audio_fifo+globalParams->write_ptr, rx_fm, FMnum * sizeof(float));

			globalParams->write_ptr += FMnum * sizeof(float);
			globalParams->write_ptr %= FIFO_LEN * FMnum * sizeof(float);
			displayDataCollection->waveformData->_wave.allocate(FMnum);
			displayDataCollection->waveformData->_wave.data_cpy(rx_fm, FMnum);
			QueryPerformanceCounter(&endtime);
			time = 1000 * (double)(endtime.QuadPart - begintime.QuadPart) / (double)ntime.QuadPart;
			printf("[%.3f ms]:Audio data decimation and transfer\n", time);
		}


#endif
		QueryPerformanceCounter(&process_end);
		time = 1000 * (double)(process_end.QuadPart - process_begin.QuadPart) / (double)ntime.QuadPart;
		printf("[%.3f ms]:Total process time\n", time);
		emit update_figures();
		while (globalParams->flag_pause) {
			Sleep(10);
			if (globalParams->flag_stop) {
				globalParams->signal_vanishes = true;
				break;
			}
		}
	}

	fclose(fp);

	flag_running = false;
	return ERR_OK;
}

/*=================================⬇⬇⬇Replaced by LIB⬇⬇⬇========================================*/

//整数倍插值+抽取
void OperationShowWave::IDResample() {
	//插值
	for (int i = 0; i < LPnum; i++) {
		Irx[i * Itimes][0] = rx_signal_lp[i][0];
		Irx[i * Itimes][1] = rx_signal_lp[i][1];
		for (int j = 1; j < Itimes; j++) {
			Irx[i * Itimes + j][0] = 0;
			Irx[i * Itimes + j][1] = 0;
		}
	}
	//频域LP
	LowPassPaddingWithFFT(Irx, Irx_lp, fft_coe_rs, fft_buf_rs, fft_plan, ifft_plan, ILPnum, num_fft_lp, ID_LP_LEN);
	//Irx_lp = Irx; // 若lab8 插值和抽取之间改成全通
	//抽取
	for (int i = 0; i < IDnum; i++) {
		IDrx[i][0] = Irx_lp[i * Dtimes][0];
		IDrx[i][1] = Irx_lp[i * Dtimes][1];
	}
}

//抽取+解调
void OperationShowWave::Dec_demodFM() {

	////先抽取再相关
	//for (int i = 0; i < IDnum; i++) {
	//	IDrx[i][0] = rx_signal_lp[i * Dtimes][0];
	//	IDrx[i][1] = rx_signal_lp[i * Dtimes][1];
	//	FMrx[i][0] = IDrx[i][0] * IDrx[i][0] + IDrx[i][1] * IDrx[i][1];//分母
	//	if (i >= 1) {
	//		FMrx[i][1] = IDrx[i - 1][0] * IDrx[i][1] - IDrx[i - 1][1] * IDrx[i][0];//分子
	//	}
	//}
	//FMrx[0][1] = FMrx[1][1];

	//计算Dtimes个点前后相关
	int HD = Dtimes / 2;
	for (int i = 0; i < IDnum; i++) {
		// 间隔HD个采样点做前后相关，然后在主程序中提取相关值的相位，相当于解调频
		FMrx[i][0] = 0.f;
		FMrx[i][1] = 0.f;
		for (int j = 0; j < HD; j++) {
			FMrx[i][0] += rx_signal_lp[i * Dtimes + j][0] * rx_signal_lp[i * Dtimes + HD + j][0] + 
						  rx_signal_lp[i * Dtimes + j][1] * rx_signal_lp[i * Dtimes + HD + j][1];
			FMrx[i][1] += rx_signal_lp[i * Dtimes + j][0] * rx_signal_lp[i * Dtimes + HD + j][1] 
						- rx_signal_lp[i * Dtimes + j][1] * rx_signal_lp[i * Dtimes + HD + j][0];
		}
	}
}

void OperationShowWave::wf_process(fftwf_complex* fft_signal, int org_len, int wf_length) { //原版的wf_process

	float* spec = (float*)malloc(org_len * sizeof(float));
	float minv = INFINITY, maxv = 0;
	float real = 0, imag = 0;
	//fftshift
	for (int i = 0; i < org_len / 2; i++) {
		real = fft_signal[i + org_len / 2][0];
		imag = fft_signal[i + org_len / 2][1];
		spec[i] = 10 * log10f(real * real + imag * imag);//功率谱
		minv = (minv > spec[i] ? spec[i] : minv);
		maxv = (maxv < spec[i] ? spec[i] : maxv);

		real = fft_signal[i][0];
		imag = fft_signal[i][1];
		spec[i + org_len / 2] = 10 * log10f(real * real + imag * imag);
		minv = (minv > spec[i + org_len / 2] ? spec[i + org_len / 2] : minv);
		maxv = (maxv < spec[i + org_len / 2] ? spec[i + org_len / 2] : maxv);
	}
	spec[org_len / 2] = spec[org_len / 2 + 1];//去直流偏置
	int decimation_factor = int(org_len / wf_length);
	// 以降采样倍数为间隔取最大值
	float current_value, max_value;
	float* spec_downs = (float*)malloc(wf_length * sizeof(float));
	for (int n = 0; n < wf_length; n++)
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
	//挪数据
	for (int i = WF_HEIGHT - 1; i >= 1; i--)
	{
		for (int j = 0; j < wf_length; j++)
		{
			demod_bits[i * wf_length + j] = demod_bits[(i - 1) * wf_length + j];
		}
	}
	//新数据
	memcpy(demod_bits, spec_downs, wf_length * sizeof(float));


	free(spec);
	free(spec_downs);
}

void OperationShowWave::wf_process_spread(fftwf_complex* fft_signal, int org_len, int wf_length) { //选做实验一用此wf_process_spread

	float* spec = (float*)malloc(org_len * sizeof(float));
	float minv = INFINITY, maxv = 0;
	float real = 0, imag = 0;
	//fftshift
	for (int i = 0; i < org_len; i++) {
		spec[i] = fft_signal[i][0];//功率谱
	}
	int decimation_factor = int(org_len / wf_length);
	// 以降采样倍数为间隔取最大值
	float current_value, max_value;
	float* spec_downs = (float*)malloc(wf_length * sizeof(float));
	for (int n = 0; n < wf_length; n++)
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
	//挪数据
	for (int i = WF_HEIGHT - 1; i >= 1; i--)
	{
		for (int j = 0; j < wf_length; j++)
		{
			demod_bits[i * wf_length + j] = demod_bits[(i - 1) * wf_length + j];
		}
	}
	//新数据
	memcpy(demod_bits, spec_downs, wf_length * sizeof(float));


	free(spec);
	free(spec_downs);
}

