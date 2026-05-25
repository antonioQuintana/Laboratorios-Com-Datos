clear; clc; close all;
disp('Calculando capacidades de canal...');
% 1. Definición de Parámetros Fijos
M = 16;                 % Niveles de señalización (Ej: 16-QAM)
SNR_dB = 30;            % Relación Señal a Ruido en Decibelios (dB)
% 2. Vector de Ancho de Banda (W)
% Vamos a simular anchos de banda desde 1 kHz hasta 10 kHz
W = 1000:100:10000;     % En Hertz (Hz)
% 3. Cálculos Teóricos
% --- NYQUIST (Canal Ideal sin Ruido) ---
% Fórmula: C = 2 * W * log2(M)
C_nyquist = 2 .* W .* log2(M);
% --- SHANNON (Canal Real con Ruido Térmico) ---
% Primero, es OBLIGATORIO convertir el SNR de dB a veces (lineal)
SNR_lineal = 10^(SNR_dB / 10);
% Fórmula: C = W * log2(1 + SNR)
C_shannon = W .* log2(1 + SNR_lineal);
% 4. Generación de la Gráfica
figure('Name', 'Comparativa Nyquist vs Shannon', 'NumberTitle', 'off');
% Graficar ambas curvas
plot(W, C_nyquist, 'LineWidth', 2, 'DisplayName', sprintf('Nyquist (M=%d)', M));
hold on;
plot(W, C_shannon, 'LineWidth', 2, 'LineStyle', '--', 'DisplayName', sprintf('Shannon (SNR=%d dB)', SNR_dB));
% Formato y etiquetas
title('Capacidad del Canal en función del Ancho de Banda');
xlabel('Ancho de Banda - W (Hz)');
ylabel('Capacidad de Canal - C (bps)');
grid on;
legend('Location', 'northwest');
% Marcar un punto de ejemplo en la consola (para W = 3100 Hz, ej. telefonía)
W_ejemplo = 3100;
Nyquist_ej = 2 * W_ejemplo * log2(M);
Shannon_ej = W_ejemplo * log2(1 + SNR_lineal);
fprintf('\nPara un canal de calidad telefónica (W = %d Hz):\n', W_ejemplo);
fprintf('- Límite de Nyquist (con M=%d): %.2f bps\n', M, Nyquist_ej);
fprintf('- Límite de Shannon (con SNR=%d dB): %.2f bps\n', SNR_dB, Shannon_ej);
fprintf('\nNOTA: La velocidad real máxima siempre estará limitada por el menor de los dos valores.\n');
