# Lecture 03 Assignment: Discrete-Time Signal Operations and Convolution

## Questions & Observations

### 1. Which operation changed the signal amplitude?
Multiplying the measured signal by `2` (`scaled = 2 * measured`) in Task 1 directly scaled the amplitude of both the underlying sine wave and the additive noise by a factor of two, as seen in `signal_operations.png` where the peaks and troughs reach roughly twice the vertical range of the original noisy signal. Shifting the signal by 5 samples in Task 2 and applying normalized moving-average filters (`ones(1,N)/N`) in Tasks 3 and 4 do not intentionally amplify the signal (though heavy smoothing can slightly attenuate peaks).

### 2. How did the five-sample delay change the signal?
Prepending five zeros (`[zeros(1, delay), measured]`) shifted the signal to the right along the sample index axis by 5 samples and increased the total vector length from 101 to 106 samples. The shape of the waveform itself remained identical, starting from zero for `n = 0..4` before the original samples appeared starting at `n = 5`. In a real system, a delay like this can come from propagation time, sensor/ADC conversion time, buffering, or communication latency.

### 3. What does the impulse response $h[n]$ represent?
The impulse response $h[n]$ is the output of a linear time-invariant (LTI) system when given a unit impulse input $\delta[n]$. For a moving-average filter of length $M$, $h[n] = \frac{1}{M}$ for $0 \le n < M$ (and $0$ elsewhere), which defines the weighting applied to the current and recent input samples during filtering.

### 4. How did convolution change the noisy signal?
Using `conv(measured, h5, 'same')` computed a local weighted average of neighboring samples around each index `n` while keeping the output vector length equal to `measured` (101 samples). Because random zero-mean noise fluctuates rapidly up and down from sample to sample, averaging neighboring points cancels out some of those quick oscillations and produces a smoother curve in `noise_filtering.png`.

### 5. What differences did you observe between the 5-point and 15-point filters?
In `filter_comparison.png`, the 5-point moving-average filter tracks the clean sine wave more closely at the peaks and troughs while still leaving noticeable small ripples/noise. The 15-point moving-average filter produces a much smoother curve with smaller high-frequency jitter, but its peaks and valleys are noticeably flatter/lower than the clean signal.

### 6. Which filter removed more noise?
The 15-point moving-average filter removed more rapid noise variation because it averages over 15 consecutive samples rather than 5, giving a stronger low-pass smoothing effect across the plot in `filter_comparison.png`.

### 7. Did the longer filter remove or distort useful signal information?
Yes—averaging across 15 samples at `0.1*pi*n` spans a wider portion of each oscillation cycle, which slightly flattens/attenuates the sinusoidal peaks and troughs and introduces edge effects near the start and end of the signal when using `'same'`.

### 8. Which filter would you recommend for this signal? Explain your decision.
For this signal (`sin(0.1*pi*n)` with `0.4*randn`), the **5-point moving-average filter** is the better balance because it reduces much of the rough noise in `noise_filtering.png` without flattening the sinusoidal peaks as heavily as the 15-point filter does in `filter_comparison.png`.

### 9. Give one real engineering application for moving-average filtering.
One common engineering application is smoothing noisy sensor measurements—such as temperature, accelerometer, or biomedical/IoT telemetry readings—before logging or feeding values into a control loop.

## AI Usage

Tool used: Gemini
How I used it: Drafted the MATLAB implementation for Tasks 1–4 and structured initial answers for the README questions.
What I verified or changed: Ran `Lecture03_convolution.m` in MATLAB, inspected `signal_operations.png`, `noise_filtering.png`, and `filter_comparison.png`, and revised the explanations to match my observed plots.
