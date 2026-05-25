function analizador_senales
    % ANALIZADOR_SENALES - Simulador de Señales Periódicas y Serie de Fourier
    % Programa con interfaz gráfica para graficar una señal senoidal y su 
    % aproximación a una señal cuadrada mediante suma de senoidales.

    % 1. Configuración de la Ventana Principal (uifigure)
    fig = uifigure('Name', 'Simulador de Señales y Serie de Fourier', ...
                   'Position', [100, 100, 850, 520], ...
                   'Resize', 'on');
    movegui(fig, 'center');
    
    % Colores de la paleta
    color_sine = [0.0, 0.45, 0.74];    % Azul elegante para la senoide
    color_square = [0.85, 0.33, 0.1];  % Naranja/Rojo para la aproximación
    
    % 2. Layout Principal (2 columnas: Controles a la izquierda, Gráficos a la derecha)
    mainLayout = uigridlayout(fig, [1, 2]);
    mainLayout.ColumnWidth = {250, '1x'};
    mainLayout.Padding = [15, 15, 15, 15];
    mainLayout.ColumnSpacing = 15;
    
    % 3. Panel de Parámetros (Columna Izquierda)
    paramPanel = uipanel(mainLayout, ...
                         'Title', 'Parámetros de Entrada', ...
                         'FontWeight', 'bold', ...
                         'FontName', 'Segoe UI', ...
                         'FontSize', 11);
    paramPanel.Layout.Row = 1;
    paramPanel.Layout.Column = 1;
    
    % Grid para organizar los controles verticalmente
    paramGrid = uigridlayout(paramPanel, [10, 1]);
    paramGrid.RowHeight = {18, 30, 18, 30, 18, 30, 18, 30, 20, 38};
    paramGrid.RowSpacing = 5;
    paramGrid.Padding = [10, 10, 10, 10];
    
    % Fila 1 y 2: Amplitud (A)
    uilabel(paramGrid, 'Text', 'Amplitud (A):', ...
            'FontName', 'Segoe UI', 'FontWeight', 'bold');
    editA = uieditfield(paramGrid, 'numeric', ...
                        'Value', 3.0, ...
                        'FontName', 'Segoe UI', ...
                        'ValueChangedFcn', @validateAndPlot);
    
    % Fila 3 y 4: Frecuencia (f)
    uilabel(paramGrid, 'Text', 'Frecuencia (f) [Hz]:', ...
            'FontName', 'Segoe UI', 'FontWeight', 'bold');
    editF = uieditfield(paramGrid, 'numeric', ...
                        'Value', 1.0, ...
                        'FontName', 'Segoe UI', ...
                        'ValueChangedFcn', @validateAndPlot);
    
    % Fila 5 y 6: Fase (phi)
    uilabel(paramGrid, 'Text', 'Fase (\phi) [grados]:', ...
            'FontName', 'Segoe UI', 'FontWeight', 'bold');
    editPhi = uieditfield(paramGrid, 'numeric', ...
                          'Value', 0.0, ...
                          'FontName', 'Segoe UI', ...
                          'ValueChangedFcn', @validateAndPlot);
    
    % Fila 7 y 8: Cantidad de Componentes (N)
    uilabel(paramGrid, 'Text', 'Componentes de Señal (N):', ...
            'FontName', 'Segoe UI', 'FontWeight', 'bold');
    editN = uieditfield(paramGrid, 'numeric', ...
                        'Value', 5, ...
                        'FontName', 'Segoe UI', ...
                        'ValueChangedFcn', @validateAndPlot);
    
    % Fila 10: Botón de Graficación Manual
    btnPlot = uibutton(paramGrid, 'Text', 'Graficar', ...
                       'FontName', 'Segoe UI', ...
                       'FontWeight', 'bold', ...
                       'BackgroundColor', [0.0, 0.45, 0.74], ...
                       'FontColor', [1, 1, 1], ...
                       'ButtonPushedFcn', @(~,~) updatePlots());
    btnPlot.Layout.Row = 10;
    btnPlot.Layout.Column = 1;
    
    % 4. Contenedor de Gráficos (Columna Derecha)
    plotGrid = uigridlayout(mainLayout, [2, 1]);
    plotGrid.RowHeight = {'1x', '1x'};
    plotGrid.RowSpacing = 15;
    plotGrid.Padding = [0, 0, 0, 0];
    
    % Gráfico Superior: Señal Periódica Fundamental
    axSignal = uiaxes(plotGrid);
    axSignal.Layout.Row = 1;
    axSignal.Layout.Column = 1;
    axSignal.Box = 'on';
    axSignal.GridLineStyle = ':';
    axSignal.XGrid = 'on';
    axSignal.YGrid = 'on';
    axSignal.FontName = 'Segoe UI';
    axSignal.FontSize = 9;
    
    % Gráfico Inferior: Aproximación de Señal Cuadrada
    axFourier = uiaxes(plotGrid);
    axFourier.Layout.Row = 2;
    axFourier.Layout.Column = 1;
    axFourier.Box = 'on';
    axFourier.GridLineStyle = ':';
    axFourier.XGrid = 'on';
    axFourier.YGrid = 'on';
    axFourier.FontName = 'Segoe UI';
    axFourier.FontSize = 9;
    
    % Dibujar gráficos iniciales
    updatePlots();
    
    % --- Funciones de Callback y Lógica ---
    
    function validateAndPlot(src, ~)
        % Validación de los datos ingresados
        val = src.Value;
        switch src
            case editA
                if val <= 0
                    src.Value = 3.0;
                    uialert(fig, 'La amplitud debe ser mayor que 0. Se ha restablecido a 3.0.', 'Valor Inválido');
                end
            case editF
                if val <= 0
                    src.Value = 1.0;
                    uialert(fig, 'La frecuencia debe ser mayor que 0. Se ha restablecido a 1.0.', 'Valor Inválido');
                end
            case editN
                % Redondear al entero más cercano y validar que sea >= 1
                rounded_val = round(val);
                if rounded_val < 1
                    src.Value = 1;
                    uialert(fig, 'La cantidad de componentes N debe ser al menos 1. Se ha restablecido a 1.', 'Valor Inválido');
                else
                    src.Value = rounded_val;
                end
        end
        % Actualizar los gráficos automáticamente tras la validación
        updatePlots();
    end
    
    function updatePlots()
        % Obtener valores validados
        A = editA.Value;
        f = editF.Value;
        phi_deg = editPhi.Value;
        N = editN.Value;
        
        % Convertir fase a radianes
        phi_rad = phi_deg * pi / 180;
        
        t = linspace(0, 5, 1000);
        
        % 1. Calcular Señal Senoidal Pura
        y_sine = A * sin(2*pi*f*t + phi_rad);
        
        % 2. Calcular Aproximación a Señal Cuadrada por Serie de Fourier
        % y_square = (4*A/pi) * sum_{n=1}^N ( sin((2n-1)*(2*pi*f*t + phi_rad)) / (2n-1) )
        y_square = zeros(size(t));
        for n = 1:N
            harmonic_num = 2*n - 1;
            y_square = y_square + sin(harmonic_num * (2*pi*f*t + phi_rad)) / harmonic_num;
        end
        y_square = (4 * A / pi) * y_square;
        
        % 3. Graficar Señal Senoidal
        cla(axSignal);
        plot(axSignal, t, y_sine, 'Color', color_sine, 'LineWidth', 2);
        title(axSignal, sprintf('Señal Periódica Fundamental: y(t) = A \\cdot sin(2\\pi f t + \\phi)'), ...
              'FontName', 'Segoe UI', 'FontSize', 10, 'FontWeight', 'bold');
        xlabel(axSignal, 'Tiempo [s]', 'FontName', 'Segoe UI');
        ylabel(axSignal, 'Amplitud', 'FontName', 'Segoe UI');
        axSignal.XLim = [0, 5];
        % Ajustar límites en Y con un margen del 15%
        axSignal.YLim = [-5, 5];
        
        % 4. Graficar Aproximación Serie de Fourier
        cla(axFourier);
        % Graficar también la señal cuadrada ideal de referencia para comparar
        % La señal cuadrada ideal oscila entre -A y +A con la misma frecuencia y fase
        % Usamos sign(sin(...)) para evitar la dependencia de Signal Processing Toolbox
        y_ideal_square = A * sign(sin(2*pi*f*t + phi_rad));
        plot(axFourier, t, y_ideal_square, '--', 'Color', [0.7, 0.7, 0.7], 'LineWidth', 1.2);
        hold(axFourier, 'on');
        plot(axFourier, t, y_square, 'Color', color_square, 'LineWidth', 2);
        hold(axFourier, 'off');
        
        title(axFourier, sprintf('Aproximación de Señal Cuadrada (Fourier: N = %d componentes)', N), ...
              'FontName', 'Segoe UI', 'FontSize', 10, 'FontWeight', 'bold');
        xlabel(axFourier, 'Tiempo [s]', 'FontName', 'Segoe UI');
        ylabel(axFourier, 'Amplitud', 'FontName', 'Segoe UI');
        legend(axFourier, {'Ideal', 'Aproximada'}, 'Location', 'northeast', 'FontName', 'Segoe UI');
        axFourier.XLim = [0, 5];
        % Para la señal aproximada, por el fenómeno de Gibbs, el pico supera A por ~9%, dejamos margen
        axFourier.YLim = [-5, 5];
    end
end
