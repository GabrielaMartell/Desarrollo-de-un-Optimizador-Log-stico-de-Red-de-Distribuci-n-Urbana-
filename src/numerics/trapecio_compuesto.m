function I = trapecio_compuesto(f, a, b, n)
%TRAPECIO_COMPUESTO Regla del trapecio compuesta con n subintervalos. Error O(h^2).
%   f debe aceptar vectores (vectorizada).
    validar_cuadratura(a, b, n, 1);
    x = linspace(a, b, n+1); y = f(x); h = (b - a) / n;
    I = h * (y(1)/2 + sum(y(2:end-1)) + y(end)/2);
end
