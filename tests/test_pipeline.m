function test_pipeline(raiz)
% Prueba de integracion end-to-end: CSV -> MC -> SOR -> Simpson.
    datos = cargar_datos(fullfile(raiz, 'data'));
    R = evaluar_escenario(datos, struct(), 'Simpson 1/3', 96);
    assert(R.soles > 0 && isfinite(R.soles), 'Costo invalido.');
    assert(R.modelo.H >= 1 && all(R.modelo.ajuste_arcos.R2 > 0.9), 'Ajuste deficiente.');
    % superposicion == resolver directamente en t = 9.5
    M = R.modelo; [gR, gC] = perfil_demanda(M, 9.5);
    phi = resolver_red(M, gR*M.DR(2:end) + gC*M.DC(2:end), 'SOR', struct('tol', 1e-12));
    assert(norm(calcular_flujos(phi, M) - flujos_en_t(M, 9.5)', inf) < 1e-6, 'Superposicion falla.');
    % volumen diario: integral numerica vs analitica de la base trigonometrica
    g = @(t) sum(base_trigonometrica(t, M.H) * [M.coefR M.coefC] .* [sum(M.DR) sum(M.DC)], 2)';
    w = 2*pi/24; c = M.coefR*sum(M.DR) + M.coefC*sum(M.DC); Vex = c(1)*16;
    for h = 1:M.H
        Vex = Vex + c(2*h)*(sin(h*w*22) - sin(h*w*6))/(h*w) - c(2*h+1)*(cos(h*w*22) - cos(h*w*6))/(h*w);
    end
    assert(abs(simpson13_compuesto(g, 6, 22, 96) - Vex) / Vex < 1e-6, 'Volumen diario inconsistente.');
end
