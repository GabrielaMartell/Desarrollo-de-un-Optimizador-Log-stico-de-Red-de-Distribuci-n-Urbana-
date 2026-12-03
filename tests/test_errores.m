function test_errores(raiz)
% Casos borde: entradas invalidas deben producir errores controlados.
    esperaError(@() trapecio_compuesto(@sin, 0, 1, 0), 'cuadratura:n');
    esperaError(@() simpson13_compuesto(@sin, 0, 1, 3), 'cuadratura:n');
    esperaError(@() simpson13_compuesto(@sin, 1, 0, 4), 'cuadratura:intervalo');
    esperaError(@() sor(eye(2), [1;1], [0;0], 2.5, 1e-8, 10), 'sor:omega');
    esperaError(@() jacobi([0 1; 1 0], [1;1], [0;0], 1e-8, 10), 'iterativo:diag');
    esperaError(@() jacobi(eye(2), [1;1], [0;0], -1, 10), 'iterativo:tol');
    esperaError(@() cargar_datos(fullfile(raiz, 'no_existe')), 'cargar_datos:archivo');
    datos = cargar_datos(fullfile(raiz, 'data'));
    % aislar Tiabaya (nodo 14) cerrando sus dos arcos -> red desconectada
    idx = find(datos.arcos.origen == 14 | datos.arcos.destino == 14);
    esperaError(@() construir_modelo(datos, struct('arcos_cerrados', idx)), 'construir_modelo:desconectada');
end

function esperaError(fn, id)
    try
        fn();
    catch e
        assert(strcmp(e.identifier, id), 'Se esperaba %s y se obtuvo %s.', id, e.identifier); return;
    end
    error('test:sinError', 'No se lanzo el error %s.', id);
end
