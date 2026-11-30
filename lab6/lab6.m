%% Lab 6: Mini Project – Your Image Pipeline
% Goal: Combine filtering, frequency-domain processing, edge extraction,
% and intensity enhancement into one cohesive DSP-image pipeline.
%
% Defined Problem:
% Inspecting an image captured under slightly uneven lighting with minor
% sensor/impulse noise, where mid-tone object boundaries need clearer
% contrast and edge extraction while evaluating frequency-domain smoothing.
% -------------------------------------------------------------------------
close all; clear; clc;

%% 1) Load image (uses custom image if present, otherwise built-in fallback)
imgFile = 'your_image.jpg';
if exist(imgFile, 'file')
    I_raw = imread(imgFile);
elseif exist('peppers.png', 'file')
    I_raw = imread('peppers.png');
else
    I_raw = repmat(imread('cameraman.tif'), 1, 1, 3);
end

if size(I_raw, 3) == 3
    I = im2double(rgb2gray(I_raw));
else
    I = im2double(I_raw);
end

%% 2) Pre-process: non-linear noise removal (3x3 median filter)
I_filt = medfilt2(I, [3 3]);

%% 3) Enhance contrast (linear remapping of [0.2, 0.8] to [0, 1])
I_enh = imadjust(I_filt, [0.2 0.8], [0 1]);

%% 4) Extract features (multi-stage Canny edge detection)
edges = edge(I_enh, 'Canny', [0.1 0.25]);

%% 5) Frequency-domain low-pass mask (ideal circular cutoff D0 = 60)
F = fftshift(fft2(I_enh));
[M, N] = size(F);
u = (-floor(N/2)):(ceil(N/2)-1);
v = (-floor(M/2)):(ceil(M/2)-1);
[U, V] = meshgrid(u, v);
D = sqrt(U.^2 + V.^2);
H = double(D < 60);
I_lp = real(ifft2(ifftshift(F .* H)));

%% 6) Visualization
figure;
montage({I, I_filt, I_enh, edges, I_lp}, 'Size', [1 5]);
title('Original | Denoised | Enhanced | Edges | LP result');

%% Optional: Save figure directly to current folder
% exportgraphics(gcf, 'Figure_1.png', 'Resolution', 150);