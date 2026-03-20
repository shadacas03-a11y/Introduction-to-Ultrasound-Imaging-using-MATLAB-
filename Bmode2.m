%% Exercise 2: B-mode imaging
clear; close all; clc;
load('UltrasoundExercises.mat')

fs = bmode.fs;
PRF = bmode.PRF;
c = bmode.c;
iq = bmode.iq;
t0 = bmode.t0;
f0 = bmode.f0;
pitch = bmode.pitchLines;
nLines = bmode.nLines;

% Envelope detection
env = abs(iq);
env = env / max(env(:));
env_log = 20*log10(env + eps);
[nDepth, nLines, nFrames] = size(env_log);

figure

for k = 1:nFrames
    
    imagesc(env_log(:,:,k))
    colormap(gray)
    colorbar
    
    title(['B-mode Frame ', num2str(k)])
    xlabel('Image lines')
    ylabel('Depth samples')
    
    pause(0.1)

    
end

t = (0:nDepth-1)/fs + t0;
depth_mm = (c*t/2)*1000;