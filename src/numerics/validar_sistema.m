function validar_sistema(A, b, tol, kmax)
%VALIDAR_SISTEMA Comprobaciones previas comunes a los metodos iterativos.
    [n, m] = size(A);
    if n ~= m, error('iterativo:dim', 'A debe ser cuadrada.'); end
    if numel(b) ~= n, error('iterativo:dim', 'Dimensiones de A y b incompatibles.'); end
    if any(diag(A) == 0), error('iterativo:diag', 'Elemento diagonal nulo: el metodo no es aplicable.'); end
    if ~(tol > 0), error('iterativo:tol', 'La tolerancia debe ser positiva.'); end
    if ~(kmax >= 1 && kmax == round(kmax)), error('iterativo:kmax', 'kmax debe ser un entero >= 1.'); end
    if any(~isfinite(A(:))) || any(~isfinite(b(:))), error('iterativo:datos', 'A o b contienen NaN/Inf.'); end
end
