function [out_signal]=gardnerBitSync(signals,Tsym)
% r=2*signals-1;
BitSync_flag=1;
L = length(signals);
indx = round(L/5);
signals(1:indx) = zeros(1,indx);
received=signals;

%% Detection and Correction
tau=0;                         %Initial value for tau
delta=Tsym/2;                  %The shifting value before and after the midway sample
center(1)=floor(Tsym);
avgsamples=1;                  %Six values of Gardner algorithm are used to find the average
stepsize=1;                    %Correction step size
rit=0;                         %Iteration counter
GA=zeros(1,avgsamples);        %A memory of zeros
tauvector=zeros(1,1900);       %A memory of zeros for tau vector(2000-100=1900)
uor=0;                         %A counter for the tau vector
A=zeros();
for ii= (Tsym/2)+1:Tsym:length(received)
    rit=rit+1;                                      %A counter
    aa(rit) = Tsym;
    midsample=received(center(rit));                %The midway sample
    latesample=received(center(rit)+round(delta));  %The late s ample
    earlysample=received(center(rit)-round(delta)); %The early sample
    out_signal(rit)=earlysample;                    %Save samples

    pos(rit)=center(rit)-round(delta);
    if rit ==1
        dd(rit)=pos;
    else
        dd(rit)=pos(rit)-pos(rit-1);
    end

    %% Error detection
    if sign(latesample * earlysample) <0
        sub=latesample-earlysample;
        %Subtraction process
        %             GA(mod(rit,avgsamples)+1)=sub*midsample;
        GA(mod(rit,avgsamples)+1)=sub*(midsample-(latesample+earlysample)/2); %% write by sheath
        bb(rit)=mean(GA);
        %Gardner Algorithm
        %% Loop filter
        if mean(GA) > 0
            tau = -stepsize;                %Shift by decreasing
        else
            tau = stepsize;                 %Shift by increasing
        end
    else
        tau = 0;
    end
    %% Safe remind values
    cenpoint(rit)=center(rit);                 %Save positions of midway samples
    remind(rit)=rem((center(rit)-Tsym/2),Tsym); %Save remind values to find convergence plots

    %% tau vector
    if rit>=100 && rit<2000                           %tau vector from 100 to 2000 where the convergence%happens
        uor=uor+1;
        tauvector(uor)= (remind(rit)-(Tsym/2)).^2;    %Difference between the%estimated tau & the%optimal tau
    end

    %% Correction
    center(rit+1)=round(center(rit)+Tsym+tau);%Adding the tau value

    if center(rit+1) + (Tsym/2)>=length(received)+1 && (center(rit+1) - (Tsym/2)) <= length(received)
        a(rit+1)= received(round(center(rit+1) - (Tsym/2)));
        aa(rit+1) = Tsym;
        break;
    end
    if center(rit+1)>=length(received)+1
        break;                                        %Break the loop when%the midway sample reaches%to 51 samples before%the last sample
    end

end

%% Mean Squared Error (MSE)
MSE=mean(tauvector); %Finding the Mean Squared Error
POS=center(1:length(aa))-round(aa./2);
demod_code=zeros();
% demod_code = a ;
dd;
MSE;

%% out_signal
if BitSync_flag == 1
    figure;
    plot(signals,'-black','LineWidth',1.2); hold on;
    plot(pos,out_signal,'ro','LineWidth', 1.2); hold on;
    title('Gardner位同步点标注',...
        'FontName','宋体','FontSize',18,'FontWeight','bold');
    legend({'原始信号波形','Gardner位同步点'},...
        'Location','northwest','NumColumns',1,...
        'FontName','宋体','FontSize',18,'FontWeight','bold');
    BitSync_flag = 0;
end
out_signal = double(out_signal > 0);

end