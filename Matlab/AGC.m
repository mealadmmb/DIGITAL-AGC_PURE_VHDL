%% ========================================================================
%                    PARAMETERS
%%x: input vector (real or complex), mu: step size, R: reference magnitude
clc
clear
%% input singal
Nsamp = 1000;
fs    = 1e6;
f0    = 100e3;
x = 1*exp(1j*2*pi*f0/fs*(0:Nsamp-1)).';

%% AGC parameter
mu    = 0.1;
R     = 0.5;
gain=0;
%%========================================================================

for n = 1:Nsamp
    y(n) = gain * x(n);
    gain= gain  +   mu* ( R - abs(y(n)) );
end

subplot(3,1,1);
plot(real(x))
title("Matlab Input")

subplot(3,1,2);
plot(real(y))
title("Matlab output")

subplot(3,1,3);
plot(gain)
title("Matlab gain")
%% what we imlemented in FPGA
R=(0.5)^2; %% since sqrt is hard to implement (CORDIC in translate mode can be used) a^2 + b^ is used
gain=0;
sim_abs2=[];
sim_e=[];
sim_temp=[];
sim_gain=[];
for n = 1:Nsamp
    y(n)    = gain * x(n);
    A2      = real(y(n)) *  real(y(n));
    B2      = imag(y(n)) *  imag(y(n));
    abs2    = A2+B2;
    e       = R - abs2;
    temp    = mu * e;
    gain    = gain  +   temp;
    %% finding the range for each variable
    sim_abs2=[sim_abs2 abs2];
    sim_e   =[sim_e e];
    sim_temp = [sim_temp temp]; 
    sim_gain=[sim_gain gain];

end
figure

subplot(6,1,1);
plot(real(x))
title("VHDL range input")

subplot(6,1,2);
plot(real(y))
title("VHDL range output")


subplot(6,1,3);
plot(sim_abs2)
title("Range of abs2 signal ")


subplot(6,1,4);
plot(sim_e)
title("Range of error signal ")

subplot(6,1,5);
plot(sim_temp)
title("Range of mu * e signal ")

subplot(6,1,6);
plot(sim_gain)
title("Range of gain signal ")






















