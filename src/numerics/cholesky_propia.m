function L = cholesky_propia(A)
%CHOLESKY_PROPIA Factorizacion de Cholesky A = L*L' (implementacion propia).
%   L = CHOLESKY_PROPIA(A) devuelve L triangular inferior para A simetrica
%   definida positiva. Lanza error si A no es SPD.
%   Entrada : A (n x n) simetrica definida positiva.
%   Salida  : L (n x n) triangular inferior con diagonal positiva.
%   Complejidad: O(n^3/3) flops.
    [n, m] = size(A);
    if n ~= m, error('cholesky_propia:dim', 'La matriz debe ser cuadrada.'); end
    if norm(A - A', inf) > 1e-10 * max(1, norm(A, inf))
        error('cholesky_propia:simetria', 'La matriz no es simetrica.');
    end
    L = zeros(n);
    for j = 1:n
        s = A(j,j) - L(j,1:j-1) * L(j,1:j-1)';
        if s <= 0
            error('cholesky_propia:noSPD', 'La matriz no es definida positiva (pivote %d = %.3e).', j, s);
        end
        L(j,j) = sqrt(s);
        for i = j+1:n
            L(i,j) = (A(i,j) - L(i,1:j-1) * L(j,1:j-1)') / L(j,j);
        end
    end
end
