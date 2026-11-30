%% Gaussian Noise Denoising: Wiener vs. DnCNN
% Learning Outcomes:
% - Model common noise types in MATLAB (Gaussian).
% - Measure image quality using MSE, PSNR, and SSIM.
% - Compare traditional adaptive filtering (Wiener) vs. deep learning (DnCNN).
% HOW TO SUBMIT: Include screenshots and short explanations for each section in
% the GitHub. Submit only the GitHub URL.
% -------------------------------------------------------------------------
close all; clear; clc;

%% 1. Setup: Load an image and add Gaussian noise
originalImage = im2double(imread('cameraman.tif'));
noiseSigma = 0.04;
noisyImage = imnoise(originalImage, 'gaussian', 0, noiseSigma^2);

figure('Name', 'Gaussian Noise Denoising Comparison');
subplot(1, 4, 1); imshow(originalImage); title('Original Image');
subplot(1, 4, 2); imshow(noisyImage); title('Noisy Image');

%% 2. Traditional Filter (Adaptive Wiener Filter)
traditionalFiltered = wiener2(noisyImage, [5 5], noiseSigma^2);
subplot(1, 4, 3); imshow(traditionalFiltered); title('Traditional (Wiener) Filter');

%% 3. AI Filter (Pre-trained DnCNN)
net = denoisingNetwork('DnCNN');
aiFiltered = denoiseImage(noisyImage, net);
subplot(1, 4, 4); imshow(aiFiltered); title('AI (DnCNN) Filter');

%% 4. Quantitative Evaluation (MSE, PSNR, and SSIM)
mseNoisy = immse(noisyImage, originalImage);
psnrNoisy = psnr(noisyImage, originalImage);
ssimNoisy = ssim(noisyImage, originalImage);

mseTraditional = immse(traditionalFiltered, originalImage);
psnrTraditional = psnr(traditionalFiltered, originalImage);
ssimTraditional = ssim(traditionalFiltered, originalImage);

mseAI = immse(aiFiltered, originalImage);
psnrAI = psnr(aiFiltered, originalImage);
ssimAI = ssim(aiFiltered, originalImage);

fprintf('\n--- Image Quality Metrics Comparison ---\n');
fprintf('Method               |   MSE    | PSNR (dB) |   SSIM\n');
fprintf('---------------------|----------|-----------|----------\n');
fprintf('Noisy Image          | %8.5f | %9.4f | %8.4f\n', mseNoisy, psnrNoisy, ssimNoisy);
fprintf('Traditional (Wiener) | %8.5f | %9.4f | %8.4f\n', mseTraditional, psnrTraditional, ssimTraditional);
fprintf('AI (DnCNN)           | %8.5f | %9.4f | %8.4f\n', mseAI, psnrAI, ssimAI);

%% Optional: Save figure directly to current folder
% exportgraphics(gcf, 'Figure_1.png', 'Resolution', 150);