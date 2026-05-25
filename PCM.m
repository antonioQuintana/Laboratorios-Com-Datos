% "fuente https://www.mathworks.com/matlabcentral/fileexchange/14484-pcm-modulation?utm_source=copilot.com"

function varargout = PCM(varargin)
% PCM M-file for PCM.fig
%      PCM was designed in order to show how PCM works
%
%      To simplify the undesrtanding of this method, the program first takes
%      a sine wave. Then you can choose a sampling scheme, and you can see
%      the output of the sampler. You can choose one out of three sampling 
%      methods.
%      If you choose natural sampling; then you will have the chance to modify
%      the sampling window, and see the effects of this change in the output of
%      the sampler.
%
%      Once you got the sampled signal you can quantize it by a method that is 
%      known as two rules and an alorithm.
%      The option Squeezing and Stretching shows the best G(x) tha minimizes 
%      the MSE. You can better understand this using the book
%      Telecommunications Demystified written by Carl Nassar. You can find
%      information about this on Chapter four of that book. 
%      You can edit the bit's number and the number of iterations of the
%      algorithm. The bigger the number of bits, the smaller the MSE.
%      The picture shows the signal after quantization, the first iteration
%      in the quantization process and the output of the quantizer
%      
%      Then, by pressing the Bit Stream button you will see the PCM output
%      of the signal that you have selected in the input area.
%      
%      Everytime you change something, you must push the button that is
%      related with the change you have just made. For example if don't
%      want to work anymore with the sine wave and you choose the random
%      signal, then you have to push the plot button in order to see the
%      plot of the random signal, and if you change of sampling method you
%      have to push the sampling button, when you changhe the sampling 
%      window. So if you change the number of codewords or the number of 
%      the iterations you will have to press the quantize button again. 

% Edit the above text to modify the response to help PCM

% Last Modified by GUIDE v2.5 14-Mar-2007 12:32:35

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @PCM_OpeningFcn, ...
                   'gui_OutputFcn',  @PCM_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before PCM is made visible.
function PCM_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to PCM (see VARARGIN)

% Choose default command line output for PCM
handles.output = hObject;
% Mantener ventana de tamaño fijo (no redimensionable)
set(hObject, 'Resize', 'on');

% Guardar unidades originales de la figura
orig_units = get(hObject, 'Units');

% Obtener tamaño de la pantalla en píxeles
set(0, 'Units', 'pixels');
screen_size = get(0, 'ScreenSize');
screen_w = screen_size(3);
screen_h = screen_size(4);

% Obtener la posición de la figura en píxeles
set(hObject, 'Units', 'pixels');
orig_pos_px = get(hObject, 'Position');
fig_w_px = orig_pos_px(3);
fig_h_px = orig_pos_px(4);

% Calcular escala óptima basada en el espacio real de pantalla (dejando margen para barra de tareas y título)
max_w = screen_w - 80;
max_h = screen_h - 150; % Margen de 150 píxeles para evitar solapamientos con la barra de tareas

scale = 0.65; % Reducción base cómoda del 65% por defecto

% Si supera los límites máximos permitidos por la pantalla, achicar más
if fig_w_px * scale > max_w
    scale = max_w / fig_w_px;
end
if fig_h_px * scale > max_h
    scale = min(scale, max_h / fig_h_px);
end

% Evitar que sea ridículamente pequeña, limitando un mínimo de 0.4
scale = max(0.40, scale);

% Escalar la posición y tamaño de letra de todos los controles y contenedores principales
% Manteniendo sus unidades originales (characters/pixels) para evitar errores de alineación
all_objs = findall(hObject);
for i = 1:length(all_objs)
    obj = all_objs(i);
    if obj ~= hObject
        try
            obj_type = get(obj, 'Type');
            if any(strcmp(obj_type, {'uicontrol', 'uipanel', 'uibuttongroup', 'axes', 'uitable'}))
                % 1. Escalar posición si no está normalizada
                obj_units = get(obj, 'Units');
                if ~strcmpi(obj_units, 'normalized')
                    pos = get(obj, 'Position');
                    set(obj, 'Position', pos * scale);
                end
                
                % 2. Escalar el tamaño de fuente si el objeto lo soporta
                % Esto evita que los textos se corten al achicar los componentes
                try
                    font_sz = get(obj, 'FontSize');
                    set(obj, 'FontSize', max(5, font_sz * scale));
                catch
                    % Ignorar si el componente no tiene propiedad FontSize
                end
            end
        catch
            % Ignorar si falla la lectura/escritura de propiedades
        end
    end
