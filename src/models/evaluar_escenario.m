function R = evaluar_escenario(datos, opciones, metodo_int, n_int)
%EVALUAR_ESCENARIO Pipeline completo MC -> Iterativo -> Integracion para un escenario.
    if nargin < 3, metodo_int = 'Simpson 1/3'; end
    if nargin < 4, n_int = 96; end
    M = construir_modelo(datos, opciones);
    [M, info] = resolver_superposicion(M, 'SOR', struct('tol', 1e-12));
    [I, soles] = integrar_costo(M, metodo_int, n_int);
    t = linspace(M.op.t_ini, M.op.t_fin, 321);
    C = costo_operativo(M, t); F = abs(flujos_en_t(M, t));
    u = max(F ./ M.cap(:)', [], 1);
    [Cmax, ip] = max(C);
    R = struct('modelo', M, 'UEmin', I, 'soles', soles, 'pico', Cmax * M.op.costo_UEmin, ...
        'hora_pico', t(ip), 'util_max', max(u), 'arcos_sobre_90', sum(u > 0.9), ...
        'iteraciones', info.iteraciones, 'w', info.w);
end
