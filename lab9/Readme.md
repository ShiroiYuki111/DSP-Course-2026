
# Tire Stud Detection Using Image Preprocessing & Connected Components

## Overview
This assignment implements a MATLAB computer vision script (`tire_stud_detector.m`) that detects metal tire studs across `studded_tire.jpeg` and `summer_tire.jpg` using grayscale intensity thresholding, morphological operations, top-hat filtering, connected-component analysis (`bwconncomp` and `regionprops`), and shape/size filtering to classify each image as **STUDDED TIRE** or **NON-STUDDED TIRE**.

---

## Section-by-Section Breakdown

### 1. Read and Resize
- Loads each input image (`studded_tire.jpeg` and `summer_tire.jpg`) using `imread` and scales it by `0.5` via `imresize` to speed up processing while preserving stud features.

### 2. Grayscale Conversion
- Converts RGB color images (`ndims(I) == 3`) to grayscale with `rgb2gray` and normalizes pixel values to `[0, 1]` using `im2double`.

### 3. Tire Mask Creation
- Thresholds dark/grey tire pixels against the bright background (`IgrayNorm < tireThresh`), applies morphological closing (`imclose`) and hole filling (`imfill`), and filters out small regions with `bwareaopen` to isolate the primary tire area.

### 4. Candidate Stud Extraction & Morphological Cleanup
- Smooths minor noise with `imgaussfilt`, applies a morphological top-hat filter (`imtophat`) inside `tireMask` to highlight small bright stud peaks over larger/flatter regions, thresholds candidate spots, and cleans small noise using `imopen` and `imfill`.

### 5. Connected Components, Shape Filtering & Classification
- Extracts connected regions via `bwconncomp` and measures `Area`, `Perimeter`, and `Eccentricity` using `regionprops`.
- Computes circularity ($\frac{4\pi \cdot \text{Area}}{\text{Perimeter}^2}$) and filters components by area, circularity, and eccentricity to build `studMask` and count valid studs (`studCount`).
- Computes stud density (`studCount / tireArea`) and classifies the image as **STUDDED TIRE** or **NON-STUDDED TIRE**.

### 6. Visualization & Saved Figures
- Displays a three-panel figure per image (**Input**, **Candidate studs (binary)**, and **Final detection overlay** with `visboundaries`) and saves the outputs as `Figure_1.png` and `Figure_2.png`.

---

## Results

### Studded Tire (`studded_tire.jpeg`)
![Studded Tire Detection Result](Detection_studded_tire.png)

### Non-Studded Tire (`summer_tire.jpg`)
![Non-Studded Tire Detection Result](Detection_summer_tire.png)

---

## Repository Contents
- `tire_stud_detector.m` — Complete MATLAB detection and classification script.
- `studded_tire.jpeg` — Input image of a studded tire.
- `summer_tire.jpg` — Input image of a non-studded tire.
- `Figure_1.png` — Output figure for `studded_tire.jpeg`.
- `Figure_2.png` — Output figure for `summer_tire.jpg`.
- `README.md` — Assignment documentation and results summary.
