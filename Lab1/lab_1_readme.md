# Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)

## Overview
This lab explores digital images as two-dimensional discrete signals in MATLAB, covering bit-depth quantization, histogram analysis, linear contrast stretching, nonlinear gamma correction, and spatial sampling/aliasing.

---

## Section Breakdown & Results

### 0) Load and Inspect an Image
- Loaded `peppers.png` (`384 x 512`, `uint8`, pixel intensity range `[8, 255]`) and converted it to a single-channel grayscale luminance image using `rgb2gray`.

![Original RGB](screenshots/0a_original_rgb.jpg)
![Grayscale](screenshots/0b_grayscale.png)

---

### 1) Quantization and Dynamic Range
- Compared reduced amplitude bit-depths while keeping spatial dimensions unchanged:
  - **8-bit:** 256 levels (step size 1)
  - **6-bit:** 64 levels (step size 4)
  - **4-bit:** 16 levels (step size 16)
- Subtle step contours appear in smooth shaded regions (such as the backdrop and pepper surfaces) at 4-bit resolution.

![Quantization Comparison](screenshots/1_quantization.jpg)

---

### 2) Histogram and Contrast Stretching
- Plotted the original intensity histogram (`imhist`) and compared it against the contrast-stretched histogram after `imadjust(I, [0.2 0.8], [0 1])`.
- Clipping below `0.2` and above `0.8` creates heavy spikes near `0` and `255` with visible spacing between stretched bins, boosting mid-range contrast while clipping shadow and highlight detail.

![Histograms](screenshots/2a_histograms.png)
![Original, Normalized, and Contrast-Stretched](screenshots/2b_contrast_stretch.jpg)

---

### 3) Gamma Correction (Nonlinear Amplitude Scaling)
- Applied nonlinear power-law intensity scaling ($I_{\text{out}} = I_{\text{in}}^{\gamma}$) via `imadjust`:
  - **$\gamma = 0.6$:** Brightens shadows and midtones while preserving highlight roll-off.
  - **$\gamma = 1.6$:** Darkens midtones and deepens shadows.

![Gamma Correction](screenshots/3_gamma.jpg)

---

### 4) Sampling and Aliasing
- Downsampled the grayscale image to `0.1x` scale using `'nearest'` interpolation and upscaled it back to original dimensions using `'nearest'`.
- Aggressive downsampling without anti-aliasing removes fine spatial detail and produces blocky pixelation and jagged edges upon upscaling.

![Sampling and Aliasing](screenshots/4_aliasing.png)

---

## Reflections

1. **Bit-Depth and Visible Banding / Posterization**  
   Lowering bit-depth increases the quantization step size (from `1` in 8-bit to `16` in 4-bit). Smooth gradients—such as curved surfaces and shaded fabric—lose intermediate gray levels and break into visible steps or bands (**posterization** / **false contouring**), most noticeable at 4-bit.

2. **Contrast Stretching: Histogram and Detail Visibility**  
   Stretching `[0.2, 0.8]` to `[0, 1]` spreads mid-range histogram bins across a wider range (creating spacing/combing) while clipping intensities outside `[0.2, 0.8]` into pile-up spikes at `0` and `255`. Mid-range details gain contrast, whereas dark shadow folds and bright highlights lose detail due to clipping.

3. **Aggressive Downsampling and Aliasing (Nyquist Criterion)**  
   By the **Nyquist–Shannon sampling theorem**, a signal must be sampled at more than twice its highest spatial frequency ($f_s > 2f_{\max}$) to avoid aliasing. Downsampling to `0.1x` reduces the spatial sampling rate tenfold per axis, causing spatial frequencies above the new Nyquist limit to fold back as **aliasing**—resulting in jagged staircase edges, loss of fine detail, and moiré patterns on high-frequency textures.
```[cite: 13, 14, 15, 16, 17, 18, 19]

Place those 7 files inside a `screenshots/` folder in your repository root so all relative image links render on GitHub[cite: 13, 14, 15, 16, 17, 18, 19].
