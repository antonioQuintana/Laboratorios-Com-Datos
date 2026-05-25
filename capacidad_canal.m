function capacidad_canal
    % CAPACIDAD_CANAL - Calculador y Graficador de Nyquist y Shannon
    % Diseñado para pantallas pequeñas: simple, sin cabeceras/títulos redundantes,
    % y optimizado con escala de ejes estables.

    % 1. Configuración de la Ventana Principal (uifigure)
    fig = uifigure('Name', 'Capacidad de Canal (Nyquist y Shannon)', ...
                   'Position', [100, 100, 850, 320], ...
                   'Resize', 'on');
    movegui(fig, 'center');
    
    % Colores elegantes para Nyquist y Shannon
    color_nyquist = [0.0, 0.45, 0.74];  % Azul
    color_shannon = [0.85, 0.33, 0.1];  % Naranja
    color_marker = [0.49, 0.18, 0.56];   % Púrpura para los puntos de operación
    
    % Layout principal (3 columnas: parámetros a la izquierda, gráfico Nyquist al centro, gráfico Shannon a la derecha)
    mainLayout = uigridlayout(fig, [1, 3]);
    mainLayout.ColumnWidth = {230, '1x', '1x'};
    mainLayout.Padding = [10, 10, 10, 10];
    mainLayout.ColumnSpacing = 10;
    
    % Layout secundario izquierdo (2 filas: Parámetros y Resultados)
    leftLayout = uigridlayout(mainLayout, [2, 1]);
    leftLayout.RowHeight = {'1x', '1x'};
    leftLayout.Padding = [0, 0, 0, 0];
    leftLayout.RowSpacing = 10;
    
    % Panel de Parámetros de Entrada
    paramPanel = uipanel(leftLayout, ...
                         'Title', 'Parámetros de Entrada', ...
                         'FontWeight', 'bold', ...
                         'FontName', 'Segoe UI', ...
                         'FontSize', 10);
    
    paramGrid = uigridlayout(paramPanel, [3, 2]);
    paramGrid.ColumnWidth = {'1.2x', '1x'};
    paramGrid.RowHeight = {25, 25, 25};
    paramGrid.RowSpacing = 5;
    paramGrid.Padding = [8, 8, 8, 8];
    
    % Controles del Panel de Parámetros
    uilabel(paramGrid, 'Text', 'Ancho Banda (Hz):', 'FontName', 'Segoe UI', 'FontSize', 9);
    editB = uieditfield(paramGrid, 'numeric', ...
                        'Value', 3000, ...
                        'FontName', 'Segoe UI', ...
                        'FontSize', 9, ...
                        'ValueChangedFcn', @validateInputs);
                    
    uilabel(paramGrid, 'Text', 'Niveles (M):', 'FontName', 'Segoe UI', 'FontSize', 9);
    editM = uieditfield(paramGrid, 'numeric', ...
                        'Value', 4, ...
                        'FontName', 'Segoe UI', ...
                        'FontSize', 9, ...
                        'ValueChangedFcn', @validateInputs);
                    
    uilabel(paramGrid, 'Text', 'SNR (dB):', 'FontName', 'Segoe UI', 'FontSize', 9);
    editSNR = uieditfield(paramGrid, 'numeric', ...
                          'Value', 30, ...
                          'FontName', 'Segoe UI', ...
                          'FontSize', 9, ...
                          'ValueChangedFcn', @validateInputs);
                      
    % Panel de Resultados Numéricos
    resultPanel = uipanel(leftLayout, ...
                          'Title', 'Capacidad Calculada', ...
                          'FontWeight', 'bold', ...
                          'FontName', 'Segoe UI', ...
                          'FontSize', 10);
                      
    resultGrid = uigridlayout(resultPanel, [4, 1]);
    resultGrid.RowHeight = {15, 25, 15, 25};
    resultGrid.RowSpacing = 2;
    resultGrid.Padding = [8, 8, 8, 8];
    
    % Controles del Panel de Resultados
    uilabel(resultGrid, 'Text', 'Límite de Nyquist:', ...
            'FontName', 'Segoe UI', 'FontSize', 9, 'FontColor', [0.3 0.3 0.3]);
    lblNyquist = uilabel(resultGrid, 'Text', '', ...
                         'FontName', 'Segoe UI', 'FontSize', 12, 'FontWeight', 'bold', ...
                         'FontColor', color_nyquist);
                     
    uilabel(resultGrid, 'Text', 'Límite de Shannon:', ...
            'FontName', 'Segoe UI', 'FontSize', 9, 'FontColor', [0.3 0.3 0.3]);
    lblShannon = uilabel(resultGrid, 'Text', '', ...
                         'FontName', 'Segoe UI', 'FontSize', 12, 'FontWeight', 'bold', ...
                         'FontColor', color_shannon);
                     
    % Gráfico de Nyquist vs M (Columna 2)
    axNyquist = uiaxes(mainLayout);
    axNyquist.Layout.Row = 1;
    axNyquist.Layout.Column = 2;
    axNyquist.Box = 'on';
    axNyquist.GridLineStyle = ':';
    axNyquist.XGrid = 'on';
    axNyquist.YGrid = 'on';
    axNyquist.FontName = 'Segoe UI';
    axNyquist.FontSize = 8;
    
    % Gráfico de Shannon vs SNR (Columna 3)
    axShannon = uiaxes(mainLayout);
    axShannon.Layout.Row = 1;
    axShannon.Layout.Column = 3;
    axShannon.Box = 'on';
    axShannon.GridLineStyle = ':';
    axShannon.XGrid = 'on';
    axShannon.YGrid = 'on';
    axShannon.FontName = 'Segoe UI';
    axShannon.FontSize = 8;
    
    % Dibujar datos iniciales
    updateApp();
    
    % Validación de Entradas
    function validateInputs(src, ~)
        val = src.Value;
        switch src
            case editB
                if val <= 0
                    src.Value = 3000;
                    uialert(fig, 'El ancho de banda debe ser mayor que 0 Hz. Se restableció a 3000 Hz.', 'Valor Inválido');
                end
            case editM
                rounded_val = round(val);
                if rounded_val < 2
                    src.Value = 2;
                    uialert(fig, 'El número de niveles M debe ser al menos 2. Se restableció a 2.', 'Valor Inválido');
                else
                    src.Value = rounded_val;
                end
            case editSNR
                if val < -30 || val > 100
                    src.Value = 30;
                    uialert(fig, 'El SNR debe estar en el rango de -30 a 100 dB. Se restableció a 30 dB.', 'Valor Inválido');
                end
        end
        updateApp();
    end

    % Lógica de Cálculo y Graficación
    function updateApp()
        % 1. Obtener valores
        B = editB.Value;
        M = editM.Value;
        SNR_dB = editSNR.Value;
        
        % 2. Fórmulas de capacidad operativas
        SNR_linear = 10^(SNR_dB / 10);
        C_N = 2 * B * log2(M);
        C_S = B * log2(1 + SNR_linear);
        
        % 3. Determinar escala y unidades para legibilidad
        max_val = max(C_N, C_S);
        if max_val >= 1e6
            scale = 1e-6;
            unit = 'Mbps';
        elseif max_val >= 1e3
            scale = 1e-3;
            unit = 'kbps';
        else
            scale = 1.0;
            unit = 'bps';
        end
        
        % 4. Mostrar resultados numéricos
        lblNyquist.Text = sprintf('%.2f %s', C_N * scale, unit);
        lblShannon.Text = sprintf('%.2f %s', C_S * scale, unit);
        
        % --- GRÁFICO A: Nyquist vs Niveles (M) ---
        cla(axNyquist);
        
        % Definir rango de niveles para graficar
        max_M_plot = max(64, M + 4);
        m_range = linspace(2, max_M_plot, 200);
        
        % Calcular curva logarítmica de Nyquist
        cap_nyquist_curve = 2 * B * log2(m_range);
        
        % Graficar curva de Nyquist y guardar handle
        hNy = plot(axNyquist, m_range, cap_nyquist_curve * scale, ...
             'Color', color_nyquist, 'LineWidth', 2);
        hold(axNyquist, 'on');
        
        % Punto de operación actual
        plot(axNyquist, M, C_N * scale, 'o', 'MarkerSize', 8, ...
             'MarkerEdgeColor', color_nyquist, 'MarkerFaceColor', color_marker, ...
             'LineWidth', 1.5);
        hold(axNyquist, 'off');
        
        xlabel(axNyquist, 'Cantidad de Niveles (M)', 'FontName', 'Segoe UI');
        ylabel(axNyquist, sprintf('Capacidad (%s)', unit), 'FontName', 'Segoe UI');
        legend(axNyquist, hNy, {'Nyquist (Capacidad)'}, 'Location', 'southeast', 'FontName', 'Segoe UI', 'FontSize', 8);
        
        % Límites estables para Y (varían con B pero no con M o SNR)
        ref_M_max = max(64, M + 4);
        ref_cap_nyquist = 2 * B * log2(ref_M_max);
        
        axNyquist.XLim = [2, max_M_plot];
        axNyquist.YLim = [0, ref_cap_nyquist * scale * 1.1];
        
        % --- GRÁFICO B: Shannon vs SNR (dB) ---
        cla(axShannon);
        
        % Rango del eje X para SNR (dB)
        snr_range_dB = 0:1:50;
        if SNR_dB > 50
            snr_range_dB = 0:1:(SNR_dB + 5);
        elseif SNR_dB < 0
            snr_range_dB = (SNR_dB - 5):1:50;
        end
        
        snr_range_linear = 10.^(snr_range_dB / 10);
        cap_shannon_curve = B * log2(1 + snr_range_linear);
        
        % Graficar curva de Shannon y guardar handle
        hSh = plot(axShannon, snr_range_dB, cap_shannon_curve * scale, ...
             'Color', color_shannon, 'LineWidth', 2);
        hold(axShannon, 'on');
        
        % Punto de operación actual
        plot(axShannon, SNR_dB, C_S * scale, 'o', 'MarkerSize', 8, ...
             'MarkerEdgeColor', color_shannon, 'MarkerFaceColor', color_marker, ...
             'LineWidth', 1.5);
        hold(axShannon, 'off');
        
        xlabel(axShannon, 'Relación Señal/Ruido (dB)', 'FontName', 'Segoe UI');
        ylabel(axShannon, sprintf('Capacidad (%s)', unit), 'FontName', 'Segoe UI');
        legend(axShannon, hSh, {'Shannon (Capacidad)'}, 'Location', 'northwest', 'FontName', 'Segoe UI', 'FontSize', 8);
        
        % Límites estables para Y en axShannon (varían con B pero no con SNR)
        ref_SNR_dB = 50;
        if SNR_dB > ref_SNR_dB, ref_SNR_dB = SNR_dB; end
        ref_cap_shannon = B * log2(1 + 10^(ref_SNR_dB / 10));
        
        axShannon.XLim = [snr_range_dB(1), snr_range_dB(end)];
        axShannon.YLim = [0, ref_cap_shannon * scale * 1.1];
    end
end
