function L = construir_laplaciano(r, arcos, n)
%CONSTRUIR_LAPLACIANO Matriz laplaciana ponderada L = B * diag(1./r) * B'.
%   L(i,i) = suma de conductancias incidentes; L(i,j) = -1/r_e si (i,j) es arco.
    if any(r <= 0), error('laplaciano:r', 'Todas las resistencias deben ser positivas.'); end
    L = zeros(n);
    for e = 1:size(arcos,1)
        i = arcos(e,1); j = arcos(e,2); g = 1 / r(e);
        L(i,i) = L(i,i) + g;  L(j,j) = L(j,j) + g;
        L(i,j) = L(i,j) - g;  L(j,i) = L(j,i) - g;
    end
end
