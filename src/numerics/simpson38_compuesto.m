function I = simpson38_compuesto(f, a, b, n)
%SIMPSON38_COMPUESTO Regla de Simpson 3/8 compuesta (n multiplo de 3). Error O(h^4).
    validar_cuadratura(a, b, n, 3);
    x = linspace(a, b, n+1); y = f(x); h = (b - a) / n;
    w = 3 * ones(1, n+1); w(1) = 1; w(end) = 1; w(4:3:end-1) = 2;
    I = 3*h/8 * sum(w .* y(:)');
end
