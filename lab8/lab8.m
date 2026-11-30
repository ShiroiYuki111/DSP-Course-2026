%% Assignment Code: Hybrid Traditional + AI Pipeline
close all; clear; clc;

% Ensure lab8 output folder exists
outDir = fullfile(pwd, 'lab8');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

% ---------------------------------------------------
% Section 1: Load Image and AI Network
% ---------------------------------------------------
if exist('peppers.png', 'file')
    targetImage = imread('peppers.png');
else
    targetImage = repmat(imread('cameraman.tif'), 1, 1, 3);
end

disp('Loading pre-trained AI network (SqueezeNet)...');
net = squeezenet;
disp('Network loaded.');

f = figure('Name', 'Hybrid Pipeline Images');
subplot(2, 2, 1); imshow(targetImage); title('Original Image');

% ---------------------------------------------------
% Section 2: Traditional Method (Color Segmentation using K-Means)
% ---------------------------------------------------
disp('Applying traditional color segmentation (K-Means)...');
imgLab = rgb2lab(targetImage);
ab = imgLab(:, :, 2:3);
ab = im2single(ab);

pixelLabels = imsegkmeans(ab, 2); % Cluster into 2 colors
mask = pixelLabels == 2;

isolatedObject = targetImage;
isolatedObject(repmat(~mask, 1, 1, 3)) = 0; % Set background pixels to black

subplot(2, 2, 2); imshow(mask); title('Traditional Mask (K-Means)');
subplot(2, 2, 3); imshow(isolatedObject); title('Isolated Object (Input to AI)');

% ---------------------------------------------------
% Section 3: AI Method (Image Classification)
% ---------------------------------------------------
disp('Running AI classification on the isolated object...');
inputSize = net.Layers(1).InputSize; % SqueezeNet needs 227x227x3
resizedObject = imresize(isolatedObject, [inputSize(1), inputSize(2)]);

[YPred, probs] = classify(net, resizedObject);

% ---------------------------------------------------
% Section 4: Results Analysis
% ---------------------------------------------------
subplot(2, 2, 4); imshow(resizedObject); title('Resized Input to AI');
drawnow;

outFile = fullfile(outDir, 'Figure_1.png');
saveas(f, outFile);
fprintf('Saved figure to: %s\n', outFile);

fprintf('\n--- Hybrid Pipeline Results ---\n');
fprintf('The AI model classified the isolated object as: %s\n', string(YPred));
fprintf('Confidence (Probability): %.2f%%\n', max(probs) * 100);