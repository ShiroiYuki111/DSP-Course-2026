# Lab 2: 2D Convolution & FIR Filters (Blur, Sharpen, Edges)

## Overview
This lab explores two-dimensional spatial filtering, impulse responses, separable FIR filters, edge detection, correlation vs. convolution, and boundary handling in MATLAB.

---

## Section Breakdown & Results

### 1) Delta Image & Impulse Response
- Constructed a `101 x 101` discrete unit impulse $\delta[m, n]$ centered at `(51, 51)` and convolved it with a `3 x 3` averaging kernel (`ones(3,3)/9`) using `conv2(..., 'same')`.
- The resulting output visualizes the kernel's impulse response $h[m, n]$ directly as a `3 x 3` block of weight `1/9` (`~0.1111`) at the center.

![Impulse response of 3x3 average](Figure_5.png)

---

### 2) Low-Pass: Box vs. Gaussian, Separability
- Compared low-pass smoothing using a `3 x 3` box filter (`1/9`), a `7 x 7` box filter (`1/49`), and a `7 x 7` separable 2D Gaussian filter (`h_gauss = g1d'*g1d`, `sigma = 1.2`) applied with `'replicate'` boundary padding.
- Larger kernels increase smoothing, while the separable Gaussian provides smoother roll-off without harsh rectangular box weighting.

![Original | Box 3x3 | Box 7x7 | Gaussian (separable)](Figure_4.png)

---

### 3) Unsharp Masking (Sharpen)
- Computed a low-pass blurred image (`I_blur`), extracted high-frequency detail via `mask = I - I_blur`, and added a scaled residual (`I + gain*mask`, `gain = 1.0`) clamped to `[0, 1]`.
- Enhancing high-frequency components sharpens edges and fine textures relative to the original and blurred versions.

![Original | Blur | High-freq mask | Sharpened](Figure_3.png)

---

### 4) Edges: Sobel & Laplacian
- Computed first-derivative horizontal and vertical gradients (`Gx`, `Gy`) using Sobel filters and combined them into gradient magnitude `hypot(Gx, Gy)`.
- Computed a second-derivative edge response using `fspecial('laplacian', 0.2)`.

![Sobel Gx | Sobel Gy | Gradient magnitude | Laplacian](Figure_2.png)

---

### 5) Correlation vs. Convolution (Kernel Flip)
- Compared `conv2(I, h_box3, 'same')` against `imfilter(I, h_box3, 'conv', 'same')` and checked `max(abs(C1(:) - C2(:)))`.
- Because `h_box3` is spatially symmetric, flipping the kernel for true convolution yields the same result as correlation (up to floating-point precision).

---

### 6) Boundary Handling
- Filtered `I` with `h_box7` using `'replicate'`, `'symmetric'`, and `'circular'` boundary modes.
- Each mode handles out-of-bounds pixels around borders and corners differently, affecting edge transitions and wrap-around behavior.

![Boundary: replicate | symmetric | circular](Figure_1.png)

---

## Reflections

1. **Why is Gaussian preferred over large box LP?**  
   A large box filter has sharp spatial edges and a sinc-like frequency response with pronounced side lobes and sign reversals, which can introduce ringing or blocky smoothing. A Gaussian filter has a smooth bell profile in both spatial and frequency domains with non-negative weights, producing cleaner, more natural low-pass smoothing.

2. **What does separability do for computational cost?**  
   A separable $M \times N$ kernel factored into two 1D passes reduces per-pixel multiply-accumulate operations from $M \cdot N$ to $M + N$ (from $O(K^2)$ to $O(2K)$ for a $K \times K$ kernel). For a `7 x 7` filter, operations per pixel drop from `49` to `14` (`3.5x` fewer operations).

3. **How do boundary modes change corners/edges?**  
   At image borders and corners, filter windows extend past the image matrix:
   - `'replicate'` extends edge/corner pixel values outward, avoiding dark zero-padding borders while stretching edge intensities along the margin.
   - `'symmetric'` reflects pixel values across the boundary, keeping transitions continuous across edges and corners.
   - `'circular'` wraps pixels periodically from the opposite side, which can introduce artificial jumps or streaks near borders/corners if opposite sides differ in brightness.
