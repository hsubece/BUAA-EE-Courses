
/*=================================⬇⬇⬇Replaced by LIB⬇⬇⬇========================================*/
/*Lab8 - 整数倍插值+抽取*/
// rx_signal_lp：输入，待重采样的时域信号
// LPnum：输入信号长度
// Itimes：插值倍数
// Irx：插零值后的信号
// Irx_lp：对Irx进行低通滤波后的信号
// ILPnum：Irx_lp的长度
// fft_coe_rs：低通滤波器的频域系数
// ID_LP_LEN：低通滤波器的时域长度
// Dtimes：抽样倍数
// IDrx：重采样后的信号
// IDnum：IDrx 的长度
// 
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
	//抽取
	for (int i = 0; i < IDnum; i++) {
		IDrx[i][0] = Irx_lp[i * Dtimes][0];
		IDrx[i][1] = Irx_lp[i * Dtimes][1];
	}
}


