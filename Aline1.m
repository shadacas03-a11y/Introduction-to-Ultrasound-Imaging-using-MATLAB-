
%% Exercise 1: Aline imaging
clear; close all; clc;

load('UltrasoundExercises.mat');
%% Setting the parameters 

fs = aline.fs;
PRF = aline.PRF;
c = aline.c;
rf = aline.rf;
t0 = aline.t0;

%% Plot radiofrequency signal and Envelope
%  RF signal 
rf_signal = rf(:,1);

% Time axis (converted to microseconds)
N = length(rf_signal);
t = (0:N-1)/fs + t0;    % time in seconds
t_us = t * 1e6;         % time in microseconds

% Normalize
rf_signal = rf_signal / max(abs(rf_signal));

% Envelope using Hilbert transform
env = abs(hilbert(rf_signal));
env = env / max(env);

% Plot
figure
plot(t_us, rf_signal)
hold on
plot(t_us, env,'r','LineWidth',2)
xlabel('Time (\mu s)')
ylabel('Normalized Amplitude')
title('RF Signal and Envelope')
legend('RF signal','Envelope')

%% Plot in log scale and Central Frequency
RF = fft(rf_signal);

NFFT = length(RF);
f = (0:NFFT-1)*(fs/NFFT);

% Power spectrum (FIX)
spec = abs(RF).^2;

% Keep only positive frequencies (FIX)
half = 1:floor(NFFT/2);
f = f(half);
spec = spec(half);

% Normalize
spec = spec / max(spec);

% Log scale (FIX)
spec_log = 10*log10(spec + eps);

% Plot
figure
plot(f/1e6, spec_log)
xlabel('Frequency (MHz)')
ylabel('Magnitude (dB)')
title('Normalized Spectrum (log scale)')
xlim([0 fs/2/1e6])
grid on

%% Central frequency (FIX)
fc = sum(f .* spec) / sum(spec);

disp(['Central frequency = ', num2str(fc/1e6),' MHz'])