function I = simpson13_compuesto(f, a, b, n)
%SIMPSON13_COMPUESTO Regla de Simpson 1/3 compuesta (n par). Error O(h^4).
    validar_cuadratura(a, b, n, 2);
    x = linspace(a, b, n+1); y = f(x); h = (b - a) / n;
    I = h/3 * (y(1) + 4*sum(y(2:2:end-1)) + 2*sum(y(3:2:end-2)) + y(end));
end
