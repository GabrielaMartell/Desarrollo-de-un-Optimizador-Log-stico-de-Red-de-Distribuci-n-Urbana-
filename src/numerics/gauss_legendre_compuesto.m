function I = gauss_legendre_compuesto(f, a, b, m, p)
%GAUSS_LEGENDRE_COMPUESTO Cuadratura de Gauss-Legendre de p puntos (p = 2..4)
%   aplicada en m subintervalos. Exacta para polinomios de grado 2p-1;
%   error compuesto O(h^(2p)).
    if nargin < 5, p = 3; end
    validar_cuadratura(a, b, m, 1);
    switch p
        case 2
            xi = [-1 1] / sqrt(3);                      wi = [1 1];
        case 3
            xi = [-sqrt(3/5) 0 sqrt(3/5)];              wi = [5 8 5] / 9;
        case 4
            xi = [-0.8611363115940526 -0.3399810435848563 0.3399810435848563 0.8611363115940526];
            wi = [0.3478548451374538 0.6521451548625461 0.6521451548625461 0.3478548451374538];
        otherwise
            error('gauss_legendre:p', 'p debe ser 2, 3 o 4.');
    end
    e = linspace(a, b, m+1); I = 0;
    for k = 1:m
        c = (e(k) + e(k+1)) / 2; h = (e(k+1) - e(k)) / 2;
        fx = f(c + h*xi);
        I = I + h * sum(wi .* fx(:)');
    end
end
