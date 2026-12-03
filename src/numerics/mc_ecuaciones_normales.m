function [c, info] = mc_ecuaciones_normales(X, y)
%MC_ECUACIONES_NORMALES Minimos cuadrados lineales via (X'X)c = X'y + Cholesky.
%   [c, info] = MC_ECUACIONES_NORMALES(X, y)
%   Entrada : X (m x p) matriz de diseno (m >= p, rango completo), y (m x 1).
%   Salida  : c (p x 1) coeficientes; info.condN = cond(X'X) (diagnostico).
%   Complejidad: O(m p^2 + p^3/3).
    y = y(:);
    [m, p] = size(X);
    if m < p, error('mc:subdeterminado', 'Se requieren al menos %d observaciones.', p); end
    if any(~isfinite(X(:))) || any(~isfinite(y)), error('mc:datos', 'Datos con NaN/Inf.'); end
    N = X' * X;  d = X' * y;
    L = cholesky_propia(N);
    c = sustitucion_atras(L', sustitucion_adelante(L, d));
    info.condN = cond(N);   % solo diagnostico
end
