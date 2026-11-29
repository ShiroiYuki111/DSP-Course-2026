clear; close all; clc;

%% Check MATLAB Version and Signal Processing Toolbox Availability
fprintf('MATLAB Version: %s\n', version);
hasSPT = license('test', 'Signal_Toolbox') && ~isempty(ver('signal'));
fprintf('Signal Processing Toolbox available: %d\n\n', hasSPT);

%% ========================================================================
%  PART A: Filter a Synthetic Sensor Signal (FIR vs. IIR Low-Pass)
%  ========================================================================
Fs = 1000;
t = (0:1/Fs:2-1/Fs)';
rng(7);

clean = sin(2*pi*5*t) + 0.35*sin(2*pi*12*t);
noise = 0.35*sin(2*pi*50*t) + 0.20*sin(2*pi*137*t) + 0.25*randn(size(t));
x = clean + noise;

% Design 20 Hz low-pass filters: Order-60 FIR (61 taps) and 4th-order Butterworth IIR
fc = 20;
bFIR = fir1(60, fc/(Fs/2), 'low');
[bIIR, aIIR] = butter(4, fc/(Fs/2), 'low');

% Zero-phase offline filtering
yFIR = filtfilt(bFIR, 1, x);
yIIR = filtfilt(bIIR, aIIR, x);

% --- Figure 1: Sensor Time-Domain Comparison (0.2 s section) ---
idxZoom = (t >= 0.4) & (t <= 0.6); % 0.2 s interior window to avoid boundary startup

