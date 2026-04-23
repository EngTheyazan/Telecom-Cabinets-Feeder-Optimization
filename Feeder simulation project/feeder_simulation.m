%% Feeder Simulation for Indoor/Outdoor Cabinets
% Author: Your Name
% Date: 2025-09-15
% Description: This script compares different feeder types (Coax, Heliax, Fiber)
% in terms of signal loss, received power, SNR, and theoretical channel capacity.

clc; clear; close all;

%% PARAMETERS
Pt_dBm = 43;              % Transmit Power (dBm) ~ 20W typical BBU/TRX output
freq_MHz = 1800;          % Operating frequency (MHz)
Gt_dBi = 17;              % Antenna gain (dBi)
Gr_dBi = 0;               % Receiver gain (assume 0 for simple Rx)
NF_dB  = 5;               % Receiver noise figure (dB)
BW_Hz  = 10e6;            % Bandwidth (10 MHz LTE channel)
distances = 10:10:300;    % Feeder length in meters

% Feeder loss coefficients (dB per 100m) - example typical values
loss_coax_dB100 = 8.5;    % Standard coaxial feeder
loss_heliax_dB100 = 4.2;  % Low-loss Heliax feeder
loss_fiber_dB100 = 0.5;   % Fiber feeder (optical, negligible RF loss)

%% CALCULATIONS
% Convert to dB per meter
loss_coax = loss_coax_dB100 / 100;
loss_heliax = loss_heliax_dB100 / 100;
loss_fiber = loss_fiber_dB100 / 100;

% Thermal noise power (dBm)
k = 1.38e-23; T = 290;
Noise_dBm = 10*log10(k*T*BW_Hz) + 30; % dBm

% Pre-allocate arrays
Pr_coax = zeros(size(distances));
Pr_heliax = zeros(size(distances));
Pr_fiber = zeros(size(distances));

SNR_coax = zeros(size(distances));
SNR_heliax = zeros(size(distances));
SNR_fiber = zeros(size(distances));

C_coax = zeros(size(distances));
C_heliax = zeros(size(distances));
C_fiber = zeros(size(distances));

for i = 1:length(distances)
    d = distances(i);

    % Feeder loss
    L_coax = loss_coax * d;
    L_heliax = loss_heliax * d;
    L_fiber = loss_fiber * d;

    % Received Power (dBm)
    Pr_coax(i) = Pt_dBm + Gt_dBi - L_coax + Gr_dBi;
    Pr_heliax(i) = Pt_dBm + Gt_dBi - L_heliax + Gr_dBi;
    Pr_fiber(i) = Pt_dBm + Gt_dBi - L_fiber + Gr_dBi;

    % SNR (dB)
    SNR_coax(i) = Pr_coax(i) - Noise_dBm - NF_dB;
    SNR_heliax(i) = Pr_heliax(i) - Noise_dBm - NF_dB;
    SNR_fiber(i) = Pr_fiber(i) - Noise_dBm - NF_dB;

    % Shannon capacity C = B*log2(1+SNR)
    C_coax(i) = BW_Hz * log2(1 + 10^(SNR_coax(i)/10));
    C_heliax(i) = BW_Hz * log2(1 + 10^(SNR_heliax(i)/10));
    C_fiber(i) = BW_Hz * log2(1 + 10^(SNR_fiber(i)/10));
end

%% PLOTS
figure;
plot(distances, Pr_coax, '-r','LineWidth',2); hold on;
plot(distances, Pr_heliax, '-b','LineWidth',2);
plot(distances, Pr_fiber, '-g','LineWidth',2);
xlabel('Feeder Length (m)');
ylabel('Received Power (dBm)');
title('Received Power vs Feeder Length');
legend('Coaxial','Heliax','Fiber','Location','southwest');
grid on;
saveas(gcf,'ReceivedPower_vs_Length.png');

figure;
plot(distances, SNR_coax, '-r','LineWidth',2); hold on;
plot(distances, SNR_heliax, '-b','LineWidth',2);
plot(distances, SNR_fiber, '-g','LineWidth',2);
xlabel('Feeder Length (m)');
ylabel('SNR (dB)');
title('SNR vs Feeder Length');
legend('Coaxial','Heliax','Fiber','Location','southwest');
grid on;
saveas(gcf,'SNR_vs_Length.png');

figure;
plot(distances, C_coax/1e6, '-r','LineWidth',2); hold on;
plot(distances, C_heliax/1e6, '-b','LineWidth',2);
plot(distances, C_fiber/1e6, '-g','LineWidth',2);
xlabel('Feeder Length (m)');
ylabel('Capacity (Mbps)');
title('Theoretical Channel Capacity vs Feeder Length');
legend('Coaxial','Heliax','Fiber','Location','southwest');
grid on;
saveas(gcf,'Capacity_vs_Length.png');

disp('Simulation complete. Figures saved as PNG in current folder.');
