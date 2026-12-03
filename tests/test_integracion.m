function test_integracion(~)
% Ordenes de convergencia con una funcion de integral analitica conocida.
    f = @(t) exp(-t/5) .* sin(t); a = 0; b = 4;
    Iex = (5/26) * (5 - exp(-4/5) * (5*cos(4) + sin(4)));
    e = @(I) abs(I - Iex);
    pT = log2(e(trapecio_compuesto(f,a,b,32)) / e(trapecio_compuesto(f,a,b,64)));
    pS = log2(e(simpson13_compuesto(f,a,b,32)) / e(simpson13_compuesto(f,a,b,64)));
    p8 = log2(e(simpson38_compuesto(f,a,b,48)) / e(simpson38_compuesto(f,a,b,96)));
    pG = log2(e(gauss_legendre_compuesto(f,a,b,8,3)) / e(gauss_legendre_compuesto(f,a,b,16,3)));
    assert(abs(pT - 2) < 0.1 && abs(pS - 4) < 0.15 && abs(p8 - 4) < 0.15 && pG > 5.5, 'Ordenes incorrectos.');
    assert(e(romberg(f, a, b, 8)) < 1e-12, 'Romberg impreciso.');
    % exactitud polinomial
    assert(abs(simpson13_compuesto(@(x) x.^3, 0, 2, 2) - 4) < 1e-14);
    assert(abs(gauss_legendre_compuesto(@(x) x.^5, 0, 1, 1, 3) - 1/6) < 1e-14);
end
