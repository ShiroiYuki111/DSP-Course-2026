%% Low-Light Enhancement Demo ("Learning to See in the Dark")
clear; clc; close all;

%% 1) Download pretrained network (only once)
dataDir = fullfile(tempdir, "Sony2025");
if ~exist(dataDir, "dir")
    mkdir(dataDir);
end
modelFile = fullfile(dataDir, "trainedLowLightCameraPipelineNet.mat");
if ~isfile(modelFile)
    fprintf("Downloading pretrained low-light model...\n");
    modelURL = "https://ssd.mathworks.com/supportfiles/" + ...
        "vision/data/trainedLowLightCameraPipelineDlnetwork.zip";
    zipFile = fullfile(dataDir, "trainedLowLightCameraPipelineDlnetwork.zip");
    websave(zipFile, modelURL);
    unzip(zipFile, dataDir);
    fprintf("Download complete. Model saved in:\n%s\n", dataDir);
end

%% 2) Load pretrained network
load(modelFile, "netTrained");

%% 3) Read input image and resize to 512x512 RGB single
imgFile = "Example_03.png";
I = imread(imgFile);
if ndims(I) == 2
    I = repmat(I, 1, 1, 3);
elseif size(I, 3) == 4
    I = I(:, :, 1:3);
end
I = im2single(imresize(I, [512 512]));

%% 4) Simulate dark + noisy low-light input (Improvement: darkFactor = 0.06)
darkFactor = 0.06;
I_dark = I * darkFactor;
I_dark_noisy = imnoise(I_dark, "gaussian", 0, 0.002);

%% 5) Build 4-channel input
I_gray = rgb2gray(I_dark_noisy);
rawFake = repmat(I_gray, 1, 1, 4);

%% 6) Wrap into dlarray ("SSCB") and move to GPU if available
input = dlarray(rawFake, "SSCB");
if canUseGPU
    input = gpuArray(input);
end

%% 7) Run the pretrained network
out = predict(netTrained, input);

%% 8) Convert back to uint8 image + mild sharpening (Improvement: imsharpen)
out = gather(extractdata(out));
out = squeeze(out);
out = im2uint8(out);
out = imsharpen(out, "Amount", 0.4, "Radius", 1.0);

%% 9) Display and save comparison figure
fig = figure("Name", "Low-Light Enhancement Comparison");
subplot(1, 3, 1);
imshow(I);
title("Original (512x512)");

subplot(1, 3, 2);
imshow(I_dark_noisy);
title(sprintf("Dark (%.2f) + Noise", darkFactor));

subplot(1, 3, 3);
imshow(out);
title("Enhanced + Sharpened");

drawnow;
saveas(fig, "enhanced_result.png");