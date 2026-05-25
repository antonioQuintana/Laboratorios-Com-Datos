%{ 
    Para probar cualquier tipo de gráfico, debe seleccionar
    y pegar sólo esa sección de código en la consola
    y ejecutar.
%}

% Ejemplo de señal escalon 
t = -10:0.01:10; 
f_escalon = [zeros(1, 1000), ones(1, 1001)]; 
plot(t, f_escalon);
ylim([-0.1, 1.1]); 
grid on;

% Ejemplo de señal pulso 
t=-10:0.01:10; 
f_pulso=[zeros(1,500),ones(1,1001),zeros(1,500)]; 
plot(t,f_pulso); 
ylim([-0.2, 1.2]); 
grid on;

% Ejemplo de señal sampling 
t=-10:0.01:10; 
% Señal sampling nula en t=n*pi, n=1,2,... 
f_sampling=sin(t)./t; 
plot(t,f_sampling);
ylim([-0.2, 1.2]); 
grid on;

% Señal sinc nula en t=n, n=1,2,... 
f_sinc=sinc(t); 
plot(t,f_sinc);
grid on;

% Ejemplo de señal impulso 
t=-10:0.01:10; 
f_impulso=[zeros(1,1000),1,zeros(1,1000)]; 
plot(t,f_impulso); 
ylim([-0.1, 1.1]); 
grid on;


% Ejemplo de señal triangular de periodo 0.1Hz 
% Es un caso particular de señal diente de sierra con width=0.5 
t=-10:0.01:10; 
f_triangular=sawtooth(2*pi*0.1*t,0.5); 
plot(t,f_triangular); 

% Ejemplo de señal diente de sierra de periodo 
%0.1Hz sawtooth(x,width) señal en diente de sierra 
%con periodo 2*pi para los elementos del vector x. 
%El parámetro "width" es un escalar entre 0 y 1, y 
%describe la fracción del periodo 2*pi en el que 
%ocurre el máximo. 
t=-10:0.01:10; 
width=0.10; 
f_sierra=sawtooth(2*pi*0.1*t,width); 
plot(t,f_sierra);

% Ejemplo de señal exponencial decreciente 
t=-10:0.01:10; 
% tau: constante de tiempo (RC) 
tau=200e-2; 
f_expon=exp(-t/tau); 
plot(t,f_expon); 

% Ejemplo de señal cuadrada de frecuencia 0.5Hz 
% square(x,duty) genera una onda cuadrada de periodo 2*pi con un duty cycle dado 
t=-10:0.01:10; 
duty=50; % porcentaje del periodo en el que la señal es positiva 
f_cuadrada=square(2*pi*0.5*t,duty); 
plot(t,f_cuadrada); 
ylim([-1.1, 1.1]); 
grid on;
%Ejemplo de una función seno con una frecuencia de 1 KHz.: 
f=1000; % frecuencia a 1 [KHz] 
T=1/f; % periodo 
fs=64*f; % frecuencia de muestreo 
ts=1/fs; % tiempo 
t=0: ts: 4*T 
fi=0 % defasamiento o fase 
w=2*pi*f % frecuencia 
y=sin (w*t+fi) 
plot (t, y)
ylim([-1.1, 1.1]); 
grid on;

%Ejemplo del cálculo de espectro de una señal y sus correspondientes gráficas: 
A=4; 
f=100 %Hz 
fs=4400; 
T=1/f %período de la señal 
Tm=3*T %Duración de muestra 
w0=2*pi*f 
N=50 %Número de muestras 
tao=Tm/N %Intervalo de muestreo 
t=0:tao:Tm 
fs=1/tao %Frecuencia de muestreo 
df=fs/N 
fref=-fs/2:df:fs/2 %Frecuencia de referencia 
fase=pi/6 
senoidal=A*sin(w0*t+fase) 
figure(1) %Título de la ventana 
plot (t,senoidal) %Gráfica en tiempo 
figure(3) %Título de la ventana 
tfsin=abs(fftshift(fft(senoidal))) 
%fft=transformada rápida de Fourier 
%Shift=desplazamiento de la tranformada 
stem(fref,tfsin) %Gráfica discreta de la frecuencia

%análisis de fourier para señal cuadrada
Frec=input('Frecuencia de la señal cuadrada? (Hz.)'); %5
tiempo=input('Tiempo de duración de la señal? (seg.)'); %1
fm=input('Frecuencia de muestreo? (Hz.)'); %500
tm=1/fm; %tiempo de muestra 
N=floor(tiempo/tm); 
t=0:tm:(N-1)*tm; %rango de tiempo 
c=square(Frec*2*pi*t); %generación de la señal cuadrada 
figure(1) 
plot(c) 
axis([0,Inf,-1.5,1.5]) 
title('Señal Cuadrada') 
xlabel('Tiempo en milisegundos') 
sp=abs(fft(c)); % cálculo del espectro de la señal mediante la transf. discreta de Fourier 
f=0:1/N:.5-1/N; %rango de frecuencias para graficar el espectro 
lf=floor(length(f)); 
F=100*Frec*f; 
figure(2) 
plot(F,sp(1:lf)); 
title('Espectro de Potencia') 
xlabel('Frequencia (Hz)') 
ylabel('Potencia') 

%Señal formada por suma de dos senoidales de distinta frecuencia
clear all 
Frec1=input('Frecuencia de la 1º senoidal? (Hz.)'); 
Frec2=input('Frecuencia de la 2º senoidal? (Hz.)'); 
tiempo=input('Tiempo de duración de la señal? (seg.)'); 
fm=input('frecuencia de muestreo? (Hz.)'); 
tm=1/fm; %tiempo de muestra 
N=floor(tiempo/tm); 
t = 0:tm:(N-1)*tm; %vector de tiempo muestreado a una frecuencia de fm Hz. 
x = sin(2*pi*Frec1*t)+sin(2*pi*Frec2*t); %Señal pura 
ruido=2*randn(size(t)); 
figure(1) 
subplot(121) 
plot(t(1:N/10),x(1:N/10)) 
title('Señal pura') 
subplot(122) 
plot(t(1:N/10),ruido(1:N/10)) 
title('Señal ruido') 
y = x + ruido; 
figure(2) 
plot(t(1:N/10),y(1:N/10)) 
title('Señal afectada del ruido') 
xlabel('tiempo (millisegundos)') 
Y=abs(fft(y,500)); % Transformada de Fourier analizada para 500 puntos de la señal 
f = fm*(0:250)/500; % vector de frecuencias para el gráfico del espectro 
figure(3) 
plot(f,Y(1:251)) 
title('Espectro de frecuencias') 
xlabel('frequencia (Hz)')

%%fin de archivo