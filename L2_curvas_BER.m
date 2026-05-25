% =========================================================================
% Alternativa a BERTool (No requiere Communications Toolbox)
% Gráfica de curvas BER vs Eb/N0 para BPSK, 8-QAM, 16-QAM y 32-QAM
% =========================================================================
clear; clc; close all;
disp('Calculando curvas teóricas de BER...');
% 1. Definir rango de Eb/N0 en decibelios y convertir a lineal
EbNo_dB = 0:0.5:18;
EbNo_lin = 10.^(EbNo_dB/10);
% 2. Fórmulas teóricas de probabilidad de error usando erfc (base de MATLAB)
% Para BPSK / QPSK
ber_bpsk = 0.5 * erfc(sqrt(EbNo_lin));
% Función anónima para calcular M-QAM genérico
% Fórmula teórica aproximada para M-QAM en AWGN
ber_qam = @(M, ebno) (2*(1-1/sqrt(M)) / log2(M)) * erfc(sqrt(1.5 * log2(M) / (M-1) * ebno));
% Calcular para los M que te pide el laboratorio
ber_8qam  = ber_qam(8, EbNo_lin);
ber_16qam = ber_qam(16, EbNo_lin);
ber_32qam = ber_qam(32, EbNo_lin);
% 3. Graficar en escala Logarítmica (semilogy)
figure('Name', 'Analizador de BER Teórico', 'NumberTitle', 'off');
semilogy(EbNo_dB, ber_bpsk,  'b-', 'LineWidth', 2); hold on;
semilogy(EbNo_dB, ber_8qam,  'g-', 'LineWidth', 2);
semilogy(EbNo_dB, ber_16qam, 'r-', 'LineWidth', 2);
semilogy(EbNo_dB, ber_32qam, 'm-', 'LineWidth', 2);
% Agregar la línea de referencia clave de tu TP: BER = 10^-4
yline(1e-4, 'k--', 'Objetivo BER = 10^{-4}', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
% Formato gráfico
grid on;
axis([0 18 1e-6 1]); % Límites (X de 0 a 18 dB, Y de 10^-6 a 10^0)
legend('BPSK / QPSK', '8-QAM', '16-QAM', '32-QAM', 'Location', 'southwest');
xlabel('Relación E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('Rendimiento Teórico de Modulaciones (AWGN)');
disp('Gráfica generada.');
