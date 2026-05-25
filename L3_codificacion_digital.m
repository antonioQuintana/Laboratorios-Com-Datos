function codificacion_digital
    % CODIFICACION_DIGITAL - Simulador interactivo de codificación de señales digitales
    %
    % Desarrollado para calcular y graficar esquemas de codificación de línea:
    % NRZ-L, NRZI, Bipolar-AMI, Pseudoternario, Manchester y Manchester Diferencial

    % 1. Configuración de la Ventana Principal (uifigure - Tamaño fijo 560x580)
    fig = uifigure('Name', 'Codificador de Señales Digitales', ...
                   'Position', [100, 100, 560, 580], ...
                   'Resize', 'on');
    movegui(fig, 'center');
    
    % Colores específicos para cada tipo de codificación (Líneas brillantes y visibles)
    colors.nrzl = [0.95, 0.20, 0.45];       % Rosa/Rojo brillante
    colors.nrzi = [0.15, 0.65, 1.00];       % Azul celeste brillante
    colors.ami  = [0.20, 0.80, 0.50];       % Verde esmeralda brillante
    colors.pseudo = [1.00, 0.65, 0.10];     % Naranja brillante
    colors.manch = [0.70, 0.40, 1.00];      % Púrpura brillante
    colors.diff_manch = [0.00, 0.80, 0.80];  % Turquesa/Cian brillante
    
    % 2. Diseño del Layout Principal (2 filas: Entrada, Pestañas de Gráficos)
    mainLayout = uigridlayout(fig, [2, 1]);
    mainLayout.RowHeight = {135, '1x'};
    mainLayout.ColumnWidth = {'1x'};
    mainLayout.Padding = [15, 15, 15, 15];
    mainLayout.RowSpacing = 10;
    
    % Panel de Entrada
    inputPanel = uipanel(mainLayout, ...
                         'Title', 'Parámetros de Entrada (Cadena de 11 Bits)', ...
                         'FontWeight', 'bold', ...
                         'FontName', 'Segoe UI', ...
                         'FontSize', 11);
    inputPanel.Layout.Row = 1;
    inputPanel.Layout.Column = 1;
    
    % Layout principal del panel de entrada (3 filas apiladas verticalmente)
    panelGrid = uigridlayout(inputPanel, [3, 1]);
    panelGrid.RowHeight = {46, 25, 28};
    panelGrid.RowSpacing = 4;
    panelGrid.Padding = [5, 5, 5, 5];
    
    % Fila 1: Grid para las 11 casillas de bits
    bitsGrid = uigridlayout(panelGrid, [2, 11]);
    bitsGrid.Layout.Row = 1;
    bitsGrid.Layout.Column = 1;
    bitsGrid.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x', '1x'};
    bitsGrid.RowHeight = {18, 24};
    bitsGrid.Padding = [0, 0, 0, 0];
    bitsGrid.ColumnSpacing = 4;
    bitsGrid.RowSpacing = 2;
    
    bitFields = cell(1, 11);
    default_bits = [1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0];
    
    for idx = 1:11
        % Etiqueta del bit
        lbl = uilabel(bitsGrid, ...
                       'Text', sprintf('%d', idx), ...
                       'HorizontalAlignment', 'center', ...
                       'FontWeight', 'bold', ...
                       'FontSize', 10, ...
                       'FontName', 'Segoe UI');
        lbl.Layout.Row = 1;
        lbl.Layout.Column = idx;
        
        % Campo de bits
        bitFields{idx} = uieditfield(bitsGrid, 'text', ...
                                    'Value', num2str(default_bits(idx)), ...
                                    'HorizontalAlignment', 'center', ...
                                    'FontWeight', 'bold', ...
                                    'FontName', 'Segoe UI', ...
                                    'FontSize', 12);
        bitFields{idx}.Layout.Row = 2;
        bitFields{idx}.Layout.Column = idx;
        
        % Callback de validación y auto-avance
        set(bitFields{idx}, 'ValueChangedFcn', @(src, event) validateAndAdvance(src, idx));
    end
    
    % Fila 2: Control de nivel inicial de NRZI
    controlGrid = uigridlayout(panelGrid, [1, 2]);
    controlGrid.Layout.Row = 2;
    controlGrid.Layout.Column = 1;
    controlGrid.ColumnWidth = {110, '1x'};
    controlGrid.Padding = [0, 0, 0, 0];
    controlGrid.ColumnSpacing = 10;
    
    nrziLabel = uilabel(controlGrid, 'Text', 'NRZI Nivel Inicial:', ...
                         'FontWeight', 'bold', ...
                         'FontName', 'Segoe UI', ...
                         'HorizontalAlignment', 'left');
    nrziLabel.Layout.Row = 1;
    nrziLabel.Layout.Column = 1;
    
    nrziDropdown = uidropdown(controlGrid, ...
                              'Items', {'Alto (+1V)', 'Bajo (-1V)'}, ...
                              'Value', 'Alto (+1V)', ...
                              'FontName', 'Segoe UI', ...
                              'ValueChangedFcn', @(~,~) plotSignals());
    nrziDropdown.Layout.Row = 1;
    nrziDropdown.Layout.Column = 2;
    
    % Fila 3: Botones de Acción (Reinicio, Aleatorio, Refrescar) debajo de los bits
    btnGrid = uigridlayout(panelGrid, [1, 3]);
    btnGrid.Layout.Row = 3;
    btnGrid.Layout.Column = 1;
    btnGrid.Padding = [0, 0, 0, 0];
    btnGrid.ColumnSpacing = 8;
    
    btnRandom = uibutton(btnGrid, 'Text', 'Aleatorio', ...
                         'FontName', 'Segoe UI', ...
                         'ButtonPushedFcn', @generateRandomBits);
    
    btnClear = uibutton(btnGrid, 'Text', 'Reinicio', ...
                        'FontName', 'Segoe UI', ...
                        'ButtonPushedFcn', @clearBits);
    
    btnPlot = uibutton(btnGrid, 'Text', 'Refrescar', ...
                        'FontName', 'Segoe UI', ...
                        'FontWeight', 'bold', ...
                        'BackgroundColor', [0.0, 0.45, 0.74], ...
                        'FontColor', [1 1 1], ...
                        'ButtonPushedFcn', @plotSignals);
    
    % 3. Contenedor de Pestañas Principal para dividir los gráficos en 3 pestañas
    plotTabGroup = uitabgroup(mainLayout);
    plotTabGroup.Layout.Row = 2;
    plotTabGroup.Layout.Column = 1;
    
    % Pestaña 1: NRZ (NRZ-L, NRZI)
    tabNRZ = uitab(plotTabGroup, 'Title', 'NRZ');
    gridNRZ = uigridlayout(tabNRZ, [2, 1]);
    gridNRZ.RowHeight = {150, 150};
    gridNRZ.RowSpacing = 15;
    gridNRZ.Padding = [8, 8, 8, 8];
    
    % Pestaña 2: Bipolar (Bipolar-AMI, Pseudoternario)
    tabBipolar = uitab(plotTabGroup, 'Title', 'Bipolar');
    gridBipolar = uigridlayout(tabBipolar, [2, 1]);
    gridBipolar.RowHeight = {150, 150};
    gridBipolar.RowSpacing = 15;
    gridBipolar.Padding = [8, 8, 8, 8];
    
    % Pestaña 3: Manchester (Thomas, Diferencial)
    tabManch = uitab(plotTabGroup, 'Title', 'Manchester');
    gridManch = uigridlayout(tabManch, [2, 1]);
    gridManch.RowHeight = {150, 150};
    gridManch.RowSpacing = 15;
    gridManch.Padding = [8, 8, 8, 8];
    
    axesComp = cell(1, 6);
    
    % Inicialización de Ejes - Pestaña NRZ (1 y 2)
    for i = 1:2
        axesComp{i} = uiaxes(gridNRZ);
        axesComp{i}.Layout.Row = i;
        axesComp{i}.Layout.Column = 1;
        axesComp{i}.Box = 'on';
        axesComp{i}.XLim = [0, 11];
        axesComp{i}.XTick = 0:11;
        axesComp{i}.GridLineStyle = ':';
        axesComp{i}.XGrid = 'on';
        axesComp{i}.YGrid = 'on';
        axesComp{i}.FontSize = 8;
        axesComp{i}.FontName = 'Segoe UI';
        if i == 1
            axesComp{i}.XTickLabel = {};
        else
            xlabel(axesComp{i}, 'Tiempo / Período de Bit (T)', 'FontSize', 8);
        end
    end
    
    % Inicialización de Ejes - Pestaña Bipolar (3 y 4)
    for i = 3:4
        rowIdx = i - 2;
        axesComp{i} = uiaxes(gridBipolar);
        axesComp{i}.Layout.Row = rowIdx;
        axesComp{i}.Layout.Column = 1;
        axesComp{i}.Box = 'on';
        axesComp{i}.XLim = [0, 11];
        axesComp{i}.XTick = 0:11;
        axesComp{i}.GridLineStyle = ':';
        axesComp{i}.XGrid = 'on';
        axesComp{i}.YGrid = 'on';
        axesComp{i}.FontSize = 10;
        axesComp{i}.FontName = 'Segoe UI';
        if i == 3
            axesComp{i}.XTickLabel = {};
        else
            xlabel(axesComp{i}, 'Tiempo / Período de Bit (T)', 'FontSize', 8);
        end
    end
    
    % Inicialización de Ejes - Pestaña Manchester (5 y 6)
    for i = 5:6
        rowIdx = i - 4;
        axesComp{i} = uiaxes(gridManch);
        axesComp{i}.Layout.Row = rowIdx;
        axesComp{i}.Layout.Column = 1;
        axesComp{i}.Box = 'on';
        axesComp{i}.XLim = [0, 11];
        axesComp{i}.XTick = 0:11;
        axesComp{i}.GridLineStyle = ':';
        axesComp{i}.XGrid = 'on';
        axesComp{i}.YGrid = 'on';
        axesComp{i}.FontSize = 10;
        axesComp{i}.FontName = 'Segoe UI';
        if i == 5
            axesComp{i}.XTickLabel = {};
        else
            xlabel(axesComp{i}, 'Tiempo / Período de Bit (T)', 'FontSize', 8);
        end
    end
    
    % Dibujar señales iniciales
    plotSignals();
    
    % --- Funciones de Callback ---
    
    function validateAndAdvance(src, idx)
        val = strtrim(src.Value);
        if isempty(val) || ~ismember(val(1), {'0', '1'})
            src.Value = '0';
        else
            src.Value = val(1);
            if idx < 11
                focus(bitFields{idx+1});
            end
        end
        plotSignals();
    end
    
    function generateRandomBits(~, ~)
        for k = 1:11
            bitFields{k}.Value = num2str(randi([0, 1]));
        end
        plotSignals();
    end
    
    function clearBits(~, ~)
        for k = 1:11
            bitFields{k}.Value = '0';
        end
        plotSignals();
    end
    
    function plotSignals(~, ~)
        bits = zeros(1, 11);
        for k = 1:11
            bits(k) = str2double(bitFields{k}.Value);
        end
        
        % 1. Calcular señales
        [t_nrzl, y_nrzl] = calc_nrz_l(bits);
        
        nrzi_init = 1;
        if contains(nrziDropdown.Value, 'Bajo')
            nrzi_init = 0;
        end
        [t_nrzi, y_nrzi] = calc_nrzi(bits, nrzi_init);
        
        [t_ami, y_ami] = calc_ami(bits);
        
        [t_pseudo, y_pseudo] = calc_pseudoternary(bits);
        
        [t_manch, y_manch] = calc_manchester(bits);
        
        [t_diffm, y_diffm] = calc_differential_manchester(bits);
        
        % Datos estructurados para graficar
        signals = {
            struct('t', t_nrzl, 'y', y_nrzl, 'name', 'NRZ-L', 'color', colors.nrzl)
            struct('t', t_nrzi, 'y', y_nrzi, 'name', 'NRZI', 'color', colors.nrzi)
            struct('t', t_ami, 'y', y_ami, 'name', 'Bipolar-AMI', 'color', colors.ami)
            struct('t', t_pseudo, 'y', y_pseudo, 'name', 'Pseudoternario', 'color', colors.pseudo)
            struct('t', t_manch, 'y', y_manch, 'name', 'Manchester (Thomas)', 'color', colors.manch)
            struct('t', t_diffm, 'y', y_diffm, 'name', 'Manchester Diferencial', 'color', colors.diff_manch)
        };
        
        % 2. Graficar cada señal
        for idx = 1:6
            ax = axesComp{idx};
            sig = signals{idx};
            
            cla(ax);
            hold(ax, 'on');
            
            % Líneas de división de bits
            for k = 1:10
                plot(ax, [k, k], [-2, 2], 'Color', [0.5, 0.5, 0.5], 'LineStyle', '--', 'LineWidth', 0.8);
            end
            plot(ax, [0, 11], [0, 0], 'Color', [0.5, 0.5, 0.5], 'LineStyle', '-');
            
            % Graficar la señal principal
            plot(ax, sig.t, sig.y, 'Color', sig.color, 'LineWidth', 2);
            
            % Configurar límites y ticks del eje Y
            if idx == 1 || idx == 2
                ax.YLim = [-0.2, 1.2];
                ax.YTick = [0, 1];
            else
                ax.YLim = [-1.5, 1.5];
                ax.YTick = [-1, 0, 1];
            end
            
            % Obtener el color del texto del eje para el contraste del bit
            axis_text_color = [1.00, 0.92, 0.55];
            
            % Agregar el valor de los bits arriba de la señal
            for k = 1:11
                if idx == 1 || idx == 2 
                    y_text_pos = 1.12;
                else
                    y_text_pos = 1.25;
                end
                text(ax, k - 0.5, y_text_pos, num2str(bits(k)), ...
                     'HorizontalAlignment', 'center', ...
                     'FontWeight', 'bold', ...
                     'FontSize', 10, ...
                     'FontName', 'Segoe UI', ...
                     'Color', axis_text_color);
            end
            
            hold(ax, 'off');
            
            % TÍTULO DEL MÉTODO: Dentro del gráfico (posición superior-izquierda)
            title(ax, sig.name, ...
                  'Color', sig.color, ...
                  'FontWeight', 'bold', ...
                  'FontSize', 12, ...
                  'Units', 'normalized', ...
                  'Position', [0.5, 1.05, 0], ...
                  'HorizontalAlignment', 'center');
        end
    end

    % --- Algoritmos Matemáticos de Codificación de Línea ---

    function [t, y] = calc_nrz_l(bits)
        % NRZ-L: Bit 0 -> Alto (1V), Bit 1 -> Bajo (0V)
        levels = zeros(1, 22);
        for k = 1:11
            if bits(k) == 0
                levels(2*k-1 : 2*k) = 1;
            else
                levels(2*k-1 : 2*k) = 0;
            end
        end
        [t, y] = generate_coordinates(levels);
    end

    function [t, y] = calc_nrzi(bits, init_val)
        % NRZI: Inversión en 1, sin cambio en 0
        levels = zeros(1, 22);
        current = init_val;
        for k = 1:11
            if bits(k) == 1
                current = 1 -current;
            end
            levels(2*k-1 : 2*k) = current;
        end
        [t, y] = generate_coordinates(levels);
    end

    function [t, y] = calc_ami(bits)
        % Bipolar-AMI: 0 -> 0V, 1 -> Polaridad alterna (+1V o -1V)
        levels = zeros(1, 22);
        current_polarity = 1;
        for k = 1:11
            if bits(k) == 0
                levels(2*k-1 : 2*k) = 0;
            else
                levels(2*k-1 : 2*k) = current_polarity;
                current_polarity = -current_polarity;
            end
        end
        [t, y] = generate_coordinates(levels);
    end

    function [t, y] = calc_pseudoternary(bits)
        % Pseudoternario: 1 -> 0V, 0 -> Polaridad alterna (+1V o -1V)
        levels = zeros(1, 22);
        current_polarity = 1;
        for k = 1:11
            if bits(k) == 1
                levels(2*k-1 : 2*k) = 0;
            else
                levels(2*k-1 : 2*k) = current_polarity;
                current_polarity = -current_polarity;
            end
        end
        [t, y] = generate_coordinates(levels);
    end

    function [t, y] = calc_manchester(bits)
        % Manchester: Modelo Thomas (Fijo)
        % Thomas: 0 -> H a L ([1, -1]), 1 -> L a H ([-1, 1])
        levels = zeros(1, 22);
        for k = 1:11
            if bits(k) == 0
                levels(2*k-1) = 1;
                levels(2*k)   = -1;
            else
                levels(2*k-1) = -1;
                levels(2*k)   = 1;
            end
        end
        [t, y] = generate_coordinates(levels);
    end

    function [t, y] = calc_differential_manchester(bits)
        % Manchester Diferencial
        levels = zeros(1, 22);
        prev = -1;
        for k = 1:11
            if bits(k) == 0
                levels(2*k-1) = -prev;
                levels(2*k)   = prev;
            else
                levels(2*k-1) = prev;
                levels(2*k)   = -prev;
            end
            prev = levels(2*k);
        end
        [t, y] = generate_coordinates(levels);
    end

    function [t, y] = generate_coordinates(levels)
        % Genera un tren de pulsos con transiciones perfectamente verticales
        t = 0;
        y = levels(1);
        for idx = 1:length(levels)
            t_start = (idx - 1) * 0.5;
            t_end = idx * 0.5;
            if idx > 1 && levels(idx) ~= levels(idx-1)
                t = [t, t_start, t_start];
                y = [y, levels(idx-1), levels(idx)];
            end
            t = [t, t_end];
            y = [y, levels(idx)];
        end
    end
end
