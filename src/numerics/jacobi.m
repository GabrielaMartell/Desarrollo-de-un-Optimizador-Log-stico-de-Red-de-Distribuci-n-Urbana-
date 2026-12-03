function [x, k, hist, conv] = jacobi(A, b, x0, tol, kmax)
%JACOBI Metodo iterativo de Jacobi para A*x = b.
%   [x, k, hist, conv] = JACOBI(A, b, x0, tol, kmax)
%   Criterio de parada: ||x_k - x_{k-1}||_inf / ||x_k||_inf < tol.
%   hist(k) = ||b - A x_k||_2 / ||b||_2 (residuo relativo).
%   Complejidad por iteracion: O(n^2) (O(nnz) en matrices dispersas).
    validar_sistema(A, b, tol, kmax);
    b = b(:); x = x0(:); d = diag(A);
    hist = zeros(kmax, 1); nb = max(norm(b), realmin); conv = false;
    R = A - diag(d);
    for k = 1:kmax
        xn = (b - R*x) ./ d;
        err = norm(xn - x, inf) / max(norm(xn, inf), realmin);
        x = xn;
        hist(k) = norm(b - A*x) / nb;
        if err < tol, conv = true; break; end
    end
    hist = hist(1:k);
end
