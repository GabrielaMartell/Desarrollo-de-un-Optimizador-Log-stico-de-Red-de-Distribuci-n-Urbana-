function datos = cargar_datos(carpeta)
%CARGAR_DATOS Lee los 4 archivos CSV del caso de estudio y valida su contenido.
%   datos = CARGAR_DATOS(carpeta) devuelve un struct con las tablas
%   nodos, arcos, obs (observaciones de arcos) y dem (demanda horaria).
    if nargin < 1, carpeta = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data'); end
    req = {'nodos.csv', 'arcos.csv', 'observaciones_arcos.csv', 'demanda_horaria.csv'};
    for k = 1:numel(req)
        if ~isfile(fullfile(carpeta, req{k}))
            error('cargar_datos:archivo', 'No se encontro %s en %s.', req{k}, carpeta);
        end
    end
    opts = {'Delimiter', ',', 'Encoding', 'UTF-8', 'TextType', 'string'};
    datos.nodos = readtable(fullfile(carpeta, 'nodos.csv'), opts{:});
    datos.arcos = readtable(fullfile(carpeta, 'arcos.csv'), opts{:});
    datos.obs   = readtable(fullfile(carpeta, 'observaciones_arcos.csv'), opts{:});
    datos.dem   = readtable(fullfile(carpeta, 'demanda_horaria.csv'), opts{:});

    % ---- validaciones (manejo de datos corruptos) ----
    n = height(datos.nodos);
    chk = @(cond, msg) assert(cond, 'cargar_datos:formato', msg);
    chk(all(ismember({'id','nombre','x_km','y_km','tipo','demanda_base'}, datos.nodos.Properties.VariableNames)), 'nodos.csv: columnas faltantes.');
    chk(all(ismember({'id','origen','destino','longitud_km','capacidad_UEh'}, datos.arcos.Properties.VariableNames)), 'arcos.csv: columnas faltantes.');
    chk(all(datos.nodos.demanda_base >= 0), 'Existen demandas negativas.');
    chk(sum(datos.nodos.tipo == "D") == 1, 'Debe existir exactamente un deposito (tipo D).');
    chk(all(datos.arcos.origen >= 1 & datos.arcos.origen <= n & datos.arcos.destino >= 1 & datos.arcos.destino <= n), 'Arcos con nodos inexistentes.');
    chk(all(datos.arcos.capacidad_UEh > 0), 'Capacidades no positivas.');
    chk(all(isfinite(datos.obs.flujo_UEh) & isfinite(datos.obs.tiempo_min)), 'Observaciones con valores no numericos.');
    chk(all(datos.dem.hora >= 0 & datos.dem.hora <= 24), 'Horas fuera de rango [0, 24].');
    datos.carpeta = carpeta;
end
