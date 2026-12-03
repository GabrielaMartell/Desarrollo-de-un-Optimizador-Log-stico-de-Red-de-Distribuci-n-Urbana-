function validar_cuadratura(a, b, n, multiplo)
%VALIDAR_CUADRATURA Comprobaciones de entrada para las reglas de integracion.
    if ~(isfinite(a) && isfinite(b)) || b <= a
        error('cuadratura:intervalo', 'Se requiere a < b finitos.');
    end
    if ~(n >= 1 && n == round(n)) || mod(n, multiplo) ~= 0
        error('cuadratura:n', 'n debe ser entero positivo y multiplo de %d.', multiplo);
    end
end
