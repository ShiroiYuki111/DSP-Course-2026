# Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)

## Overview
This repository contains the MATLAB implementation and visual results for Lab 1, exploring digital images as two-dimensional discrete signals. The experiments cover bit-depth quantization, histogram analysis, linear contrast stretching, nonlinear gamma correction, and spatial sampling/aliasing.

---

## Section Breakdown & Results

### 0) Load and Inspect an Image
- Loaded the reference image `peppers.png` (`384 x 512`, `uint8`, intensity range `[8, 255]`) and converted it to a single-channel grayscale luminance image using `rgb2gray`.

![Original RGB](screenshots/0a_original_rgb.png)
![Grayscale](screenshots/0b_grayscale.png)

---

### 1) Quantization and Dynamic Range
- Simulated reduced bit-depths by quantizing pixel intensities into fewer discrete levels while keeping spatial dimensions unchanged:
  - **8-bit:** 256 levels (step size 1)
  - **6-bit:** 64 levels (step size 4)
  - **4-bit:** 16 levels (step size 16)
- Visible step contours appear across smooth shaded regions (such as the backdrop and curved pepper surfaces) at 4-bit resolution.

![Quantization Comparison](screenshots/1_quantization.png)

---

### 2) Histogram and Contrast Stretching
- Plotted the original grayscale histogram (`imhist`) and compared it against the stretched histogram after applying `imadjust(I, [0.2 0.8], [0 1])`.
- Stretching `[0.2, 0.8]` across `[0, 1]` increases mid-tone contrast while clipping pixel intensities below `0.2` (to `0`) and above `0.8` (to `255`), creating boundary spikes and spaced-out histogram bins.

![Histograms](screenshots/2a_histograms.png)
![Original, Normalized, and Contrast-Stretched](screenshots/2b_contrast_stretch.png)

---

### 3) Gamma Correction (Nonlinear Amplitude Scaling)
- Applied nonlinear power-law remapping ($I_{\text{out}} = I_{\text{in}}^{\gamma}$) via `imadjust`:
  - **$\gamma = 0.6$ ($\gamma < 1$):** Expands dark tones and brightens midtones.
  - **$\gamma = 1.6$ ($\gamma > 1$):** Compresses dark tones and darkens midtones.

![Gamma Correction](screenshots/3_gamma.png)

---

### 4) Sampling and Aliasing
- Downsampled the grayscale image to `10%` of its original resolution (`scale = 0.1`) using `'nearest'` interpolation, then upscaled it back to `384 x 512` using `'nearest'`.
- Aggressive downsampling without anti-aliasing discards high spatial frequencies, resulting in blocky pixelation and jagged edges upon upscaling.

![Sampling and Aliasing](screenshots/4_aliasing.png)

---

## Reflections

1. **Bit-Depth and Visible Banding / Posterization**  
   Lowering bit-depth increases the quantization step size (from `1` in 8-bit to `16` in 4-bit). Smooth tonal gradients lose intermediate intensity levels and collapse into distinct flat steps or contours (**posterization** / **false contouring**), most noticeable in the 4-bit image.

2. **Contrast Stretching: Histogram and Detail Visibility**  
   Mapping `[0.2, 0.8]` to `[0, 1]` spreads mid-range histogram bins wider across the full dynamic range (producing comb-like gaps between discrete bins) while piling clipped pixels into spikes at `0` and `255`. Mid-range details gain contrast and become easier to distinguish, whereas fine details in deep shadows (`< 0.2`) and bright highlights (`> 0.8`) are lost due to clipping.

3. **Aggressive Downsampling and Aliasing (Nyquist Criterion)**  
   According to the **Nyquist-Shannon sampling theorem**, a signal must be sampled at more than twice its highest spatial frequency ($f_s > 2f_{\max}$) to avoid aliasing. Downsampling to `0.1x` reduces the effective spatial sampling rate by a factor of 10 in each dimension, pushing sharp edges and fine textures past the Nyquist limit and producing blocky, jagged aliasing artifacts when upscaled.