gain_x=0.27:0.01:0.3;
BER=[3.82e-3,9.51e-4,1.77e-5,1.04e-5];

semilogy(gain_x,BER);

xlabel("Gain value in Tx");
ylabel("BER");
title("BER of 2PSK demodulation");

xlim([0.26,0.31]);
ylim([5e-6,1e-2]);