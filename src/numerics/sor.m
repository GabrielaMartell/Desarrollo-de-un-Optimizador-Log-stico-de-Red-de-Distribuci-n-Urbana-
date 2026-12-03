function [x, k, hist, conv] = sor(A, b, x0, w, tol, kmax)
%SOR Sobre-relajacion sucesiva para A*x = b (w = 1 equivale a Gauss-Seidel).
%   [x, k, hist, conv] = SOR(A, b, x0, w, tol, kmax), con 0 < w < 2.
%   Para A simetrica definida positiva converge para todo w en (0,2)
%   (teorema de Ostrowski-Reich).
%   Complejidad por iteracion: O(n^2).
    validar_sistema(A, b, tol, kmax);
    if ~(w > 0 && w < 2), error('sor:omega', 'w debe estar en (0, 2).'); end
    b = b(:); x = x0(:); n = numel(b);
    hist = zeros(kmax, 1); nb = max(norm(b), realmin); conv = false;
    for k = 1:kmax
        xo = x;
        for i = 1:n
            s = b(i) - A(i,1:i-1) * x(1:i-1) - A(i,i+1:n) * x(i+1:n);
            x(i) = (1 - w) * x(i) + w * s / A(i,i);
        end
        err = norm(x - xo, inf) / max(norm(x, inf), realmin);
        hist(k) = norm(b - A*x) / nb;
        if err < tol, conv = true; break; end
    end
    hist = hist(1:k);
end