end

% Calcular nuevo tamaño y centrar la figura en la pantalla usando píxeles
new_w = fig_w_px * scale;
new_h = fig_h_px * scale;
new_left = (screen_w - new_w) / 2;
new_bottom = (screen_h - new_h) / 2;

set(hObject, 'Position', [new_left, new_bottom, new_w, new_h]);

% Restaurar las unidades originales de la figura (típicamente 'characters')
set(hObject, 'Units', orig_units);
% Update handles structure
guidata(hObject, handles);

% UIWAIT makes PCM wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = PCM_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
if (get(handles.radiobutton2,'Value') == get(handles.radiobutton2,'Max')) % Verifies if Sine wave was selected
    t=linspace(0,1,60); % Creates the time variable from 0 to 1 with a length of 60 or 60 points
    y=sin(2*pi*t); % Creates a sine wave of frequency 1 with the t vector 
    axes(handles.axesanalog) % Select the proper axes  
    plot(t,y); 
    xlabel('Time');
    ylabel('Amplitude');
    grid on;
elseif (get(handles.radiobutton3,'Value') == get(handles.radiobutton3,'Max')) % Verifies if Random signal was selected
    t=linspace(0,60,60); % Creates the time variable from 0 to 60 with a length of 60 or 60 points
    y=rand([1 60]); % Creates a random signal of length 60 or with 60 points
    axes(handles.axesanalog) % Select the proper axes    
    plot(t,y);
    xlabel('Time');
    ylabel('Amplitude');
    grid on;
end
handles.amp=y; % Saves the input signal y in the amp variable at the handles structure
handles.time=t; % Saves the input signal t in the time variable at the handles structure
guidata(gcbo,handles); % Save the changes made to the handles structure

% --- Executes on button press in pushbutton3.
function pushbutton3_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
close; % Close the application

% --- Executes on button press in pushbutton4.
function pushbutton4_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
if (get(handles.radiobutton4,'Value') == get(handles.radiobutton4,'Max'))
    t=handles.time; % recover the saved variable t from the handles structure
    y=handles.amp; % recover the saved variable y from the handles structure
    p=ones(1, length(t)); % creates a vector containing only ones 
    outideal=p.*y; % Multiplies the two vectors to get the output of an ideal sampler
    axes(handles.axessampled) % Select the proper axes
    stem(t,outideal,'ro');
    xlabel('Time');
    ylabel('Amplitude');
    grid on;
    handles.signal=outideal;
    guidata(gcbo,handles);
elseif (get(handles.radiobutton5,'Value') == get(handles.radiobutton5,'Max'))
    t=handles.time; % recover the saved variable t from the handles structure
    y=handles.amp; % recover the saved variable y from the handles structure
    p=ones(1, length(t)); % creates a vector containing only ones 
    outhold=p.*y; % Multiplies the two vectors to get the output of an ideal sampler
    axes(handles.axessampled) % Select the proper axes
    stairs(t,outhold,'r'); %Plot the signal in a stairs shape making it looks like a zero order hold sampler
    xlabel('Time');
    ylabel('Amplitude');
    grid on;
    handles.signal=outhold;
    guidata(gcbo,handles);
elseif (get(handles.radiobutton6,'Value') == get(handles.radiobutton6,'Max'))
    t=handles.time; % recover the saved variable t from the handles structure
    y=handles.amp; % recover the saved variable y from the handles structure
    test1=eval(get(handles.edit1,'String')); % Evals the value that is contained in the Edit 1
    if isnan(test1) % Test if it is a number or not. If not it displays an error message
        errordlg('You must enter a numeric value','Bad Input','modal')
    end
    lenp=length(t)/length(test1); %Calculates the length of the vector so it can make it a periodic signal with the 
    %right size so it can work properly
    p=ones(1, lenp); %  Creates a vector of only ones of lenght lenp 
    per=test1'*p; % Creates a matrix, containing lenp times the vector test1
    per=per(:); % Concatenates the columns of the matrix so it becomes a vector
    outnormal=per'.*y; % Multiplies the two vectors to get the output of a normal sampler
    axes(handles.axessampled) % Select the proper axes
    plot(t,outnormal,'r');
    xlabel('Time');
    ylabel('Amplitude');
    grid on;
    handles.signal=outnormal;
    guidata(gcbo,handles);
