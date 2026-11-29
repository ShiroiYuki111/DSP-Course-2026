clear; close all; clc;

t = linspace(-1, 1, 4000);
harmonics = [1, 3, 9, 25];

figure('Name', 'Exercise 1: Square Wave Harmonics', 'Position', [100, 100, 1000, 700]);

for idx = 1:length(harmonics)
    H = harmonics(idx);
    x = zeros(size(t));
    for k = 1:2:H
        x = x + (4/pi) * sin(2*pi*k*t) / k;
    end

    subplot(2, 2, idx);
    plot(t, x, 'b', 'LineWidth', 1.4);
    grid on;
    xlim([-1, 1]);
    ylim([-1.4, 1.4]);
    xlabel('Time (s)');
    ylabel('Amplitude');
    title(sprintf('Square Wave Approximation (H = %d)', H));
end

sgtitle('Exercise 1: Square Wave Built from Odd Harmonics');
saveas(gcf, 'square-wave-comparison.png');
