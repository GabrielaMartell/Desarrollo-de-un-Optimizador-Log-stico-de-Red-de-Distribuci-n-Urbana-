%MAIN Punto de entrada del Optimizador Logistico de Red (Version B).
%   Agrega las rutas del proyecto y abre la interfaz grafica.
%   Requiere MATLAB R2020b o superior (uifigure, uigridlayout, exportgraphics).
raiz = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(raiz, 'src')));
app_optimizador(fullfile(raiz, 'data'));
