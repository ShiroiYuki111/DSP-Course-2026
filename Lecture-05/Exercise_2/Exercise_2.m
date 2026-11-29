clear; close all; clc;

fs = 200;
T = 1;
t = 0:1/fs:T-1/fs;

f1_expected = 15; A1_expected = 0.8;
f2_expected = 40; A2_expected = 0.4;

x = A1_expected*sin(2*pi*f1_expected*t) + A2_expected*sin(2*pi*f2_expected*t);

N = length(x);
df = fs / N;
fprintf('N = %d samples, Frequency bin spacing df = fs/N = %.4f Hz\n', N, df);

% Figure 1: Time-domain signal
figure('Name', 'Exercise 2: Time Domain', 'Position', [100, 100, 900, 400]);
plot(t, x, 'b', 'LineWidth', 1.3);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('Exercise 2: Time-Domain Two-Tone Signal (15 Hz and 40 Hz)');
legend('x(t) = 0.8 sin(2\pi\cdot15t) + 0.4 sin(2\pi\cdot40t)');

% Single-sided amplitude spectrum via FFT
Y = fft(x);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f = fs*(0:N/2)/N;

% Verify peak frequencies and amplitudes
is_peak = [false, (P1(2:end-1) > P1(1:end-2)) & (P1(2:end-1) >= P1(3:end)), false];
peak_freqs = f(is_peak);
peak_amps = P1(is_peak);

for k = 1:length(peak_freqs)
    fprintf('Detected Peak %d: f = %.2f Hz, Amplitude = %.4f\n', k, peak_freqs(k), peak_amps(k));
end

% Figure 2: Single-sided amplitude spectrum
figure('Name', 'Exercise 2: Single-Sided Spectrum', 'Position', [120, 120, 900, 420]);
plot(f, P1, 'r', 'LineWidth', 1.5);
grid on;
xlim([0, fs/2]);
ylim([0, 1.0]);
xlabel('Frequency (Hz)');
ylabel('Amplitude');
title('Exercise 2: Single-Sided Amplitude Spectrum');
legend('|P_1(f)|');
saveas(gcf, 'two-frequency-spectrum.png');
% Find local maxima without Signal Processing Toolbox
is_peak = [false, (P1(2:end-1) > P1(1:end-2)) & (P1(2:end-1) >= P1(3:end)), false];
peak_freqs = f(is_peak);
peak_amps = P1(is_peak);

for k = 1:length(peak_freqs)
    fprintf('Detected Peak %d: f = %.2f Hz, Amplitude = %.4f\n', k, peak_freqs(k), peak_amps(k));
end
