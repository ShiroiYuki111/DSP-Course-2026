# Lecture 5 Assignment: Fourier Series, DTFT, and DFT

## Exercise 1: Build a Square Wave from Harmonics

* **Prediction (before running MATLAB):** Adding odd harmonics (`k = 1, 3, 9, 25`) scaled by `1/k` with alternating/odd symmetry will gradually turn a single sine wave (`H = 1`) into a flatter top/bottom approximation of a square wave, with steeper transitions as `H` increases.
* **What changes as `H` increases:** From `H = 1` (pure sinusoid) to `H = 3`, `9`, and `25`, the flat plateaus become flatter and the rising/falling edges become steeper.
* **Near the sharp transitions:** Overshoot and ringing (the Gibbs phenomenon) remain visible right next to the jumps even as `H` reaches `25`, with tighter, higher-frequency oscillations crowded closer to each discontinuity rather than vanishing completely.

## Exercise 2: Find Two Frequencies with the FFT

* **Expected components (before running MATLAB):** `15 Hz` with amplitude `0.8`, and `40 Hz` with amplitude `0.4`.
* **Bin-spacing calculation:** With `fs = 200` Hz and `T = 1` s, the number of samples is `N = 200`, giving a frequency bin spacing of:
  $$\Delta f = \frac{f_s}{N} = \frac{200}{200} = 1\text{ Hz}$$
* **Comparison with measured spectrum:** Because `15 Hz` and `40 Hz` fall directly on integer frequency bins (`15` and `40` Hz) over an integer number of signal periods in 1 second, the single-sided amplitude spectrum shows sharp peaks right at `15 Hz` (amplitude `0.8`) and `40 Hz` (amplitude `0.4`) with negligible leakage into adjacent bins.

## Exercise 3: Investigate Spectral Leakage

* **Last digit `d` and `f2`:** `d = 5` , giving `f2 = 13.2 + 0.17*d = 13.20 Hz`.
* **Prediction (before running MATLAB):** Because `13.20 Hz` is not an integer multiple of the `1 Hz` bin spacing in a 1-second record, its energy will not land on a single bin and will spread ("leak") across neighboring bins around `13.2 Hz`.
* **1-second vs. 4-second recording:**
  * In the **1-second** recording (`N = 200`), bin spacing is `Δf = 200 / 200 = 1.0 Hz`, so `13.2 Hz` sits between bins `13 Hz` and `14 Hz`, causing noticeable spectral broadening/leakage around the peak.
  * In the **4-second** recording (`N = 800`), bin spacing shrinks to `Δf = 200 / 800 = 0.25 Hz` and `13.2 * 4 = 52.8` cycles (still non-integer, so leakage still exists), while the narrower main lobe and finer frequency grid resolve the peak more sharply than in the 1-second plot.
* **Zero-padding (`fft(x, 4*length(x))`):** Zero-padding increases the FFT length (`NFFT = 800` for the 1-second signal) and interpolates the spectrum onto a finer frequency grid (`Δf = 0.25 Hz`), making the curve look smoother. However, appending zeros adds **no new signal information**—it cannot improve true spectral resolution beyond the actual 1-second observation window.

## Exercise 4: Compare the DTFT and DFT

* **DTFT vs. DFT:** The DTFT is continuous and periodic in angular frequency $\omega$ (plotted here across 1000 points from $-\pi$ to $\pi$), whereas `fft(x, 4)` gives 4 discrete frequency samples and `fft(x, 64)` gives 64 discrete samples along that same spectral shape.
* **Effect of `fft(x, 64)`:** Using a 64-point FFT zero-pads the 4-sample sequence `x = [1 1 1 1]` with 60 zeros before taking the DFT, sampling the DTFT magnitude at 64 points instead of 4. It **does not** add new measured samples or new physical information to the original 4-sample sequence.
* **Zeros of the DTFT magnitude:** For $x[n] = 1$ over $n = 0, 1, 2, 3$, the DTFT magnitude is $|X(e^{j\omega})| = \left|\frac{\sin(2\omega)}{\sin(\omega/2)}\right|$, which equals zero at $\omega = \pm\frac{\pi}{2}$ (and $\omega = 0$ is excluded by `0/0` limit = `4`).

## AI Usage

* **Tool used:** Gemini
* **How I used it:** Generated starter MATLAB scripts for Exercises 1–4 and organized the structure of this `README.md`.
* **What I verified or changed:** Executed each script in MATLAB, set my own `d` value in Exercise 3, inspected all saved plots, and adjusted the explanations to match what I observed.
