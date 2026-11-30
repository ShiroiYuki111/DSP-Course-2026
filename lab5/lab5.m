%% Lab 5: Edge Detection and Segmentation
% Learning outcomes:
% - Relate edges to high-frequency components.
% - Apply gradient-based and zero-crossing operators.
% - Perform automatic thresholding (Otsu) and simple segmentation.
% HOW TO SUBMIT: Include screenshots and short explanations for each section in
% the GitHub. Submit only the GitHub URL.
% -------------------------------------------------------------------------
close all; clear; clc;

if exist('peppers.png', 'file')
    I = im2double(rgb2gray(imread('peppers.png')));
else
    I = im2double(cameraman());
end

%% 1) Basic derivative filters (Sobel, Prewitt)
edges_sobel = edge(I, 'Sobel');
edges_prewitt = edge(I, 'Prewitt');
figure; montage({edges_sobel, edges_prewitt}, 'Size', [1 2]);
title('Sobel | Prewitt edges');

%% 2) Canny detector (multi-stage)
edges_canny = edge(I, 'Canny', [0.05 0.2]);
figure; imshow(edges_canny); title('Canny edges');

%% 3) Laplacian of Gaussian (LoG)
edges_log = edge(I, 'log');
figure; imshow(edges_log); title('Laplacian of Gaussian edges');

%% 4) Edge map -> segmentation (Otsu threshold)
level = graythresh(I); % Otsu method
BW = imbinarize(I, level);
figure; montage({I, BW}, 'Size', [1 2]);
title('Original | Otsu threshold binary mask');

%% 5) Label and visualize regions
[L, num] = bwlabel(BW);
RGB = label2rgb(L);
figure; imshow(RGB); title(['Labeled regions: ', num2str(num)]);

%% Optional: Save figures directly to current folder
% figs = flipud(findobj('Type', 'figure'));
% for k = 1:numel(figs)
%     exportgraphics(figs(k), sprintf('Figure_%d.png', k), 'Resolution', 150);
% end