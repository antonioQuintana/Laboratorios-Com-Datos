function calc_los()
% 1. Cerrar todo
close all;

% 2. Crear la ventana principal
f_gui = figure('Name', 'Cálculo de Distancia LOS', ...
    'Position', [150, 250, 600, 350], 'MenuBar', 'none', 'NumberTitle', 'off');

% 3. Crear el recuadro para el gráfico PRIMERO (ax1)
ax1 = axes('Parent', f_gui, 'Position', [0.45, 0.15, 0.5, 0.75]);
title(ax1, 'Proyección LOS variando Antena 2');

% 4. Crear los textos y recuadros de entrada
uicontrol('Style', 'text', 'Position', [20, 280, 250, 20], 'String', 'Altura Antena 1 (metros):', 'FontSize', 10, 'HorizontalAlignment', 'left');
edit_h1 = uicontrol('Style', 'edit', 'Position', [20, 250, 100, 25], 'String', '30');

uicontrol('Style', 'text', 'Position', [20, 210, 250, 20], 'String', 'Altura Antena 2 (metros):', 'FontSize', 10, 'HorizontalAlignment', 'left');
edit_h2 = uicontrol('Style', 'edit', 'Position', [20, 180, 100, 25], 'String', '50');

% 5. Crear la etiqueta de resultado
txt_res = uicontrol('Style', 'text', 'Position', [20, 40, 200, 50], 'String', 'Distancia:\n-- km', ...
    'FontSize', 14, 'FontWeight', 'bold', 'ForegroundColor', '#7E2F8E', 'HorizontalAlignment', 'left');
% 6. Crear el botón (Acá le pasamos ax1 y txt_res de forma directa)
uicontrol('Style', 'pushbutton', 'Position', [20, 120, 150, 35], 'String', 'Calcular Distancia', ...
    'Callback', @(~, ~) calcular_distancia(edit_h1, edit_h2, txt_res, ax1));
end
function calcular_distancia(edit_h1, edit_h2, txt_res, ax1)
% Obtener valores ingresados
h1 = str2double(get(edit_h1, 'String'));
h2 = str2double(get(edit_h2, 'String'));

% Validación de errores
if isnan(h1) || isnan(h2) || h1 < 0 || h2 < 0
    errordlg('Por favor, ingrese alturas válidas (positivas).', 'Error de Entrada');
    return;
end

% Cálculo de la distancia LOS
distancia_km = 3.57 * (sqrt(h1) + sqrt(h2));

% Actualizar el texto en la interfaz
set(txt_res, 'String', sprintf('Distancia Máxima:\n%.2f km', distancia_km));

% --- Gráfica ---
% Variamos la altura 2 de 1 a 100 metros para ver cómo impacta
h2_vector = linspace(1, 100, 100);
d_vector = 3.57 .* (sqrt(h1) + sqrt(h2_vector));

% Dibujar la línea de proyección en ax1
plot(ax1, h2_vector, d_vector, 'LineWidth', 2, 'Color', '#7E2F8E');
hold(ax1, 'on');

% Dibujar un punto rojo donde está nuestra configuración actual
plot(ax1, h2, distancia_km, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
hold(ax1, 'off');

% Detalles del gráfico
grid(ax1, 'on');
xlabel(ax1, 'Altura Antena 2 (m)');
ylabel(ax1, 'Distancia Máxima LOS (km)');
title(ax1, sprintf('Impacto de la altura de Antena 2 (h1 fija = %.1f m)', h1));
legend(ax1, 'Curva de propagación', 'Punto actual', 'Location', 'northwest');
end
