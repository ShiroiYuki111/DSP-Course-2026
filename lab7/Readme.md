# Gaussian Noise Denoising: Adaptive Wiener vs. DnCNN

## Overview
This lab models additive white Gaussian noise on `cameraman.tif` in MATLAB, compares a traditional adaptive spatial filter (`wiener2`) against a pre-trained deep learning denoising network (`denoisingNetwork('DnCNN')`), and evaluates results quantitatively using **MSE**, **PSNR**, and **SSIM**.

---

## Section Breakdown & Results

### 1. Setup: Load Image and Add Gaussian Noise
- Loaded `cameraman.tif` as a normalized double-precision grayscale image (`im2double`) and added zero-mean additive white Gaussian noise (`noiseSigma = 0.04`, variance `noiseSigma^2 = 0.0016`) using `imnoise`.
- Adds continuous random intensity variations across the image while keeping structural layout intact.

![Gaussian Noise Denoising Comparison](Figure_1.png)

---

### 2. Traditional Filter (Adaptive Wiener Filter)
- Applied `wiener2(noisyImage, [5 5], noiseSigma^2)` using a `5 x 5` local neighborhood and the known noise variance.
- Estimates local mean and variance within each window to smooth flat noisy regions while reducing smoothing across higher-variance edge regions.

---

### 3. AI Filter (Pre-Trained DnCNN)
- Loaded MATLAB's pre-trained residual denoising convolutional neural network (`denoisingNetwork('DnCNN')`) and applied `denoiseImage(noisyImage, net)`.
- Learns multi-scale spatial features and residual noise patterns directly from training data to separate noise from true image structure.

---

### 4. Quantitative Evaluation (MSE, PSNR, and SSIM)
- Computed **MSE** (`immse`, lower is better), **PSNR** (`psnr`, higher dB is better), and **SSIM** (`ssim`, closer to `1` is better) for the noisy image, Wiener-filtered output, and DnCNN-filtered output against `originalImage`.

---

## Visual Observation & Key Takeaways

- **Wiener vs. DnCNN:** While `wiener2` noticeably reduces Gaussian noise compared to the raw noisy image, **DnCNN** typically achieves lower MSE, higher PSNR, and higher SSIM because its learned convolutional layers preserve fine textures and sharp edges more cleanly than local statistical windowing alone.
- **Traditional Filters (Mean, Median, Gaussian):**
  - *Mean / Gaussian blur* smooth noise uniformly or with a fixed bell kernel, but tend to soften edges and fine detail as smoothing increases.
  - *Median filter* excels at impulse ("salt-and-pepper") noise rather than continuous Gaussian noise.
  - *Wiener filter* adapts locally to variance, outperforming fixed blur on Gaussian noise while still remaining bounded by local window assumptions compared to a trained DnCNN model.
