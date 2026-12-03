function test_minimos_cuadrados(~)
% Recupera coeficientes conocidos y compara ecuaciones normales vs QR.
    rng(1); t = linspace(0, 10, 200)';
    X = [ones(size(t)) t t.^2]; c_true = [2; -0.5; 0.03];
    y = X*c_true;                                   % sin ruido: debe ser exacto
    c1 = mc_ecuaciones_normales(X, y); c2 = mc_qr_householder(X, y);
    assert(norm(c1 - c_true, inf) < 1e-8, 'Ecuaciones normales no recuperan c.');
    assert(norm(c2 - c_true, inf) < 1e-10, 'QR no recupera c.');
    s = estadisticas_ajuste(X, y + 0.01*randn(size(y)), c1);
    assert(s.R2 > 0.99, 'R2 inesperado.');
    A = [4 2; 2 3]; L = cholesky_propia(A); assert(norm(L*L' - A) < 1e-12);
    try, cholesky_propia([1 2; 2 1]); error('x:y', 'no detecto no-SPD');
    catch e, assert(strcmp(e.identifier, 'cholesky_propia:noSPD')); end
end
