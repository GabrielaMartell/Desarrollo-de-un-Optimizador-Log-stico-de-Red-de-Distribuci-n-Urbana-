function y = sustitucion_adelante(L, b)
%SUSTITUCION_ADELANTE Resuelve L*y = b con L triangular inferior. O(n^2).
    n = length(b); y = zeros(n,1); b = b(:);
    for i = 1:n
        if L(i,i) == 0, error('sustitucion_adelante:singular', 'Pivote nulo en fila %d.', i); end
        y(i) = (b(i) - L(i,1:i-1) * y(1:i-1)) / L(i,i);
    end
end
