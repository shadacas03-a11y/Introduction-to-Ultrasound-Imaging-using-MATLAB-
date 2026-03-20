%% MUST Plane Wave Imaging 
clear; close all; clc;

%% 0. Add MUST path
addpath(genpath('C:\Users\CAMILA CASTRO\Downloads\MUST'))
savepath
which getparam
whos param
which simus
% 1. phantom (scatterers)
% 10 scatterers simétricos
xs = linspace(-0.01, 0.01, 10); % lateral (m)
zs = linspace(0.02, 0.06, 10);  % profundidad (m)

% hacer patrón simétrico
xs = [xs -xs];
zs = [zs zs];

% coeficientes de reflexión
rc = ones(size(xs));

% 2. transducer
param = getparam('L11-5v');
param.fs = 4 * param.fc;   % 🔥 ESTA LÍNEA FALTABA

fc = param.fc      % frecuencia central
pitch = param.pitch
Nelements = param.Nelements

% 3. Delays
angles = linspace(-10, 10, 21) * pi/180;

txdelays = cell(length(angles),1);

for i = 1:length(angles)
    txdelays{i} = txdelay(param, angles(i));
end

% 4. Pressure field
[x,z] = meshgrid(linspace(-0.04,0.04,100), linspace(0,0.08,100));

P = pfield(x, z, txdelays{11}, param);

P_dB = 20*log10(P / max(P(:)));


figure
imagesc(x(1,:), z(:,1), P_dB)
colormap gray
colorbar
title('Pressure field')

% 5. RF Simulation 
scatterers.x = xs;
scatterers.z = zs;
scatterers.rc = rc;

fs = 4 * param.fc;

rf = simus(xs, zs, rc, txdelays{11}, param);

figure
plot(rf(:,64))
title('RF signal')

% 6. 
iq = rf2iq(rf, fs, param.fc);

figure
plot(real(iq(:,64)))
hold on
plot(imag(iq(:,64)))
legend('Real','Imag')
title('IQ signal')

% 7. DAS Beamforming
[xi, zi] = meshgrid(linspace(-0.02,0.02,200), linspace(0.02,0.06,200));

bf = das(iq, xi, zi, txdelays{11}, param);

% 8. B-mode
figure
img = bmode(bf, 40);
imagesc(20*log10(abs(bf)/max(abs(bf(:)))))
caxis([-40 0])
colormap gray
colorbar
title('Single angle B-mode')

%9.
bf_total = 0;

for i = 1:length(angles)
    rf = simus(xs, zs, rc, txdelays{i}, param); % ✅ corregido
    iq = rf2iq(rf, param.fs, param.fc);
    bf = das(iq, xi, zi, txdelays{i}, param);
    bf_total = bf_total + bf;
end

figure
img = bmode(bf_total, 40);
imagesc(20*log10(abs(bf)/max(abs(bf(:)))))
caxis([-40 0])
colormap gray
colorbar
title('Compounded B-mode')