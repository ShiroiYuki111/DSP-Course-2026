# Lab 6: Mini Project – Your Image Pipeline

## Problem Statement
Real-world images often suffer from minor impulse/sensor noise, narrow effective mid-tone contrast, and high-frequency spatial detail that needs selective extraction or suppression. This mini project builds a five-stage DSP image processing pipeline in MATLAB that denoises the input image, stretches mid-range contrast, extracts clean structural edges, and examines circular low-pass filtering in the 2D frequency domain.

---

## Pipeline & Results

![Original | Denoised | Enhanced | Edges | LP result](Figure_1.png)

### Stage-by-Stage Breakdown & DSP Connection
1. **Image Acquisition & Grayscale Conversion (`rgb2gray`, `im2double`)**
   - Converts the input image to single-channel luminance in `[0, 1]` double precision so arithmetic, thresholding, and Fourier transforms operate without `uint8` overflow or clipping.
2. **Pre-processing – Noise Removal (`medfilt2(..., [3 3])`)**
   - Applies a non-linear `3 x 3` median filter to suppress isolated impulse spikes ("salt-and-pepper" / outlier pixels) while preserving sharp step transitions better than linear averaging.
3. **Contrast Enhancement (`imadjust(I_filt, [0.2 0.8], [0 1])`)**
   - Applies a piecewise-linear point operation that maps intensities in `[0.2, 0.8]` across `[0, 1]`, boosting mid-tone contrast while clipping extreme dark/bright tails.
4. **Feature Extraction – Edge Detection (`edge(I_enh, 'Canny', [0.1 0.25])`)**
   - High-frequency spatial transitions correspond to edges. Canny combines Gaussian smoothing, gradient magnitude/direction estimation, non-maximum suppression for single-pixel edge thinning, and dual-threshold hysteresis (`[0.1 0.25]`) to isolate coherent contours.
5. **Frequency-Domain Low-Pass Filtering (`fft2`, `fftshift`, `ifft2`)**
   - Transforms `I_enh` into the 2D spatial frequency domain, centers the DC component, multiplies element-wise by a circular low-pass mask (`radius < 60`), and transforms back via `ifft2` to attenuate high spatial frequencies.

---

## Report & Reflections

### 1) Processing Pipeline Summary
The pipeline runs sequentially from raw luminance conditioning (`I`) to non-linear denoising (`I_filt`), contrast stretching (`I_enh`), structural edge extraction (`edges`), and frequency-domain low-pass reconstruction (`I_lp`), displayed side-by-side in a `1 x 5` montage.

### 2) How Each Stage Relates to DSP Operations
- **Spatial & Non-linear Filtering:** `medfilt2` acts as a sliding-window non-linear rank filter that rejects localized outliers without linear cross-edge averaging.
- **Point / Amplitude Mapping:** `imadjust` reshapes signal amplitude dynamic range linearly over the chosen input interval.
- **Derivative & Frequency Analysis:** Edge detection targets high-frequency spatial derivatives, while `fft2` / `ifft2` implements 2D discrete Fourier analysis and frequency-selective multiplication corresponding to circular spatial filtering.

### 3) Limitations & Potential Improvements
- **Hard Frequency Cutoff (Ringing):** A sharp circular mask (`D < 60`) acts like an ideal low-pass filter and can introduce subtle ringing/Gibbs artifacts around strong edges; replacing it with a smooth Gaussian low-pass filter reduces ringing.
- **Fixed Thresholds & Contrast Window:** Hardcoded `[0.2 0.8]` contrast bounds and `[0.1 0.25]` Canny thresholds may over-clip or under-detect edges on images with different lighting or noise levels, which can be improved using histogram-adaptive bounds or parameter tuning per image.
- **Edge Branching vs. LP Branch:** Running Canny on `I_enh` and low-pass filtering in parallel is great for comparison, whereas for cleaner feature extraction a smoothed/denoised signal is often fed directly into the detector depending on the target task.