end

function edit1_Callback(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit1 as text
%        str2double(get(hObject,'String')) returns contents of edit1 as a double

% --- Executes during object creation, after setting all properties.
function edit1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

% --- Executes on button press in radiobutton6.
function radiobutton6_Callback(hObject, eventdata, handles)
% hObject    handle to radiobutton6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of radiobutton6
if (get(handles.radiobutton6,'Value') == get(handles.radiobutton6,'Max'))    
    set(handles.edit1,'Enable', 'on'); % Enables the Edit1 object once this radiobutton is selected
end

% --- Executes on button press in radiobutton4.
function radiobutton4_Callback(hObject, eventdata, handles)
% hObject    handle to radiobutton4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of radiobutton4
if (get(handles.radiobutton6,'Value') == get(handles.radiobutton6,'Min'))    
    set(handles.edit1,'Enable', 'off'); % Disables the Edit1 object once this radiobutton is selected
end

% --- Executes on button press in radiobutton5.
function radiobutton5_Callback(hObject, eventdata, handles)
% hObject    handle to radiobutton5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of radiobutton5
if (get(handles.radiobutton6,'Value') == get(handles.radiobutton6,'Min'))    
    set(handles.edit1,'Enable', 'off'); % Disables the Edit1 object once this radiobutton is selected
end



% --- Executes on button press in pushbutton5.
function pushbutton5_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
s=handles.signal; % Recover the saved variable s from the handles structure
t=handles.time; % Recover the saved variable t from the handles structure
if (get(handles.radiobutton7,'Value') == get(handles.radiobutton7,'Max'))
    set(handles.edit2,'Enable', 'on'); % Enables the Edit2 object  
    set(handles.edit3,'Enable', 'on'); % Enables the Edit3 object
    num=eval(get(handles.edit2,'String')); % Gets the value from the Edit2 Object
    limit=eval(get(handles.edit3,'String')); % Gets the value from the Edit3 Object
    % Creates an structure to represent the groups that are mapped from the
    % codewords
    for i=1:num
        i=int2str(i);
        i=strcat('n',i);
        r.(i)=[];
    end
    s=num*s; % Normalized the signal.
    mins=min(s); % The minimun value in the signal
    maxs=max(s); % The maximum value in the signal
    cb=linspace(mins,maxs,num); % Creates the codeblocks from mins,     
    % to maxs with num divisions
    cbd=[0:(length(cb)-1)]; % Code Created only with symbolic propueses, to
    %make easier the plotting process of the digital signal because it
    %doesn't have negative values.
    e=100; % Initialize the error.
    
    % Quantize the Signal with the algorithm described in the book
    % Telecommunications Demystified.
    for i= 1:limit;
        for j= 1:length(s)
            for k = 1:num
                temp(k)=(s(j)-cb(k))^2;
            end
            index=find(temp==min(temp));
            index=index(1);
            numind=index;
            index=int2str(index);
            index=strcat('n',index);
            r.(index)=horzcat(r.(index),s(j));
            squan(j)=cb(numind);
            squand(j)=cbd(numind);
            if (i==1)
                first=squan;
            end
        end
        err=(s-squan).^2;
        e=mean(err);
        if (e<limit/100)
            break;
        end
        for k = 1:num
            index=int2str(k);
            index=strcat('n',index);
            cbn(k)=mean(r.(index));
        end
        cb=cbn;
    end
    set(handles.text5,'Visible', 'on'); % Makes visible the text5 
    set(handles.text6,'Visible', 'on'); % Makes visible the text6
    set(handles.text6,'String', e); % Puts e on text6
    axes(handles.axesquan) % Select the proper axes
    plot(t,s,t,first,'g',t,squan,'r'); % Plots the quantized signal
    xlabel('Time');
    ylabel('Amplitude');
    legend('Original Signal','First Quantization','After Quantization');
    grid on;
    handles.quan=squan;
    handles.quand=squand;
    handles.nbit=num;
    handles.cbd=cbd;
    handles.cb=cb;
    guidata(gcbo,handles);
elseif (get(handles.radiobutton8,'Value') == get(handles.radiobutton8,'Max'))
    s=handles.signal;
    maxs=max(s);
    t=handles.time;
    [pdfs,xp]=ksdensity(s);
    index=1;
    for i=1:length(xp)
        if (xp(i)<0 & xp(i+1)>0)
            index=i;
            break
        end
    end
    pdfs=pdfs(index:end);
    xp=xp(index:end);
    pdfs=pdfs.^3;
    p=polyfit(pdfs,xp,6);
    psym=poly2sym(p);
    g=int(psym);
    gn=sym2poly(g);
    gn=polyval(gn,t);
    maxgn=max(gn);
    thefact=maxs/maxgn;
    gn=gn*thefact;
    axes(handles.axesquan) % Select the proper axes
    plot(t,gn);
    xlabel('Time');
    ylabel('Amplitude');
    legend('Best G(x) that minimizes the mse')
    grid on;
end

function edit2_Callback(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit2 as text
%        str2double(get(hObject,'String')) returns contents of edit2 as a double


% --- Executes during object creation, after setting all properties.
function edit2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit3_Callback(hObject, eventdata, handles)
% hObject    handle to edit3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit3 as text
%        str2double(get(hObject,'String')) returns contents of edit3 as a double


% --- Executes during object creation, after setting all properties.
function edit3_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end




% --- Executes on button press in radiobutton8.
function radiobutton8_Callback(hObject, eventdata, handles)
% hObject    handle to radiobutton8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
set(handles.edit2,'Enable', 'off'); 
set(handles.edit3,'Enable', 'off');
set(handles.text5,'Visible', 'off');
set(handles.text6,'Visible', 'off');
% Hint: get(hObject,'Value') returns toggle state of radiobutton8




% --- Executes on button press in radiobutton7.
function radiobutton7_Callback(hObject, eventdata, handles)
% hObject    handle to radiobutton7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
set(handles.edit2,'Enable', 'on'); 
set(handles.edit3,'Enable', 'on');
% Hint: get(hObject,'Value') returns toggle state of radiobutton7




% --- Executes during object creation, after setting all properties.
function pushbutton5_CreateFcn(hObject, eventdata, handles)
% hObject    handle to pushbutton5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called



function pushbutton6_Callback(hObject, eventdata, handles)
try
    cb = handles.cb;
    cbd=handles.cbd;
    squand=handles.quand;

    nbit=handles.nbit;
    nbit=round(sqrt(nbit));
    lsquand=length(squand);
    for i=1:lsquand
        sbin(i,:)=dec2bin(squand(i),nbit)-'0';
    end
    figure
    hold on
    [m,n]=size(sbin);
    liminf=0;
    s1={'Quantized Signal','Symbol','Digital Signal'};
    bins=dec2bin(cbd,nbit);
    col1 = num2cell(cb');       % Columna A
    col2 = num2cell(cbd');      % Columna B
    col3 = cellstr(bins);       % Columna C (convierte el arreglo de caracteres a texto)
    
    % 2. Unimos los encabezados y las columnas en una sola gran tabla
    datos_completos = [s1; col1, col2, col3];
    
    % 3. Exportamos todo de una sola vez usando la función moderna
    writecell(datos_completos, 'Output.xlsx');
    nconst=n;
    for i = 1:m
        sbint=sbin(i,:);
        timet=[liminf:n-1];
        if rem(i,2)==0
            stem(timet, sbint,'r');
        else
            stem(timet, sbint,'k');
        end
        liminf=n;
        n=n+nconst;
    end
    grid on


catch ME
    % Esto atrapará el error real y te lo mostrará en pantalla
    disp('--- ERROR REAL ATRAPADO ---');
    disp(['Mensaje: ', ME.message]);
    for k = 1:length(ME.stack)
        disp(['Falla en línea: ', num2str(ME.stack(k).line), ' de la función ', ME.stack(k).name]);
    end

    % También lanzamos una ventanita para que sea evidente
    errordlg(ME.message, 'Error de Ejecución Encontrado');
end




% --------------------------------------------------------------------
function Untitled_1_Callback(hObject, eventdata, handles)
% hObject    handle to Untitled_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
helpdlg('In order to understand this program in a deeper way, it is desirable to have the book Telecommunications Demystified of Carl Nassar, it is possible to have an electronic version of the book. You can work with the chapter four of the book.', 'Recomendations');


% --------------------------------------------------------------------
function Untitled_2_Callback(hObject, eventdata, handles)
% hObject    handle to Untitled_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)




% --- Executes on button press in pushbutton7.
function pushbutton7_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
