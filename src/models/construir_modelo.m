function M = construir_modelo(datos, opciones)
%CONSTRUIR_MODELO Ejecuta la etapa de minimos cuadrados y arma el modelo de red.
%   opciones (opcional): .factor_demanda (1), .arcos_cerrados ([]),
%   .arcos_nuevos (k x 4: [origen destino c0 r]), .cap_nuevos, .costo_UEmin (0.75)
    if nargin < 2, opciones = struct(); end
    op = completar(opciones, struct('factor_demanda', 1, 'arcos_cerrados', [], ...
        'arcos_nuevos', zeros(0,4), 'cap_nuevos', zeros(0,1), 'costo_UEmin', 0.75, ...
        't_ini', 6, 't_fin', 22));
    M.nombres = datos.nodos.nombre; M.xy = [datos.nodos.x_km, datos.nodos.y_km];
    M.n = height(datos.nodos);
    E = height(datos.arcos);
    [c0, r, R2, RMSE] = ajustar_arcos(datos.obs, E);
    arcos = [datos.arcos.origen, datos.arcos.destino]; cap = datos.arcos.capacidad_UEh;
    M.ajuste_arcos = table((1:E)', arcos(:,1), arcos(:,2), c0, r, R2, RMSE, ...
        'VariableNames', {'arco','origen','destino','c0_min','r_min_por_UEh','R2','RMSE'});
    % escenarios: cierre / nuevas vias
    activos = true(E,1); activos(op.arcos_cerrados) = false;
    arcos = arcos(activos,:); c0 = c0(activos); r = r(activos); cap = cap(activos);
    M.id_arco = [find(activos); zeros(size(op.arcos_nuevos,1),1)];
    if ~isempty(op.arcos_nuevos)
        arcos = [arcos; op.arcos_nuevos(:,1:2)]; c0 = [c0; op.arcos_nuevos(:,3)];
        r = [r; op.arcos_nuevos(:,4)]; cap = [cap; op.cap_nuevos(:)];
    end
    M.arcos = arcos; M.c0 = c0; M.r = r; M.cap = cap; M.E = size(arcos,1);
    % perfiles de demanda
    [M.coefR, M.coefC, M.H, M.tabla_H] = ajustar_perfiles(datos.dem);
    dep = find(datos.nodos.tipo == "D");
    if dep ~= 1, error('construir_modelo:deposito', 'El deposito debe ser el nodo 1.'); end
    Db = datos.nodos.demanda_base * op.factor_demanda;
    M.DR = Db .* (datos.nodos.tipo == "R");
    M.DC = Db .* (datos.nodos.tipo == "C");
    M.op = op;
    % sistema lineal reducido (nodo 1 = referencia, phi_1 = 0)
    L = construir_laplaciano(M.r, M.arcos, M.n);
    M.A = L(2:end, 2:end);
    verificar_conexion(M);
end

function s = completar(s, def)
    f = fieldnames(def);
    for k = 1:numel(f)
        if ~isfield(s, f{k}), s.(f{k}) = def.(f{k}); end
    end
end

function verificar_conexion(M)
% Si la red queda desconectada, A es singular: se detecta con un recorrido BFS.
    visit = false(M.n,1); visit(1) = true; cola = 1;
    while ~isempty(cola)
        u = cola(1); cola(1) = [];
        vec = [M.arcos(M.arcos(:,1)==u, 2); M.arcos(M.arcos(:,2)==u, 1)];
        nuevos = vec(~visit(vec)); visit(nuevos) = true; cola = [cola; nuevos]; %#ok<AGROW>
    end
    if ~all(visit)
        error('construir_modelo:desconectada', 'La red queda desconectada (nodos: %s). El sistema seria singular.', ...
            strjoin(string(M.nombres(~visit)), ', '));
    end
end
