function app_optimizador(carpeta_datos)
%APP_OPTIMIZADOR Interfaz grafica del Optimizador Logistico de Red (Version B).
%   Paneles: (1) entrada de datos y parametros, (2) escenarios, (3) visualizacion
%   en pestanas (Red, Ajuste MC, Convergencia, Integracion) y (4) indicadores clave.
%   Requiere MATLAB R2020b+.
    if nargin < 1, carpeta_datos = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data'); end
    S = struct('datos', [], 'M', [], 'carpeta', carpeta_datos, 'ultimo', []);

    fig = uifigure('Name', 'Optimizador Logistico de Red - Metodos Numericos UNSA', ...
        'Position', [60 60 1280 760]);
    g = uigridlayout(fig, [1 2]); g.ColumnWidth = {330, '1x'};

    % ================= PANEL IZQUIERDO: CONTROLES =================
    izq = uigridlayout(g, [22 2]); izq.RowHeight = repmat({26}, 1, 22); izq.ColumnWidth = {150, '1x'};
    izq.Scrollable = 'on';
    titulo(izq, 1, '1. DATOS');
    btnCargar = uibutton(izq, 'Text', 'Cargar carpeta de CSV...', 'ButtonPushedFcn', @cargar);
    btnCargar.Layout.Row = 2; btnCargar.Layout.Column = [1 2];
    lblDatos = uilabel(izq, 'Text', 'Sin datos cargados', 'FontColor', [0.5 0.5 0.5]);
    lblDatos.Layout.Row = 3; lblDatos.Layout.Column = [1 2];

    titulo(izq, 4, '2. SISTEMA ITERATIVO');
    etiqueta(izq, 5, 'Metodo');
    ddMetodo = uidropdown(izq, 'Items', {'SOR', 'Gauss-Seidel', 'Jacobi'}); ubicar(ddMetodo, 5);
    etiqueta(izq, 6, 'omega optimo auto');
    chkW = uicheckbox(izq, 'Text', '', 'Value', true, 'ValueChangedFcn', @(~,~) toggleW()); ubicar(chkW, 6);
    etiqueta(izq, 7, 'omega manual (0,2)');
    edW = uieditfield(izq, 'numeric', 'Value', 1.5, 'Enable', 'off'); ubicar(edW, 7);
    etiqueta(izq, 8, 'Tolerancia');
    edTol = uieditfield(izq, 'numeric', 'Value', 1e-10, 'ValueDisplayFormat', '%.1e'); ubicar(edTol, 8);
    etiqueta(izq, 9, 'Iteraciones max.');
    edKmax = uieditfield(izq, 'numeric', 'Value', 5000, 'RoundFractionalValues', 'on'); ubicar(edKmax, 9);

    titulo(izq, 10, '3. INTEGRACION');
    etiqueta(izq, 11, 'Regla');
    ddInt = uidropdown(izq, 'Items', {'Simpson 1/3', 'Simpson 3/8', 'Trapecio', 'Gauss-Legendre'}); ubicar(ddInt, 11);
    etiqueta(izq, 12, 'Subintervalos n');
    edN = uieditfield(izq, 'numeric', 'Value', 96, 'RoundFractionalValues', 'on'); ubicar(edN, 12);

    titulo(izq, 13, '4. ESCENARIOS');
    etiqueta(izq, 14, 'Factor demanda');
    slDem = uislider(izq, 'Limits', [0.5 2], 'Value', 1, 'MajorTicks', 0.5:0.5:2); ubicar(slDem, 14);
    etiqueta(izq, 15, 'Hora a visualizar');
    slHora = uislider(izq, 'Limits', [6 22], 'Value', 9, 'MajorTicks', 6:4:22, ...
        'ValueChangedFcn', @(~,~) dibujarRed()); ubicar(slHora, 15);
    etiqueta(izq, 16, 'Cerrar arco');
    ddCierre = uidropdown(izq, 'Items', {'Ninguno'}); ubicar(ddCierre, 16);
    etiqueta(izq, 17, 'Nueva via 5-13');
    chkNueva = uicheckbox(izq, 'Text', 'C. Colorado - Sachaca'); ubicar(chkNueva, 17);

    btnRun = uibutton(izq, 'Text', 'EJECUTAR PIPELINE', 'FontWeight', 'bold', ...
        'BackgroundColor', [0.12 0.31 0.47], 'FontColor', 'w', 'ButtonPushedFcn', @ejecutar);
    btnRun.Layout.Row = 18; btnRun.Layout.Column = [1 2];
    btnExp = uibutton(izq, 'Text', 'Exportar resultados (CSV + PNG)', 'ButtonPushedFcn', @exportar);
    btnExp.Layout.Row = 19; btnExp.Layout.Column = [1 2];

    titulo(izq, 20, 'INDICADORES CLAVE');
    kpi = uitextarea(izq, 'Editable', 'off', 'Value', {'-'}); kpi.Layout.Row = [21 22]; kpi.Layout.Column = [1 2];
    izq.RowHeight{21} = 70; izq.RowHeight{22} = 70;
    izq.RowHeight{14} = 45; izq.RowHeight{15} = 45; izq.RowHeight{18} = 34;

    % ================= PANEL DERECHO: GRAFICAS =================
    tabs = uitabgroup(g);
    tRed = uitab(tabs, 'Title', 'Red y flujos');  axRed = uiaxes(tRed, 'Position', [10 10 900 690]);
    tMC  = uitab(tabs, 'Title', 'Ajuste MC');     glMC = uigridlayout(tMC, [1 2]);
    axMC1 = uiaxes(glMC); axMC2 = uiaxes(glMC);
    tIt  = uitab(tabs, 'Title', 'Convergencia');  axIt = uiaxes(tIt, 'Position', [10 10 900 690]);
    tInt = uitab(tabs, 'Title', 'Integracion');   axInt = uiaxes(tInt, 'Position', [10 10 900 690]);
    tTab = uitab(tabs, 'Title', 'Tabla de flujos'); tabla = uitable(tTab, 'Position', [10 10 900 690]);

    if isfolder(carpeta_datos), cargarDesde(carpeta_datos); end

    % ================= CALLBACKS =================
    function cargar(~, ~)
        d = uigetdir(S.carpeta, 'Seleccione la carpeta con los 4 archivos CSV');
        figure(fig);
        if isequal(d, 0), return; end
        cargarDesde(d);
    end

    function cargarDesde(d)
        try
            S.datos = cargar_datos(d); S.carpeta = d;
            a = S.datos.arcos; nm = S.datos.nodos.nombre;
            items = [{'Ninguno'}, arrayfun(@(k) sprintf('%d: %s - %s', k, nm(a.origen(k)), nm(a.destino(k))), ...
                1:height(a), 'UniformOutput', false)];
            ddCierre.Items = items; ddCierre.Value = 'Ninguno';
            lblDatos.Text = sprintf('%d nodos, %d arcos, %d obs.', height(S.datos.nodos), height(a), height(S.datos.obs));
            lblDatos.FontColor = [0 0.45 0];
        catch err
            uialert(fig, err.message, 'Error al cargar datos');
        end
    end

    function toggleW()
        edW.Enable = ifelse(chkW.Value, 'off', 'on');
    end

    function ejecutar(~, ~)
        if isempty(S.datos), uialert(fig, 'Primero cargue los datos.', 'Sin datos'); return; end
        % ---- validacion de entradas (edge cases) ----
        if edTol.Value <= 0, uialert(fig, 'La tolerancia debe ser > 0.', 'Entrada invalida'); return; end
        if edKmax.Value < 1, uialert(fig, 'Iteraciones max. debe ser >= 1.', 'Entrada invalida'); return; end
        if ~chkW.Value && (edW.Value <= 0 || edW.Value >= 2)
            uialert(fig, 'omega debe pertenecer al intervalo (0, 2).', 'Entrada invalida'); return;
        end
        n = edN.Value; regla = ddInt.Value;
        if n < 1 || (strcmp(regla, 'Simpson 1/3') && mod(n,2)) || (strcmp(regla, 'Simpson 3/8') && mod(n,3))
            uialert(fig, 'n debe ser >= 1 (par para Simpson 1/3, multiplo de 3 para Simpson 3/8).', 'Entrada invalida'); return;
        end
        dlg = uiprogressdlg(fig, 'Title', 'Ejecutando', 'Message', 'Minimos cuadrados...', 'Indeterminate', 'on');
        try
            op = struct('factor_demanda', slDem.Value);
            if ~strcmp(ddCierre.Value, 'Ninguno')
                op.arcos_cerrados = sscanf(ddCierre.Value, '%d', 1);
            end
            if chkNueva.Value
                xy = [S.datos.nodos.x_km, S.datos.nodos.y_km]; L = 1.25 * norm(xy(5,:) - xy(13,:));
                t0 = L / 45 * 60; op.arcos_nuevos = [5 13 t0 t0/400]; op.cap_nuevos = 400;
            end
            M = construir_modelo(S.datos, op);
            dlg.Message = 'Resolviendo el sistema de red (iterativo)...';
            opIt = struct('tol', edTol.Value, 'kmax', edKmax.Value);
            if ~chkW.Value, opIt.w = edW.Value; end
            [M, info] = resolver_superposicion(M, ddMetodo.Value, opIt);
            dlg.Message = 'Integrando el costo operativo...';
            nn = n; if strcmp(regla, 'Gauss-Legendre'), nn = max(1, round(n/3)); end
            [I, soles] = integrar_costo(M, regla, nn);
            Iref = romberg(@(t) costo_operativo(M, t), M.op.t_ini, M.op.t_fin, 12);
            S.M = M; S.ultimo = struct('I', I, 'soles', soles, 'Iref', Iref, 'info', info);
            dibujarTodo(info, regla, nn);
            t = linspace(M.op.t_ini, M.op.t_fin, 321); C = costo_operativo(M, t);
            F = abs(flujos_en_t(M, t)); u = max(F ./ M.cap(:)', [], 1); [Cm, ip] = max(C);
            suave = verificar_suavidad(M);
            kpi.Value = {sprintf('Costo diario: S/ %.2f  (%s, n=%d)', soles, regla, n), ...
                sprintf('Error vs Romberg: %.2e UE*min', abs(I - Iref)), ...
                sprintf('Pico: S/ %.0f /h a las %s', Cm * M.op.costo_UEmin, hhmm(t(ip))), ...
                sprintf('Utilizacion max.: %.1f %%  | arcos > 90%%: %d', 100*max(u), sum(u > 0.9)), ...
                sprintf('%s: %d iteraciones (w = %.3f)', ddMetodo.Value, info.iteraciones, info.w), ...
                sprintf('Perfil MC: H = %d armonicos', M.H), ...
                ifelse(suave, 'Funcion de costo suave: OK', 'AVISO: flujo cambia de signo (orden reducido)')};
            close(dlg);
        catch err
            close(dlg); uialert(fig, err.message, 'Error en el pipeline');
        end
    end

    function dibujarTodo(info, regla, nn)
        M = S.M; dibujarRed();
        % --- Ajuste MC: perfiles ---
        d = S.datos.dem; tt = linspace(6, 22, 300); [gR, gC] = perfil_demanda(M, tt);
        cla(axMC1); scatter(axMC1, d.hora, d.factor_residencial, 6, [0.6 0.6 0.6], 'filled'); hold(axMC1, 'on');
        plot(axMC1, tt, gR, 'LineWidth', 2); hold(axMC1, 'off');
        title(axMC1, sprintf('Residencial (H = %d)', M.H)); xlabel(axMC1, 'Hora'); ylabel(axMC1, 'g_R(t)'); grid(axMC1, 'on');
        cla(axMC2); scatter(axMC2, d.hora, d.factor_comercial, 6, [0.6 0.6 0.6], 'filled'); hold(axMC2, 'on');
        plot(axMC2, tt, gC, 'LineWidth', 2, 'Color', [0.88 0.56 0.04]); hold(axMC2, 'off');
        title(axMC2, 'Comercial'); xlabel(axMC2, 'Hora'); ylabel(axMC2, 'g_C(t)'); grid(axMC2, 'on');
        % --- Convergencia ---
        cla(axIt); semilogy(axIt, 1:numel(info.historial), info.historial, 'LineWidth', 1.8); grid(axIt, 'on');
        xlabel(axIt, 'Iteracion k'); ylabel(axIt, '||b - A\phi_k|| / ||b||');
        title(axIt, sprintf('%s: %d iteraciones', ddMetodo.Value, info.iteraciones));
        % --- Integracion ---
        C = costo_operativo(M, tt) * M.op.costo_UEmin;
        cla(axInt); area(axInt, tt, C, 'FaceAlpha', 0.2); hold(axInt, 'on');
        plot(axInt, tt, C, 'LineWidth', 2);
        if strcmp(regla, 'Gauss-Legendre'), xn = linspace(6, 22, nn+1); else, xn = linspace(6, 22, edN.Value+1); end
        plot(axInt, xn, costo_operativo(M, xn) * M.op.costo_UEmin, 'k.', 'MarkerSize', 10); hold(axInt, 'off');
        grid(axInt, 'on'); xlabel(axInt, 'Hora'); ylabel(axInt, 'S/ por hora');
        title(axInt, sprintf('C(t): integral = S/ %.2f (%s)', S.ultimo.soles, regla));
    end

    function dibujarRed()
        if isempty(S.M), return; end
        M = S.M; t = slHora.Value; f = flujos_en_t(M, t); u = abs(f) ./ M.cap(:)';
        [gR, gC] = perfil_demanda(M, t); phi = gR*M.phiR + gC*M.phiC;
        cla(axRed); hold(axRed, 'on'); cm = turbo(256);
        for e = 1:M.E
            i = M.arcos(e,1); j = M.arcos(e,2);
            col = cm(max(1, min(256, round(255*u(e)/0.9) + 1)), :);
            plot(axRed, M.xy([i j],1), M.xy([i j],2), '-', 'Color', col, 'LineWidth', 1 + 6*abs(f(e))/max(abs(f)));
            text(axRed, mean(M.xy([i j],1)), mean(M.xy([i j],2)), sprintf('%.0f', abs(f(e))), 'FontSize', 8);
        end
        scatter(axRed, M.xy(:,1), M.xy(:,2), 160, phi, 'filled', 'MarkerEdgeColor', 'k');
        plot(axRed, M.xy(1,1), M.xy(1,2), 'rs', 'MarkerSize', 16, 'MarkerFaceColor', 'r');
        text(axRed, M.xy(:,1), M.xy(:,2) - 0.45, cellstr(M.nombres), 'HorizontalAlignment', 'center', 'FontSize', 8);
        hold(axRed, 'off'); axis(axRed, 'equal'); grid(axRed, 'on'); colorbar(axRed);
        title(axRed, sprintf('Flujos (UE/h) a las %s - color de nodo: potencial \\phi (min)', hhmm(t)));
    end

    function exportar(~, ~)
        if isempty(S.M), uialert(fig, 'Ejecute primero el pipeline.', 'Sin resultados'); return; end
        d = uigetdir(S.carpeta, 'Carpeta de destino'); figure(fig);
        if isequal(d, 0), return; end
        M = S.M; t = (M.op.t_ini:0.25:M.op.t_fin)'; F = flujos_en_t(M, t);
        T = array2table([t, costo_operativo(M, t) * M.op.costo_UEmin, F], 'VariableNames', ...
            [{'hora', 'costo_S_por_h'}, arrayfun(@(e) sprintf('f_arco_%d', e), 1:M.E, 'UniformOutput', false)]);
        writetable(T, fullfile(d, 'resultados_flujos_costo.csv'));
        writetable(M.ajuste_arcos, fullfile(d, 'ajuste_arcos.csv'));
        exportgraphics(axRed, fullfile(d, 'red_flujos.png'), 'Resolution', 200);
        exportgraphics(axInt, fullfile(d, 'costo_integral.png'), 'Resolution', 200);
        exportgraphics(axIt, fullfile(d, 'convergencia.png'), 'Resolution', 200);
        tabla.Data = T(1:4:end, 1:min(8, width(T)));
        uialert(fig, sprintf('Resultados exportados en:\n%s', d), 'Exportacion completa', 'Icon', 'success');
    end

    % ================= UTILIDADES =================
    function titulo(p, fila, txt)
        l = uilabel(p, 'Text', txt, 'FontWeight', 'bold', 'FontColor', [0.75 0.22 0.17]);
        l.Layout.Row = fila; l.Layout.Column = [1 2];
    end
    function etiqueta(p, fila, txt)
        l = uilabel(p, 'Text', txt); l.Layout.Row = fila; l.Layout.Column = 1;
    end
    function ubicar(c, fila)
        c.Layout.Row = fila; c.Layout.Column = 2;
    end
end

function s = hhmm(t)
    m = round(60*t);
    s = sprintf('%02d:%02d', floor(m/60), mod(m, 60));
end

function v = ifelse(c, a, b)
    if c, v = a; else, v = b; end
end
