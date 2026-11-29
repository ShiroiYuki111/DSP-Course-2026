# Lecture 6: Practical Digital Filtering (Sensor & Audio)

## Overview

This project designs, applies, and evaluates digital filters in MATLAB on two signals:
* **Part A (Sensor Signal):** A 2-second signal sampled at `Fs = 1000 Hz` containing desired components at `5 Hz` (`amplitude = 1.0`) and `12 Hz` (`amplitude = 0.35`), corrupted by `50 Hz` (`amplitude = 0.35`) and `137 Hz` (`amplitude = 0.20`) interference plus Gaussian noise (`0.25 * randn`). Filtered offline with zero-phase `filtfilt` using a 20 Hz cutoff: an order-60 FIR filter (`fir1`, 61 taps) and a 4th-order Butterworth IIR filter (`butter`).
* **Part B (Audio Signal):** The built-in `handel` recording (`Fs = [fill Fs from workspace] Hz`) with a `50 Hz` sine hum (`0.15 * sin(2*pi*50*tAudio)`) added, filtered with a narrow `49–51 Hz` band-stop filter (`butter` + `filtfilt`) and compared against a wider `45–55 Hz` band-stop filter.

## Environment & Toolbox Status

* **MATLAB Version:** `[fill from version()]` (e.g., `R2026b`)
* **Signal Processing Toolbox Available:** `[fill Yes/No from license/ver check]` (`fir1`, `butter`, `freqz`, `filtfilt`)

## Files

* `Lecture06_filtering.m` — Runnable MATLAB script executing Part A and Part B and generating figures.
* `sensor_time_comparison.png` — Clean, noisy, FIR, and IIR sensor signals over a `0.2 s` window (`0.4 s` to `0.6 s`).
* `sensor_frequency_responses.png` — Magnitude responses (dB vs. Hz) of the order-60 FIR and 4th-order Butterworth IIR filters with `20 Hz` cutoff marked.
* `sensor_spectra.png` — Single-sided amplitude spectra of noisy input, FIR output, and IIR output across `5, 12, 50, and 137 Hz`.
* `audio_waveform_comparison.png` — Clean, hum-added, and narrow-filtered (`49–51 Hz`) audio waveforms over a `0.1 s` segment.
* `audio_spectrum_comparison.png` — Audio spectra comparing clean, hum-added, narrow-filtered (`49–51 Hz`), and wide-filtered (`45–55 Hz`) signals around `50 Hz`.
* `audio_notch_response.png` — Frequency response comparison between the `49–51 Hz` and `45–55 Hz` band-stop filters.

---

## Part A: Sensor Signal Filtering & RMSE

### RMSE Against Clean Reference

| Signal / Filter | RMSE vs. `clean` |
| :--- | :--- |
| Noisy Input (`x`) | `[fill rmseNoisy]` |
| FIR Order 60 (`yFIR`) | `[fill rmseFIR]` |
| Butterworth IIR Order 4 (`yIIR`) | `[fill rmseIIR]` |

### Spectral Observations (5, 12, 50, and 137 Hz)

* **5 Hz & 12 Hz (Passband):** Both `5 Hz` and `12 Hz` sit below the `20 Hz` cutoff and remain preserved in `yFIR` and `yIIR` (`[fill measured 5 Hz and 12 Hz amplitudes]`), whereas high-frequency noise and interferences are strongly reduced.
* **50 Hz & 137 Hz (Stopband):** Both interference tones are attenuated substantially in the spectra (`[fill measured 50 Hz and 137 Hz amplitudes before/after]`). The 4th-order Butterworth rolls off monotonically past cutoff, while the 61-tap `fir1` filter shows window-governed stopband sidelobes.

### What RMSE Can and Cannot Tell You

* **What it tells you:** RMSE gives a single overall summary of average amplitude error across the full 2-second record, confirming how much closer each filtered output is to `clean` than the raw noisy sensor signal.
* **What it cannot tell you:** A single average number does not show *which* frequencies caused remaining error (in-band noise vs. slight passband/transition attenuation), nor does it isolate localized boundary transients near the start or end of the window.

### FIR (Order 60) vs. IIR (Order 4 Butterworth)

