
/*=================================⬇⬇⬇Replaced by LIB⬇⬇⬇========================================*/

/*Lab9 - 降采样+FM解调*/
//rx_signal_lp:低通滤波后的时域信号
//IDrx:降采样后的信号
//IDnum:IDrx的长度
//FMrx:解调信号m(n),分子和分母分别存入虚部和实部

void OperationShowWave::Dec_demodFM() {
	// 第1种方法：先抽取再相关
	//for (int i = 0; i < IDnum; i++) {
	//	IDrx[i][0] = rx_signal_lp[i * Dtimes][0];
	//	IDrx[i][1] = rx_signal_lp[i * Dtimes][1];
	//	FMrx[i][0] = IDrx[i][0] * IDrx[i][0] + IDrx[i][1] * IDrx[i][1];//分母
	//	if (i >= 1) {
	//		FMrx[i][1] = IDrx[i - 1][0] * IDrx[i][1] - IDrx[i - 1][1] * IDrx[i][0];//分子
	//	}
	//}
	//FMrx[0][1] = FMrx[1][1];

	// 第2种方法：计算Dtimes个点前后相关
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
