function calc_ganancia()
% Ventana principal de la GUI
close all;
f_gui = figure('Name', 'Cálculo de Ganancia - Antena Parabólica', ...
    'Position', [100, 200, 800, 450], 'MenuBar', 'none', 'NumberTitle', 'off');

% --- Panel de Controles ---
uicontrol('Style', 'text', 'Position', [20, 380, 250, 20], 'String', 'Diámetro de la antena (metros):', 'FontSize', 10, 'HorizontalAlignment', 'left');
edit_D = uicontrol('Style', 'edit', 'Position', [20, 350, 100, 25], 'String', '1.5');

uicontrol('Style', 'text', 'Position', [20, 310, 250, 20], 'String', 'Frecuencia (GHz):', 'FontSize', 10, 'HorizontalAlignment', 'left');
edit_f = uicontrol('Style', 'edit', 'Position', [20, 280, 100, 25], 'String', '5');

% Etiqueta de Resultado
txt_res = uicontrol('Style', 'text', 'Position', [20, 150, 250, 50], 'String', 'Ganancia: -- dB', ...
    'FontSize', 14, 'FontWeight', 'bold', 'ForegroundColor', 'b', 'HorizontalAlignment', 'left', 'Tag', 'resultado');
% Ejes para los gráficos (Los definimos ANTES del botón)
ax1 = axes('Parent', f_gui, 'Position', [0.4, 0.58, 0.55, 0.35]);
ax2 = axes('Parent', f_gui, 'Position', [0.4, 0.12, 0.55, 0.35]);
title(ax1, 'Proyección: Ganancia vs Frecuencia');
title(ax2, 'Proyección: Ganancia vs Diámetro');
% Botón de cálculo (Ahora le mandamos ax1 y ax2 explícitamente)
uicontrol('Style', 'pushbutton', 'Position', [20, 220, 150, 35], 'String', 'Calcular y Graficar', ...
    'Callback', @(~, ~) calcular_y_graficar(edit_D, edit_f, f_gui, ax1, ax2));
end
function calcular_y_graficar(edit_D, edit_f, f_gui, ax1, ax2)
D = str2double(get(edit_D, 'String'));
f_GHz = str2double(get(edit_f, 'String'));

if isnan(D) || isnan(f_GHz) || D <= 0 || f_GHz <= 0
    errordlg('Por favor, ingrese valores numéricos positivos.', 'Error de Entrada');
    return;
end

c = 3e8;            % Velocidad de la luz (m/s)
n = 0.56;           % Eficiencia típica
f_Hz = f_GHz * 1e9; % Frecuencia en Hz

% Cálculo del valor principal
Ganancia_lineal = n * ((pi * D * f_Hz) / c)^2;
Ganancia_dB = 10 * log10(Ganancia_lineal);

% Mostrar resultado numérico
txt_res = findobj(f_gui, 'Tag', 'resultado');
set(txt_res, 'String', sprintf('Ganancia:\n%.2f dB', Ganancia_dB));

% Graficar Proyección 1: Variando Frecuencia (Diámetro fijo)
f_vector = linspace(1, 20, 100); % 1 GHz a 20 GHz
G_f = 10 * log10(n .* ((pi .* D .* (f_vector .* 1e9)) ./ c).^2);
plot(ax1, f_vector, G_f, 'LineWidth', 2, 'Color', '#0072BD');
grid(ax1, 'on'); xlabel(ax1, 'Frecuencia (GHz)'); ylabel(ax1, 'Ganancia (dB)');
title(ax1, sprintf('Ganancia variando Frecuencia (D = %.1f m)', D));

% Graficar Proyección 2: Variando Diámetro (Frecuencia fija)
D_vector = linspace(0.5, 5, 100); % 0.5 m a 5 m
G_D = 10 * log10(n .* ((pi .* D_vector .* f_Hz) ./ c).^2);
plot(ax2, D_vector, G_D, 'LineWidth', 2, 'Color', '#D95319');
grid(ax2, 'on'); xlabel(ax2, 'Diámetro (m)'); ylabel(ax2, 'Ganancia (dB)');
title(ax2, sprintf('Ganancia variando Diámetro (f = %.1f GHz)', f_GHz));
end
