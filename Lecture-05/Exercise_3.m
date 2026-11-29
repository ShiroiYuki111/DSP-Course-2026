clear; close all; clc;

d = 1;
f1 = 15;
f2 = 13.2 + 0.17*d;
fs = 200;

fprintf('Using d = %d -> f2 = %.2f Hz\n', d, f2);

% Helper function for single-sided amplitude spectrum
compute_single_sided = @(sig, sample_rate, nfft) deal( ...
    sample_rate*(0:nfft/2)/nfft, ...
    [abs(fft(sig, nfft)/length(sig)); zeros(0,1)] );

% 1) One-second recording (T = 1 s)
T1 = 1;
t1 = 0:1/fs:T1-1/fs;
x1 = 0.8*sin(2*pi*f1*t1) + 0.4*sin(2*pi*f2*t1);
N1 = length(x1);
Y1 = fft(x1);
P1_1s = abs(Y1/N1);
P1_1s = P1_1s(1:N1/2+1);
P1_1s(2:end-1) = 2*P1_1s(2:end-1);
f_1s = fs*(0:N1/2)/N1;

% 2) Four-second recording (T = 4 s)
T4 = 4;
t4 = 0:1/fs:T4-1/fs;
x4 = 0.8*sin(2*pi*f1*t4) + 0.4*sin(2*pi*f2*t4);
N4 = length(x4);
Y4 = fft(x4);
P1_4s = abs(Y4/N4);
P1_4s = P1_4s(1:N4/2+1);
P1_4s(2:end-1) = 2*P1_4s(2:end-1);
f_4s = fs*(0:N4/2)/N4;

% 3) Zero-padded 1-second recording (nfft = 4 * length(x1))
nfft_zp = 4 * N1;
Yzp = fft(x1, nfft_zp);
P1_zp = abs(Yzp/N1);
P1_zp = P1_zp(1:nfft_zp/2+1);
P1_zp(2:end-1) = 2*P1_zp(2:end-1);
f_zp = fs*(0:nfft_zp/2)/nfft_zp;

fprintf('Bin spacing: 1s = %.4f Hz | 4s = %.4f Hz | 1s zero-padded (4x) = %.4f Hz\n', ...
    fs/N1, fs/N4, fs/nfft_zp);

% Combined comparison figure saved to exercise-3/leakage-comparison.png
figure('Name', 'Exercise 3: Spectral Leakage & Zero Padding', 'Position', [100, 100, 950, 800]);

subplot(3, 1, 1);
plot(f_1s, P1_1s, '-o', 'MarkerSize', 3, 'LineWidth', 1.2);
grid on;
xlim([5, 50]);
xlabel('Frequency (Hz)');
ylabel('Amplitude');
title(sprintf('1-Second Recording (df = %.2f Hz, f_2 = %.2f Hz)', fs/N1, f2));
legend('1s FFT');

subplot(3, 1, 2);
plot(f_4s, P1_4s, 'm', 'LineWidth', 1.3);
grid on;
xlim([5, 50]);
xlabel('Frequency (Hz)');
ylabel('Amplitude');
title(sprintf('4-Second Recording (df = %.2f Hz, f_2 = %.2f Hz)', fs/N4, f2));
legend('4s FFT');

subplot(3, 1, 3);
plot(f_zp, P1_zp, 'r', 'LineWidth', 1.3);
grid on;
xlim([5, 50]);
xlabel('Frequency (Hz)');
ylabel('Amplitude');
title(sprintf('1-Second Zero-Padded 4x (NFFT = %d, df = %.2f Hz)', nfft_zp, fs/nfft_zp));
legend('1s Zero-Padded FFT');

sgtitle('Exercise 3: Spectral Leakage, Record Length, and Zero-Padding');
saveas(gcf, 'leakage-comparison.png');
