%% MUST Diverging-Wave Echocardiography Simulation
clear; close all; clc;

%% 0. Add MUST path
addpath(genpath('C:\Users\CAMILA CASTRO\Downloads\MUST'))
savepath

%% 1. Transducer
param = getparam('P4-2v');   

fprintf('fc = %.2f MHz\n', param.fc/1e6)
fprintf('Elements = %d\n', param.Nelements)

% Transmit apodization
param.TXapod = hann(param.Nelements)';

%% 2. Diverging waves
angles_deg = linspace(-20,20,7);
angles_rad = angles_deg*pi/180;

tx_delays = cell(1,length(angles_rad));

aperture = deg2rad(60);  

for k=1:length(angles_rad)
    tx_delays{k} = txdelay(param, angles_rad(k), aperture);
end

% Visualize delays
figure;
stem(tx_delays{1})
title('Transmit delays (first wave)')
xlabel('Element'); ylabel('Delay [s]')

%% 3. Pressure Field
[X, Z] = impolgrid(200, 0.08, deg2rad(60), param);

r = sqrt(X.^2 + Z.^2);
theta = atan2(X, Z);

% Pressure field simulation 
P = pfield(X, Z, tx_delays{1}, param);

P_dB = 20*log10(P / max(P(:)) + eps);

figure;
imagesc(theta(1,:)*180/pi, r(:,1)*100, P_dB)

colormap hot
colorbar
caxis([-20 0])

xlabel('Angle [deg]')
ylabel('Depth [cm]')
title('Pressure Field (Diverging Wave)')

%% 4. Scatterers 
N = 4000;

x_scat = (rand(1,N)-0.5)*0.04;   % lateral [-2,2] cm
z_scat = rand(1,N)*0.08;         % depth [0,8] cm

% Realistic attenuation
rc = randn(1,N);   

% MUST convention
x_simus = z_scat(:).';   % depth
z_simus = x_scat(:).';   % lateral
rc = rc(:).';

%% 5. RF Simulation
fs = 4*param.fc;
param.fs = fs;

RF_all = cell(1,length(angles_rad));

for k=1:length(angles_rad)
    RF_all{k} = simus(x_simus, [], z_simus, rc, tx_delays{k}, param);
end

disp(['Max RF = ', num2str(max(abs(RF_all{1}(:))))])

%% 6. IQ Demodulation
IQ_all = cell(1,length(angles_rad));

for k=1:length(angles_rad)
    IQ_all{k} = rf2iq(RF_all{k}, param.fc, param.fs);
end

%% 7. Beamforming (DAS)
B_all = cell(1,length(angles_rad));

for k=1:length(angles_rad)

    IQ = IQ_all{k};

    
    if size(IQ,1) == param.Nelements
        IQ = IQ.';
    end

    B_all{k} = das(IQ, X, Z, tx_delays{k}, param);

end

%% 8. Time Gain Compensation (TGC)
r = sqrt(X.^2 + Z.^2);
theta = atan2(X, Z);

% TGC
for k = 1:length(B_all)
    TGC = exp(1.5 * r / max(r(:)));   
    B_all{k} = B_all{k} .* TGC;
end
%% 9. Single Image

figure;

B = B_all{4};

B_log = 20*log10(abs(B) / (max(abs(B(:))) + eps));

imagesc(theta(1,:)*180/pi, r(:,1)*100, B_log)

colormap gray
colorbar
caxis([-35 0])

xlabel('Angle [deg]')
ylabel('Depth [cm]')
title('Single Diverging Wave')


%% 10. Compounded Image

B_comp = zeros(size(B_all{1}));

for k = 1:length(B_all)
    B_comp = B_comp + B_all{k};
end

B_comp = B_comp / length(B_all);   

figure;

B_log = 20*log10(abs(B_comp) / (max(abs(B_comp(:))) + eps));

imagesc(theta(1,:)*180/pi, r(:,1)*100, B_log)

colormap gray
colorbar
caxis([-35 0])

xlabel('Angle [deg]')
ylabel('Depth [cm]')
title('Compounded Image')