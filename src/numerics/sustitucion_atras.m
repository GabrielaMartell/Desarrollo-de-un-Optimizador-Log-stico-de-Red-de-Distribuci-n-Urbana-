function x = sustitucion_atras(U, b)
%SUSTITUCION_ATRAS Resuelve U*x = b con U triangular superior. O(n^2).
    n = length(b); x = zeros(n,1); b = b(:);
    for i = n:-1:1
        if U(i,i) == 0, error('sustitucion_atras:singular', 'Pivote nulo en fila %d.', i); end
        x(i) = (b(i) - U(i,i+1:n) * x(i+1:n)) / U(i,i);
    end
end
