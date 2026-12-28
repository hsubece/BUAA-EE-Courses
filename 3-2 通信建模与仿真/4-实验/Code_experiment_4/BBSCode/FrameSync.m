function [recvFrameSync] = FrameSync(recvBitSync)
%% 由同学们自主完成
% 帧同步算法
% 输入变量： recvBitSync[logical]
% 输出变量： recvFrameSync[logical]
%   recvBitSync为位同步后一帧信号的逻辑值，长度406bit
%   recvFrameSync为帧同步后一帧信号的逻辑值，长度148bit

% frmBgn：帧头
frmBgn = [  1   1   0   0   0	1   1	1   ...
            0	0   0	1   0	0   0	0   ...
            1	1	1	1	0	1	0	1	...
            0	1	0	1	0	1	1	0	...
            1	0	0	1	0	1	0	1	...
            1	1	0	1	0	1	0	0	...
            0	1	0	0	];
% frmEnd：帧尾
frmEnd = [  1   0   1   0   1   1   1   1   ];
% frmBgnhex = bin2hex(frmBgn);
% frmEndhex = bin2hex(frmEnd);
frmBgnl = length(frmBgn);
frmEndl = length(frmEnd);
% frmLength：帧长
frmLength = 148;

%% 以下部分由同学们自主完成
% start
indice_start = strfind(recvBitSync, frmBgn);
% end
indice_end = strfind(recvBitSync, frmEnd);
recvFrameSync = recvBitSync(indice_start:indice_start + 147);


