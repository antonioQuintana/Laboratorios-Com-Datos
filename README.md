# Laboratorios de Comunicaciones de Datos - MATLAB

Este repositorio contiene las aplicaciones y scripts en MATLAB correspondientes a las prácticas de laboratorio de Comunicaciones de Datos. Incluye simuladores visuales interactivos (GUIs) desarrollados con `uifigure` y App Designer / GUIDE, así como scripts de cálculo y análisis teórico.

---

## 🚀 Cómo utilizar los archivos

Todos los programas se pueden ejecutar directamente desde la **Ventana de Comandos (Command Window)** de MATLAB o haciendo clic en el botón **Run** (Ejecutar) en el Editor de MATLAB.

### 📋 Estructura de Archivos por Laboratorio

### 📁 Laboratorio 1: Señales y Espectros
*   **[L1_analizador_senales.m](L1_analizador_senales.m)** (o `analizador_senales.m`):
    *   **Tipo:** Interfaz Gráfica (GUI).
    *   **Uso:** Simula una señal senoidal pura y grafica la aproximación de una señal cuadrada utilizando la Serie de Fourier (permitiendo ajustar amplitud, frecuencia, fase y número de armónicos $N$).
    *   **Ejecución:** Escribir `L1_analizador_senales` o `analizador_senales` en la consola.
*   **[L1_seniales_espectros.m](L1_seniales_espectros.m)**:
    *   **Tipo:** Script de consola.
    *   **Uso:** Contiene ejemplos de generación y análisis de espectro para diversos tipos de señales (escalón, pulso, sampling, sinc, triangular, exponencial, ruido, etc.).
    *   **Ejecución:** Seleccionar el bloque de código deseado y ejecutarlo directamente en la consola.

### 📁 Laboratorio 2: Capacidad de Canal y BER
*   **[L2_Nyquist_Shannon.m](L2_Nyquist_Shannon.m)**:
    *   **Tipo:** Script de consola.
    *   **Uso:** Grafica y compara la capacidad de canal según los teoremas de Nyquist (canal ideal) y Shannon (canal con ruido) en función del ancho de banda.
    *   **Ejecución:** Escribir `L2_Nyquist_Shannon` en la consola.
*   **[L2_capacidad_canal.m](L2_capacidad_canal.m)** (o `capacidad_canal.m`):
    *   **Tipo:** Interfaz Gráfica (GUI).
    *   **Uso:** Calculador interactivo de capacidad de canal optimizado para pantallas pequeñas. Permite variar de forma independiente el Ancho de Banda, los Niveles de señal (M) y la relación Señal/Ruido (SNR).
    *   **Ejecución:** Escribir `L2_capacidad_canal` o `capacidad_canal` en la consola.
*   **[L2_curvas_BER.m](L2_curvas_BER.m)**:
    *   **Tipo:** Script de consola.
    *   **Uso:** Grafica curvas teóricas de BER (Bit Error Rate) vs Eb/N0 para modulaciones BPSK, 8-QAM, 16-QAM y 32-QAM en un canal AWGN, e incluye la línea de referencia de BER = $10^{-4}$.
    *   **Ejecución:** Escribir `L2_curvas_BER` en la consola.

### 📁 Laboratorio 3: Codificación Digital y PCM
*   **[L3_codificacion_digital.m](L3_codificacion_digital.m)** (o `codificacion_digital.m`):
    *   **Tipo:** Interfaz Gráfica (GUI).
    *   **Uso:** Recibe una secuencia digital de 11 bits y grafica las ondas de codificación de línea: NRZ-L, NRZI, Bipolar-AMI, Pseudoternario, Manchester y Manchester Diferencial.
    *   **Ejecución:** Escribir `L3_codificacion_digital` o `codificacion_digital` en la consola.
*   **[PCM.m](PCM.m)** y **[PCM.fig](PCM.fig)**:
    *   **Obtenido en:** https://www.mathworks.com/matlabcentral/fileexchange/14484-pcm-modulation?utm_source=copilot.com  
    *   **Tipo:** Interfaz Gráfica (GUI - GUIDE).
    *   **Uso:** Simulador completo de modulación PCM. Permite graficar la señal analógica, realizar muestreo (ideal, natural, zero-order hold), cuantizar la señal mediante iteraciones y generar el flujo binario final.
    *   **Ejecución:** Escribir `PCM` en la consola.

> [!IMPORTANT]
> ### ⚠️ Advertencia crítica para el uso de `PCM` en MATLAB Online
> Cuando se presiona el botón **Bit Stream** en la interfaz de PCM, el programa calcula el flujo binario, lo grafica y exporta una tabla comparativa a un archivo Excel llamado `Output.xlsx` en la carpeta actual del proyecto.
> 
> **En MATLAB Online**, si este archivo `Output.xlsx` ya existe en tu directorio de archivos, MATLAB Online no podrá sobrescribirlo correctamente debido a bloqueos de permisos concurrentes o almacenamiento web, lo cual provoca un **error de ejecución** que detiene el simulador.
> 
> * **Solución:** **Cada vez que vayas a presionar el botón "Bit Stream", asegúrate de eliminar previamente el archivo `Output.xlsx`** del panel de archivos de MATLAB Online (clic derecho sobre `Output.xlsx` -> *Delete*).

### 📁 Laboratorio 4: Antenas y Propagación
*   **[L4_calculo_distancia_LOS.m](L4_calculo_distancia_LOS.m)**:
    *   **Tipo:** Interfaz Gráfica (GUI).
    *   **Uso:** Calcula la distancia máxima de línea de vista (LOS) entre dos antenas terrestres dadas sus alturas en metros. Además, muestra una gráfica de proyección variando la altura de la segunda antena.
    *   **Ejecución:** Escribir `calc_los` en la consola.
*   **[L4_calculo_ganacia.m](L4_calculo_ganacia.m)**:
    *   **Tipo:** Interfaz Gráfica (GUI).
    *   **Uso:** Calcula la ganancia de una antena parabólica según su diámetro (m) y frecuencia de operación (GHz). Muestra las gráficas proyectadas de Ganancia vs. Frecuencia y Ganancia vs. Diámetro.
    *   **Ejecución:** Escribir `calc_ganancia` en la consola.

---

## 🛠️ Requisitos
*   **MATLAB** (R2020a o posterior recomendado, compatible con MATLAB Online).
*   No requiere Toolboxes adicionales de comunicaciones complejas (las fórmulas se calculan de manera nativa utilizando funciones base como `erfc` o `writecell`).