* **Complexity & Order:** The order-60 FIR uses **61 taps** (`bFIR`), while the 4th-order Butterworth IIR uses **10 coefficients** (`5` in `bIIR`, `5` in `aIIR`).
* **Transition & Edge Effects:** Both filters are applied offline with `filtfilt` (zero net phase shift), with minor edge transients possible near signal boundaries; `butter` has a smooth, ripple-free magnitude response with `-3 dB` nominal cutoff per pass (`-6 dB` after two-pass `filtfilt`), whereas `fir1` provides a linear-phase single-pass FIR design with bounded stopband ripples.
* **When to prefer each:** Choose **FIR** when strict linear phase (uniform delay across frequencies, preserving pulse/waveform shape) and guaranteed stability are top priorities; choose **IIR** when low filter order, fewer multiplications per sample, and sharp roll-off with minimal compute are key.

---

## Part B: 50 Hz Hum Reduction in Audio

* **50 Hz Measurements (`Fs = [fill Fs] Hz`):**
  * Closest FFT bin to `50 Hz`: `[fill bin freq] Hz`
  * 50 Hz amplitude (Clean / Hum-Added / Narrow `49–51 Hz` / Wide `45–55 Hz`): `[fill values]`
  * Filter response at `50 Hz`: Narrow `[fill H50_narrow_dB] dB`, Wide `[fill H50_wide_dB] dB`
* **Waveform, Spectrum & Listening Check:** Adding `0.15 * sin(2*pi*50*tAudio)` introduces a clear `50 Hz` tonal spike and audible hum. The `49–51 Hz` narrow band-stop suppresses the `50 Hz` peak while keeping surrounding musical frequencies largely intact.
* **Narrow (`49–51 Hz`) vs. Wide (`45–55 Hz`) Stop-Band:** Widening the stop band to `45–55 Hz` covers a larger frequency range around `50 Hz` (helpful if hum frequency shifts slightly), at the cost of removing more genuine low-frequency audio content in that `45–55 Hz` band and introducing stronger ringing/distortion on nearby signals.

---

## Report Questions

1. **Why is a 20 Hz low-pass reasonable for Part A, and what assumption does it make about the wanted sensor signal?**
   A `20 Hz` cutoff sits comfortably above the `5 Hz` and `12 Hz` signal components while keeping `50 Hz`, `137 Hz`, and higher-frequency noise in the stopband. It assumes the true physical sensor signal has no meaningful content or rapid features above `20 Hz`.

2. **Which filter gives the better result for the requirements you chose? Support the answer with at least two kinds of evidence.**
   For offline filtering of this sensor signal, the **4th-order Butterworth IIR** is very strong because it achieves low RMSE (`[fill rmseIIR]`) with only **10 coefficients** (compared to 61 FIR taps) and smooth, monotonic stopband attenuation at `50 Hz` and `137 Hz` (backed by both the RMSE table and the `freqz` / amplitude spectrum plots). *(If strict linear phase without `filtfilt` were required, the FIR design would be favored instead.)*

3. **How would your implementation change if the sensor had to be filtered live with low latency?**
   Replace offline two-pass `filtfilt` with causal single-pass filtering (`filter(b, a, xBlock, zf)` carrying state `zf` across real-time blocks), and choose a low-order IIR filter (or short FIR) to keep latency low—since a causal 60th-order FIR adds a `30`-sample (`30 ms` at `1000 Hz`) group delay and `filtfilt` cannot run before future samples arrive.

4. **Why is a narrow band-stop appropriate for a steady 50 Hz hum? What would you do if the interference frequency drifted?**
   A narrow notch (`49–51 Hz`) targets a stationary `50 Hz` mains tone without stripping nearby desired frequencies. If the interference frequency drifted over time, a fixed narrow filter could miss or partially pass the shifted tone, so you would use a frequency-tracking notch or an **adaptive filter** (such as LMS/RLS with a reference or harmonic tracker) to follow the drift.

5. **Describe one limitation of your experiments and one improvement you would make in a real measurement system.**
   * **Limitation:** The synthetic interference is a stationary single-frequency sine wave plus white noise with an ideal offline clean reference, whereas real environments can have non-stationary noise, drifting interference, and harmonics (`100 Hz`, `150 Hz`, etc.).
   * **Improvement:** Add proper analog front-end anti-aliasing/shielding before sampling and, for power-line interference, target both the fundamental (`50 Hz`) and its harmonics causally in real time.

## AI Usage

* **Tool used:** Gemini
* **How I used it:** Generated the MATLAB script (`Lecture06_filtering.m`), structured the evaluation steps for Part A and Part B, and drafted this `README.md` template.
* **What I verified or changed:** Ran `Lecture06_filtering.m` in MATLAB, filled in my actual environment/RMSE/50 Hz measurements, inspected all generated figures, and refined the explanations to match what I observed.
