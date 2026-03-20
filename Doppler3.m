%% Exercise 3: Doppler
clear; close all; clc;
load('UltrasoundExercises.mat')

fs = doppler.fs;
PRF = doppler.PRF;
c = doppler.c;
iq = doppler.iq;
t0 = doppler.t0;
f0 = doppler.f0;

[nDepth,nPulses] = size(iq);

t = (0:nDepth-1)/fs + t0;
depth = c*t/2;

depth_mm = depth*1000;

[~,idx] = min(abs(depth_mm-19));

signal = iq(idx,:); %%Signal taken

signal = signal - mean(signal); %%High pass filter

% Parameters
Nfft = 256;
step = 64;

window = hann(Nfft);

nSegments = floor((length(signal)-Nfft)/step);

%Heart rate estimation
dt = step/PRF;

Np = 15; % numero de ventanas entre picos observados

HR = 60/(Np*dt);

disp(['Heart rate ≈ ', num2str(HR), ' bpm'])

%% Spectroman calculation 
Spec = zeros(Nfft,nSegments);

for k = 1:nSegments
    
    start = (k-1)*step + 1;
    segment = signal(start:start+Nfft-1);
    
    segment = segment .* window.';
    
    S = fft(segment,Nfft);
    
    Spec(:,k) = fftshift(abs(S));
    
end

Spec = Spec / max(Spec(:));
Spec_log = 20*log10(Spec + eps);

f = linspace(-PRF/2,PRF/2,Nfft);


%%Display Spectrogram
figure

imagesc(Spec_log)
colormap(gray)
colorbar

xlabel('Time (windows)')
ylabel('Frequency')

title('Spectral Doppler at 19 mm')

% Velocity
velocity = (c*f)/(2*f0);
figure

imagesc(velocity,1:nSegments,Spec_log')

colormap(gray)
xlabel('Velocity (m/s)')
ylabel('Time')
title('Doppler Spectrogram (velocity)')

%%Maximal flow speed

fmax = max(abs(f));
vmax = (c*fmax)/(2*f0);

disp(['Maximum velocity ≈ ', num2str(vmax),' m/s'])

%% 2. MULTI GATE SPECTRAL DOPPLER
Nfft = 256;
step = 64;
window = hann(Nfft);

[nDepth,nPulses] = size(iq);

MultiSpec = zeros(nDepth,Nfft);

for d = 1:nDepth
    
    signal = iq(d,:);
    
    signal = signal - mean(signal);
    
    segment = signal(1:Nfft) .* window.';
    
    S = fftshift(abs(fft(segment,Nfft)));
    
    MultiSpec(d,:) = S;
    
end

MultiSpec = MultiSpec / max(MultiSpec(:));
MultiSpec_log = 20*log10(MultiSpec + eps);

figure
imagesc(velocity,depth_mm,MultiSpec_log)

colormap(gray)
colorbar

xlabel('Velocity (m/s)')
ylabel('Depth (mm)')
title('Multi-Gate Spectral Doppler')