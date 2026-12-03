function [I, soles] = integrar_costo(M, metodo, n)
%INTEGRAR_COSTO Modulo 3: costo operativo diario = integral de C(t) en [t_ini, t_fin].
    f = @(t) costo_operativo(M, t);
    a = M.op.t_ini; b = M.op.t_fin;
    switch lower(metodo)
        case 'trapecio',        I = trapecio_compuesto(f, a, b, n);
        case 'simpson 1/3',     I = simpson13_compuesto(f, a, b, n);
        case 'simpson 3/8',     I = simpson38_compuesto(f, a, b, n);
        case 'gauss-legendre',  I = gauss_legendre_compuesto(f, a, b, n, 3);
        case 'romberg',         I = romberg(f, a, b, n);
        otherwise, error('integrar_costo:metodo', 'Metodo desconocido: %s', metodo);
    end
    soles = I * M.op.costo_UEmin;
end
