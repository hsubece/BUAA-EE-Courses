/*=================================⬇⬇⬇Replaced by LIB⬇⬇⬇========================================*/

/*Lab10 - 2FSK解调*/
//tiny_block:小块数据长度
//sps:符号周期内采样点数
//bound_linear:小块数据起始位置
//IDrx:降采样后的信号, 包含两个信号块, 长度FFnum
//cons_idx:解调符号计数
//cons_buf:解调星座点数组
//demod_syms:解调符号索引数组[0/1]

void OperationDemod::demod_fsk() {
	fftwf_complex cor = { 0, 0 };
	int shift = sps / 2;
	if (globalParams->finterval > globalParams->sr) {
		shift *= globalParams->sr / globalParams->finterval;
	}
	int sidx = 0;
	float angle = 0;
	for (int k = 0; k < tiny_block / sps; k++) {
		cor[0] = 0, cor[1] = 0;
		sidx = bound_linear + k * sps;
		for (int q = 0; q < sps - shift; q++) {//在一个符号周期以内
			cor[0] += IDrx[(sidx + q) % FFnum][0] * IDrx[(sidx + q + shift) % FFnum][0]
				+ IDrx[(sidx + q) % FFnum][1] * IDrx[(sidx + q + shift) % FFnum][1];
			cor[1] += IDrx[(sidx + q) % FFnum][0] * IDrx[(sidx + q + shift) % FFnum][1]
				- IDrx[(sidx + q) % FFnum][1] * IDrx[(sidx + q + shift) % FFnum][0];
		}
		angle = atan2f(cor[1], cor[0]);
		cons_buf[cons_idx][0] = cor[0];
		cons_buf[cons_idx][1] = cor[1];
		demod_syms[cons_idx] = (angle > 0 ? 1 : 0);
		cons_idx++;
	}
}


/*Lab10 - PSK预解调*/
//M:调制级数
//re:定时判决结果的实部
//im:定时判决结果的虚部
//cons_set:标准星座点
//demod_sym:解调符号索引[0/1/2/3]

float OperationDemod::get_predetect(int M, float re, float im, fftwf_complex* cons_set, int8_t* demod_sym) {
	float delta_phase_set[4];
	float delta_phase_min = INFINITY;
	float re_tmp;
	float im_tmp;
	int idx = 0;
	for (int i = 0; i < M; i++) {
		re_tmp = re * cons_set[i][0] + im * cons_set[i][1];
		im_tmp = im * cons_set[i][0] - re * cons_set[i][1];
		delta_phase_set[i] = atan2f(im_tmp, re_tmp);
		if (ABS(delta_phase_set[i]) < delta_phase_min) {
			delta_phase_min = ABS(delta_phase_set[i]);
			idx = i;
		}
	}
	demod_sym[0] = idx;
	return delta_phase_set[idx];
}