figure('Name', 'Fig 1: Sensor Time-Domain Comparison', 'Position', [80, 80, 950, 460]);
plot(t(idxZoom), x(idxZoom), 'Color', [0.75 0.75 0.75], 'LineWidth', 1.0); hold on;
plot(t(idxZoom), clean(idxZoom), 'k', 'LineWidth', 1.8);
plot(t(idxZoom), yFIR(idxZoom), 'b--', 'LineWidth', 1.5);
plot(t(idxZoom), yIIR(idxZoom), 'r-.', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('Part A: Sensor Signal Time-Domain Comparison (0.4 s to 0.6 s)');
legend('Noisy Input', 'Clean Reference', 'FIR Output (Order 60)', 'IIR Butterworth Output (Order 4)');
saveas(gcf, 'sensor_time_comparison.png');

% --- Figure 2: Filter Magnitude Responses (freqz) ---
[HFIR, fVec] = freqz(bFIR, 1, 2048, Fs);
[HIIR, ~]    = freqz(bIIR, aIIR, 2048, Fs);

figure('Name', 'Fig 2: Sensor Filter Frequency Responses', 'Position', [100, 100, 950, 460]);
plot(fVec, 20*log10(abs(HFIR) + eps), 'b', 'LineWidth', 1.5); hold on;
plot(fVec, 20*log10(abs(HIIR) + eps), 'r', 'LineWidth', 1.5);
xline(fc, 'k--', 'LineWidth', 1.3);
yline(-3, 'g:', 'LineWidth', 1.2);
grid on;
xlim([0, 200]);
ylim([-100, 5]);
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('Part A: Magnitude Responses of 20 Hz Low-Pass FIR vs. IIR Filters');
legend('FIR (Order 60, 61 taps)', 'Butterworth IIR (Order 4)', 'Cutoff f_c = 20 Hz', '-3 dB Reference', 'Location', 'SouthWest');
saveas(gcf, 'sensor_frequency_responses.png');

% --- Figure 3: Single-Sided Amplitude Spectra ---
N = length(x);
fSpec = Fs*(0:N/2)/N;

getSingleSided = @(sig) dealSingleSided(sig, N);

P1_noisy = getSingleSided(x);
P1_FIR   = getSingleSided(yFIR);
P1_IIR   = getSingleSided(yIIR);

figure('Name', 'Fig 3: Sensor Amplitude Spectra', 'Position', [120, 120, 950, 480]);
plot(fSpec, P1_noisy, 'Color', [0.65 0.65 0.65], 'LineWidth', 1.1); hold on;
plot(fSpec, P1_FIR, 'b', 'LineWidth', 1.4);
plot(fSpec, P1_IIR, 'r--', 'LineWidth', 1.4);
grid on;
xlim([0, 160]);
xlabel('Frequency (Hz)');
ylabel('Single-Sided Amplitude');
title('Part A: Single-Sided Amplitude Spectra (5, 12, 50, and 137 Hz)');
legend('Noisy Input', 'FIR Output', 'IIR Output');
saveas(gcf, 'sensor_spectra.png');

% --- RMSE Calculation & Console Table ---
rmseNoisy = sqrt(mean((x - clean).^2));
rmseFIR   = sqrt(mean((yFIR - clean).^2));
rmseIIR   = sqrt(mean((yIIR - clean).^2));

fprintf('=== Part A: RMSE Against Known Clean Signal ===\n');
fprintf('%-25s | %.6f\n', 'Noisy Input RMSE', rmseNoisy);
fprintf('%-25s | %.6f\n', 'FIR (Order 60) RMSE', rmseFIR);
fprintf('%-25s | %.6f\n\n', 'IIR (Order 4) RMSE', rmseIIR);

% Print spectral amplitudes at 5, 12, 50, and 137 Hz
targetFreqs = [5, 12, 50, 137];
fprintf('=== Part A: Spectral Amplitudes at Target Frequencies ===\n');
fprintf('Freq (Hz) | Noisy    | FIR      | IIR\n');
for k = 1:length(targetFreqs)
    [~, idxF] = min(abs(fSpec - targetFreqs(k)));
    fprintf('%9d | %8.4f | %8.4f | %8.4f\n', targetFreqs(k), P1_noisy(idxF), P1_FIR(idxF), P1_IIR(idxF));
end
fprintf('\n');

%% ========================================================================
%  PART B: Reduce a 50 Hz Hum in Audio (Narrow vs. Wide Band-Stop)
%  ========================================================================
load handel % provides y and Fs
xClean = y(:);
assert(Fs > 102, 'Sample rate must exceed 102 Hz to represent 50 Hz.');

tAudio = (0:numel(xClean)-1)'/Fs;
humAmp = 0.15;
xHum = xClean + humAmp*sin(2*pi*50*tAudio);

% Narrow band-stop filter: 49-51 Hz (2nd-order Butterworth -> 4th-order total in band-stop)
[bN, aN] = butter(2, [49 51]/(Fs/2), 'stop');
yAudioNarrow = filtfilt(bN, aN, xHum);

% Wide band-stop filter: 45-55 Hz for comparison
[bW, aW] = butter(2, [45 55]/(Fs/2), 'stop');
yAudioWide = filtfilt(bW, aW, xHum);

% --- Figure 4: Audio Waveform Comparison (0.1 s section) ---
idxAudio = (tAudio >= 1.0) & (tAudio <= 1.1);

figure('Name', 'Fig 4: Audio Waveform Comparison', 'Position', [140, 140, 950, 520]);
subplot(3, 1, 1);
plot(tAudio(idxAudio), xClean(idxAudio), 'k', 'LineWidth', 1.1);
grid on; ylim([-1, 1]);
ylabel('Amplitude');
title('Clean Audio (Handel Excerpt, 1.0 s - 1.1 s)');

subplot(3, 1, 2);
plot(tAudio(idxAudio), xHum(idxAudio), 'Color', [0.85 0.33 0.10], 'LineWidth', 1.1);
grid on; ylim([-1, 1]);
ylabel('Amplitude');
title('Hum-Added Audio (+0.15 sin(2\pi\cdot50t))');

subplot(3, 1, 3);
plot(tAudio(idxAudio), yAudioNarrow(idxAudio), 'b', 'LineWidth', 1.1);
grid on; ylim([-1, 1]);
xlabel('Time (s)');
ylabel('Amplitude');
title('Filtered Audio (49–51 Hz Narrow Band-Stop)');
saveas(gcf, 'audio_waveform_comparison.png');

% --- Figure 5: Audio Amplitude Spectra (Zoomed 0–250 Hz around 50 Hz) ---
Na = length(xClean);
fAudio = Fs*(0:floor(Na/2))/Na;

P1_aClean  = dealSingleSided(xClean, Na);
P1_aHum    = dealSingleSided(xHum, Na);
P1_aNarrow = dealSingleSided(yAudioNarrow, Na);
P1_aWide   = dealSingleSided(yAudioWide, Na);

figure('Name', 'Fig 5: Audio Spectra Around 50 Hz', 'Position', [160, 160, 950, 480]);
plot(fAudio, P1_aHum, 'Color', [0.85 0.33 0.10], 'LineWidth', 1.2); hold on;
plot(fAudio, P1_aClean, 'k', 'LineWidth', 1.3);
plot(fAudio, P1_aNarrow, 'b--', 'LineWidth', 1.3);
plot(fAudio, P1_aWide, 'g-.', 'LineWidth', 1.3);
xline(50, 'm:', 'LineWidth', 1.2);
grid on;
xlim([0, 200]);
xlabel('Frequency (Hz)');
ylabel('Single-Sided Amplitude');
title('Part B: Audio Amplitude Spectrum (Clean vs. 50 Hz Hum vs. Narrow/Wide Band-Stop)');
legend('Hum-Added Audio', 'Clean Audio', 'Narrow Notch (49–51 Hz)', 'Wide Notch (45–55 Hz)', '50 Hz Marker');
saveas(gcf, 'audio_spectrum_comparison.png');

% --- Optional Figure 6: Notch Filter Frequency Responses ---
[HN, fNotch] = freqz(bN, aN, 4096, Fs);
[HW, ~]      = freqz(bW, aW, 4096, Fs);

figure('Name', 'Fig 6: Band-Stop Filter Frequency Responses', 'Position', [180, 180, 950, 440]);
plot(fNotch, 20*log10(abs(HN) + eps), 'b', 'LineWidth', 1.5); hold on;
plot(fNotch, 20*log10(abs(HW) + eps), 'g--', 'LineWidth', 1.5);
xline(50, 'm:', 'LineWidth', 1.2);
grid on;
xlim([0, 150]);
ylim([-80, 5]);
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('Part B: Frequency Response of Narrow (49–51 Hz) vs. Wide (45–55 Hz) Band-Stop Filters');
legend('Narrow Band-Stop (49–51 Hz)', 'Wide Band-Stop (45–55 Hz)', '50 Hz Center', 'Location', 'SouthEast');
saveas(gcf, 'audio_notch_response.png');

% --- Measure 50 Hz Amplitude Before and After Filtering ---
[~, idx50] = min(abs(fAudio - 50));
amp50_clean  = P1_aClean(idx50);
amp50_hum    = P1_aHum(idx50);
amp50_narrow = P1_aNarrow(idx50);
amp50_wide   = P1_aWide(idx50);

% Attenuation from filter frequency response at 50 Hz
H50_narrow_dB = 20*log10(abs(freqz(bN, aN, [50 50], Fs)));
H50_wide_dB   = 20*log10(abs(freqz(bW, aW, [50 50], Fs)));

fprintf('=== Part B: 50 Hz Component Measurements (Fs = %d Hz) ===\n', Fs);
fprintf('FFT Bin Frequency Closest to 50 Hz: %.4f Hz\n', fAudio(idx50));
fprintf('50 Hz Amplitude - Clean:          %.5f\n', amp50_clean);
fprintf('50 Hz Amplitude - Hum-Added:      %.5f\n', amp50_hum);
fprintf('50 Hz Amplitude - Narrow (49-51): %.5f (Filter response at 50 Hz: %.2f dB)\n', amp50_narrow, H50_narrow_dB(1));
fprintf('50 Hz Amplitude - Wide (45-55):   %.5f (Filter response at 50 Hz: %.2f dB)\n\n', amp50_wide, H50_wide_dB(1));

% --- Playback Instructions (uncomment to listen sequentially) ---
% sound(xHum, Fs); pause(length(xHum)/Fs + 0.5);
% sound(yAudioNarrow, Fs); pause(length(yAudioNarrow)/Fs + 0.5);
% sound(yAudioWide, Fs);

%% Local Helper Function for Single-Sided Amplitude Spectrum
function P1 = dealSingleSided(sig, N)
    Y = fft(sig);
    P2 = abs(Y / N);
    P1 = P2(1:floor(N/2)+1);
    P1(2:end-1) = 2 * P1(2:end-1);
end