# Lab 3: Frequency-Domain Filtering with fft2

## Overview
This lab explores 2D Discrete Fourier Transform (`fft2`) frequency-domain filtering in MATLAB, including log-magnitude spectrum visualization, ideal vs. Gaussian low-pass filtering, high-pass filtering via filter complement, and comparing spatial vs. frequency-domain smoothing.

---

## Section Breakdown & Results

### 1) Magnitude Spectrum (Log-Scale)
- Computed the 2D DFT via `fft2(I)`, centered zero-frequency with `fftshift`, and mapped magnitudes using `S = log(1 + abs(Fshift))`.
- Logarithmic scaling compresses the wide dynamic range of Fourier coefficients so both the dominant low-frequency center and fainter high-frequency details are visible.

![Image and Log-Magnitude Spectrum](Figure_1.png)

---

### 2) Ideal & Gaussian Low-Pass in Frequency
- Constructed a 2D frequency distance grid `D = sqrt(u.^2 + v.^2)` around the spectrum center.
- Defined a sharp circular **Ideal Low-Pass** filter (`H_ideal_LP`, cutoff `D0 = 40`) and a smooth **Gaussian Low-Pass** filter (`H_gauss_LP`, `sigma = 20`).

---

### 3) Apply LP Filters in Frequency Domain
- Multiplied the shifted spectrum by each filter transfer function, unshifted with `ifftshift`, and inverted via `ifft2` (taking `real(...)` to discard negligible numerical imaginary parts).
- The ideal low-pass filter exhibits ringing/oscillations near sharp edges, whereas the Gaussian low-pass produces smooth attenuation.

![Original | Ideal LP | Gaussian LP](Figure_2.png)

---

### 4) High-Pass via Complement
- Formed a Gaussian high-pass filter as `H_gauss_HP = 1 - H_gauss_LP`, filtered in the frequency domain, and normalized with `mat2gray`.
- High-pass filtering suppresses smooth low-frequency background regions and highlights edges and fine textures.

![Original | Gaussian High-pass result](Figure_3.png)

---

### 5) Compare Spatial vs. Frequency-Domain Gaussian LP
- Compared spatial filtering (`imfilter` with a `7 x 7` separable Gaussian of `sigma = 1.2` and `'replicate'` padding) against the frequency-domain Gaussian low-pass result (`sigma = 20` in frequency).
- Both perform Gaussian smoothing, with differences in blur strength governed by their respective spatial/frequency spread parameters and boundary treatment.

![Spatial Gaussian LP | Frequency-domain Gaussian LP](Figure_4.png)

---

## Reflections

1. **Why does ideal LP cause ringing (Gibbs phenomenon)?**  
   An ideal low-pass filter has a discontinuous rectangular/circular cutoff in the frequency domain, whose inverse transform is a 2D `sinc`-like spatial kernel with oscillatory side lobes and negative weights. Multiplying by a sharp cutoff truncates high-frequency components abruptly, producing ripples/ringing (**Gibbs phenomenon**) alongside sharp edges and high-contrast transitions.

2. **What does `fftshift` do visually?**  
   By default, `fft2` places the zero-frequency (DC) component at the top-left corner `(1, 1)` and high frequencies toward the corners/middle edges. `fftshift` swaps quadrants so the DC component sits at the center of the image and frequencies increase radially outward—making symmetry and low- vs. high-frequency distribution much easier to read visually.

3. **When is frequency-domain filtering computationally preferable?**  
   Direct 2D spatial convolution costs roughly $O(MNK^2)$ operations for an $M \times N$ image and a $K \times K$ kernel, whereas frequency-domain filtering via FFT costs $O(MN \log(MN))$. Frequency-domain filtering becomes computationally preferable when the spatial kernel is large (large $K$, or non-separable 2D kernels), where $\log_2(MN)$ is smaller than $K^2$.
