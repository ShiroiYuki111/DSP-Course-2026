%% Lab 4: Noise and Filtering
% Learning outcomes:
% - Model common noise types (Gaussian, salt-and-pepper).
% - Measure mean-square error (MSE) and signal-to-noise ratio (SNR).
% - Compare mean, median, and Gaussian filters for noise reduction.
% HOW TO SUBMIT: Include screenshots and short explanations for each section in
% the GitHub. Submit only the GitHub URL.
% -------------------------------------------------------------------------
close all; clear; clc;

if exist('peppers.png', 'file')
    I = im2double(rgb2gray(imread('peppers.png')));
else
    I = im2double(cameraman());
end

%% 1) Add different noise types
I_gauss = imnoise(I, 'gaussian', 0, 0.01);
I_sp = imnoise(I, 'salt & pepper', 0.05);
figure; montage({I, I_gauss, I_sp}, 'Size', [1 3]);
title('Original | Gaussian noise | Salt & pepper noise');

%% 2) Compute simple quality metrics (MSE & SNR)
MSE_gauss = immse(I_gauss, I);
MSE_sp = immse(I_sp, I);
SNR_gauss = 10 * log10(sum(I(:).^2) / sum((I(:) - I_gauss(:)).^2));
SNR_sp = 10 * log10(sum(I(:).^2) / sum((I(:) - I_sp(:)).^2));
fprintf('MSE Gaussian: %.4f (SNR: %.2f dB) | MSE S&P: %.4f (SNR: %.2f dB)\n', ...
    MSE_gauss, SNR_gauss, MSE_sp, SNR_sp);

%% 3) Linear filtering (mean, Gaussian)
h_avg = fspecial('average', 3);
I_avg_gauss = imfilter(I_gauss, h_avg, 'replicate');
I_avg_sp = imfilter(I_sp, h_avg, 'replicate');

h_gauss = fspecial('gaussian', [3 3], 0.7);
I_gauss_gauss = imfilter(I_gauss, h_gauss, 'replicate');

%% 4) Non-linear filtering (median)
I_med_gauss = medfilt2(I_gauss, [3 3]);
I_med_sp = medfilt2(I_sp, [3 3]);

figure; montage({I_avg_sp, I_med_sp, I_avg_gauss, I_med_gauss}, 'Size', [2 2]);
title('Top: Avg vs Median (S&P) | Bottom: Avg vs Median (Gaussian)');

%% 5) Compare metrics after filtering
fprintf('After filtering, MSE S&P avg=%.4f, med=%.4f\n', ...
    immse(I_avg_sp, I), immse(I_med_sp, I));
fprintf('After filtering, MSE Gaussian avg=%.4f, med=%.4f, gauss=%.4f\n', ...
    immse(I_avg_gauss, I), immse(I_med_gauss, I), immse(I_gauss_gauss, I));

%% Optional: Save figures directly to current folder
% figs = flipud(findobj('Type', 'figure'));
% for k = 1:numel(figs)
%     exportgraphics(figs(k), sprintf('Figure_%d.png', k), 'Resolution', 150);
% end