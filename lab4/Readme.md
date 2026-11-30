# Lab 4: Noise and Filtering

## Overview
This lab models additive Gaussian noise and salt-and-pepper impulse noise on a grayscale image in MATLAB, evaluates error using Mean-Square Error (MSE) and Signal-to-Noise Ratio (SNR), and compares linear filters (mean, Gaussian) against a non-linear filter (median).

---

## Section Breakdown & Results

### 1) Add Different Noise Types
- Added zero-mean Gaussian noise (`variance = 0.01`) to produce `I_gauss` and salt-and-pepper noise (`density = 0.05`) to produce `I_sp` on `peppers.png` (`im2double(rgb2gray(...))`).
- Gaussian noise adds continuous fine grain across all pixels, whereas salt-and-pepper noise replaces random pixels with extreme dark (`0`) or bright (`1`) impulses.

![Original | Gaussian noise | Salt & pepper noise](Figure_1.png)

---

### 2) Compute Quality Metrics (MSE & SNR)
- Calculated Mean-Square Error (`immse`) and Signal-to-Noise Ratio ($\text{SNR} = 10\log_{10}\frac{\sum I^2}{\sum (I - \hat{I})^2}$ in dB) for both noisy images relative to the clean reference `I`.
- Lower MSE and higher SNR indicate closer fidelity to the original signal.

---

### 3) Linear Filtering (Mean, Gaussian)
- Applied a `3 x 3` averaging filter (`fspecial('average', 3)`) to both noisy images and a `3 x 3` Gaussian filter (`fspecial('gaussian', [3 3], 0.7)`) to `I_gauss` using `'replicate'` boundary handling.
- Linear averaging computes a weighted/uniform local sum that smooths noise but also softens sharp transitions.

---

### 4) Non-Linear Filtering (Median)
- Applied a `3 x 3` median filter (`medfilt2(..., [3 3])`) to `I_gauss` and `I_sp`, selecting the middle sorted intensity value in each neighborhood.
- Compared `Avg vs Median` on salt-and-pepper noise (top row) and on Gaussian noise (bottom row).

![Top: Avg vs Median (S&P) | Bottom: Avg vs Median (Gaussian)](Figure_2.png)

---

### 5) Compare Metrics After Filtering
- Evaluated post-filtering MSE (`immse`) against the original image `I` for mean, median, and Gaussian filtering.
- The median filter substantially reduces salt-and-pepper MSE compared to mean filtering, while smoothing filters reduce Gaussian noise variance at the cost of slight edge softening.

---

## Reflections

1. **Which noise is best removed by median filter? Why?**  
   **Salt-and-pepper noise** is best removed by a median filter. Because salt-and-pepper impulses are sparse extreme values (`0` or `1`) surrounded by normal local intensities, sorting the neighborhood places impulse outliers at the ends rather than the middle—so picking the median rejects the spikes without dragging surrounding pixels toward extreme black or white.

2. **Why does linear filtering blur edges more?**  
   A linear filter computes a weighted average of neighboring pixels across edges. Because an edge contains a sharp intensity jump, averaging pixels from both sides blends high-intensity and low-intensity regions together, spreading the transition over more pixels and reducing edge sharpness (while non-linear median filtering preserves step edges better).

3. **How could we design adaptive filters to preserve detail?**  
   An adaptive filter adjusts its behavior based on local image statistics or noise detection—for example, switching between a light/no filter and stronger smoothing based on local variance or edge strength, or using an **adaptive median filter** that expands window size only when the center pixel looks like an impulse outlier and leaves clean/edge pixels untouched.
