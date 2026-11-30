%% Tire Stud Detector using Image Preprocessing & Connected Components
clear; clc; close all;

imageFiles = {'studded_tire.jpeg', 'summer_tire.jpg'};

% Tunable parameters for these images (at 0.5 scale)
tireThresh   = 0.80;  % Dark/grey tire vs. near-white background [0..1]
topHatRadius = 7;     % Radius (px) for top-hat filter to isolate small bright spots
spotThresh   = 0.14;  % Threshold on top-hat response for bright stud candidates
minAreaObj   = 3000;  % Minimum pixel area for the main tire region
minA         = 3;     % Minimum stud area (pixels)
maxA         = 150;   % Maximum stud area (pixels)
minCirc      = 0.50;  % Minimum circularity (4*pi*Area / Perimeter^2)
maxEcc       = 0.90;  % Maximum eccentricity (0 = circle, ~1 = line)
studCountMin = 10;    % Threshold count to classify as STUDDED TIRE

for i = 1:numel(imageFiles)
    filePath = imageFiles{i};
    if exist(filePath, 'file') ~= 2
        warning('File not found: %s. Skipping.', filePath);
        continue;
    end

    % ---------- 1) Read & resize ----------
    I = imread(filePath);
    I = imresize(I, 0.5);

    % ---------- 2) Convert to grayscale ----------
    if ndims(I) == 3 && size(I, 3) == 3
        Igray = rgb2gray(I);
    else
        Igray = I;
    end
    IgrayNorm = im2double(Igray);

    % ---------- 3) Create tire mask ----------
    tireMask = IgrayNorm < tireThresh;
    tireMask = imclose(tireMask, strel('disk', 6));
    tireMask = imfill(tireMask, 'holes');
    tireMask = bwareaopen(tireMask, minAreaObj);

    % ---------- 4) Candidate studs ----------
    % Gentle Gaussian blur + morphological top-hat isolates small bright studs
    Iblur = imgaussfilt(IgrayNorm, 0.7);
    brightFeatures = imtophat(Iblur, strel('disk', topHatRadius));
    cand = (brightFeatures > spotThresh) & tireMask;

    % ---------- 5) Morphological cleanup ----------
    cand = imopen(cand, strel('disk', 1));
    cand = imfill(cand, 'holes');

    % ---------- 6) Connected components & filtering ----------
    CC = bwconncomp(cand);
    stats = regionprops(CC, 'Area', 'Perimeter', 'Eccentricity', 'PixelIdxList');

    studMask = false(size(cand));
    studCount = 0;

    for k = 1:numel(stats)
        a = stats(k).Area;
        p = stats(k).Perimeter;
        ecc = stats(k).Eccentricity;

        if p > 0
            circ = (4 * pi * a) / (p^2);
        else
            circ = 0;
        end

        if (a >= minA) && (a <= maxA) && (circ >= minCirc) && (ecc <= maxEcc)
            studMask(stats(k).PixelIdxList) = true;
            studCount = studCount + 1;
        end
    end

    % ---------- 7) Decision rule ----------
    tireArea = nnz(tireMask);
    studDensity = studCount / max(tireArea, 1);
    isStudded = (studCount >= studCountMin);

    % ---------- 8) Visualization & saving ----------
    fig = figure('Name', sprintf('Detection: %s', filePath));

    subplot(1, 3, 1);
    imshow(I);
    title(sprintf('Input: %s', filePath), 'Interpreter', 'none');

    subplot(1, 3, 2);
    imshow(cand);
    title('Candidate studs (binary)');

    subplot(1, 3, 3);
    imshow(I);
    hold on;
    if any(studMask(:))
        visboundaries(studMask, 'Color', 'g', 'LineWidth', 0.9);
    end
    hold off;

    if isStudded
        labelStr = 'STUDDED TIRE';
    else
        labelStr = 'NON-STUDDED TIRE';
    end
    title(sprintf('%s (studs: %d | dens: %.2e)', labelStr, studCount, studDensity));

    drawnow;
    outPng = fullfile(pwd, sprintf('Figure_%d.png', i));
    saveas(fig, outPng);
    fprintf('%s -> %s | Count: %d | Density: %.2e | Saved: %s\n', ...
        filePath, labelStr, studCount, studDensity, outPng);
end