function test_iterativos(raiz)
% Verifica A*x - b ~ 0, acuerdo con solucion directa y relacion rho_GS = rho_J^2.
    datos = cargar_datos(fullfile(raiz, 'data')); M = construir_modelo(datos);
    b = M.DR(2:end) + M.DC(2:end); x0 = zeros(size(b));
    xref = M.A \ b;
    [w, rhoJ, rhoGS] = omega_optimo(M.A);
    assert(rhoJ < 1 && abs(rhoGS - rhoJ^2) < 1e-2, 'Relacion de Young no verificada.');
    [x1, k1] = jacobi(M.A, b, x0, 1e-12, 5000);
    [x2, k2] = gauss_seidel(M.A, b, x0, 1e-12, 5000);
    [x3, k3] = sor(M.A, b, x0, w, 1e-12, 5000);
    for x = {x1, x2, x3}
        assert(norm(M.A*x{1} - b) / norm(b) < 1e-9, 'Residuo demasiado grande.');
        assert(norm(x{1} - xref, inf) / norm(xref, inf) < 1e-9, 'Discrepancia con solucion directa.');
    end
    assert(k3 < k2 && k2 < k1, 'Orden esperado de velocidad: SOR < GS < Jacobi.');
    % matriz mal condicionada (pero SPD): debe converger, mas lento
    Am = [1 0.999; 0.999 1]; [~, ~, ~, conv] = sor(Am, [1; 1], [0; 0], 1.5, 1e-10, 1e5);
    assert(conv, 'SOR no convergio en matriz mal condicionada SPD.');
    % conservacion de flujo en cada nodo de demanda
    M = resolver_superposicion(M, 'SOR', struct('tol', 1e-12)); F = flujos_en_t(M, 12);
    neto = zeros(M.n,1);
    for e = 1:M.E
        neto(M.arcos(e,2)) = neto(M.arcos(e,2)) + F(e);
        neto(M.arcos(e,1)) = neto(M.arcos(e,1)) - F(e);
    end
    [gR, gC] = perfil_demanda(M, 12);
    assert(norm(neto(2:end) - (gR*M.DR(2:end) + gC*M.DC(2:end)), inf) < 1e-6, 'No se conserva el flujo.');
    assert(abs(sum(neto)) < 1e-6, 'El deposito no abastece exactamente la demanda total.');
end
