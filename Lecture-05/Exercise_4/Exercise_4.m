clear; close all; clc;

x = [1 1 1 1];
n = 0:length(x)-1;

% 1) DTFT at 1000 frequency values between -pi and pi
w = linspace(-pi, pi, 1000);
X_dtft = x * exp(-1j * (n.' * w));
mag_dtft = abs(X_dtft);

% 2) DFT using fft(x, 4) and fft(x, 64)
X_dft4 = fft(x, 4);
X_dft64 = fft(x, 64);

% Map DFT bin indices to [-pi, pi) for direct comparison with DTFT
w4 = mod((0:3) * (2*pi/4) + pi, 2*pi) - pi;
[w4_sorted, idx4] = sort(w4);
mag_dft4 = abs(X_dft4(idx4));

w64 = mod((0:63) * (2*pi/64) + pi, 2*pi) - pi;
[w64_sorted, idx64] = sort(w64);
mag_dft64 = abs(X_dft64(idx64));

% 3) Plot DTFT and DFT magnitudes
figure('Name', 'Exercise 4: DTFT vs DFT', 'Position', [100, 100, 950, 750]);

subplot(3, 1, 1);
plot(w, mag_dtft, 'b', 'LineWidth', 1.5);
grid on;
xlim([-pi, pi]);
xlabel('Angular frequency \omega (rad/sample)');
ylabel('Magnitude');
title('DTFT Magnitude (1000 points, -\pi \leq \omega \leq \pi)');
legend('|X(e^{j\omega})|');

subplot(3, 1, 2);
stem(w4_sorted, mag_dft4, 'r', 'LineWidth', 1.4, 'MarkerSize', 6);
grid on;
xlim([-pi, pi]);
xlabel('Angular frequency \omega (rad/sample)');
ylabel('Magnitude');
title('4-Point DFT Magnitude: fft(x, 4)');
legend('|DFT_4|');

subplot(3, 1, 3);
plot(w, mag_dtft, 'Color', [0.7 0.7 0.7], 'LineWidth', 1.2);
hold on;
stem(w64_sorted, mag_dft64, 'k.', 'MarkerSize', 10, 'LineWidth', 1.1);
grid on;
xlim([-pi, pi]);
xlabel('Angular frequency \omega (rad/sample)');
ylabel('Magnitude');
title('64-Point DFT Magnitude: fft(x, 64) Overlaid on DTFT');
legend('DTFT envelope', '64-point DFT samples');

sgtitle('Exercise 4: Comparison of DTFT and DFT for x = [1 1 1 1]');
saveas(gcf, 'dtft-dft-comparison.png');
