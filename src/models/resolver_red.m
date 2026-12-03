function [phi, info] = resolver_red(M, b, metodo, opciones)
%RESOLVER_RED Modulo 2: resuelve A*phi = b (conservacion de flujo) con un
%   metodo iterativo: 'Jacobi', 'Gauss-Seidel' o 'SOR'.
%   phi incluye el potencial del deposito (phi_1 = 0) en la primera posicion.
    if nargin < 4, opciones = struct(); end
    if ~isfield(opciones, 'tol'),  opciones.tol = 1e-10; end
    if ~isfield(opciones, 'kmax'), opciones.kmax = 5000; end
    if ~isfield(opciones, 'x0'),   opciones.x0 = zeros(M.n-1,1); end
    if ~isfield(opciones, 'w') || isempty(opciones.w), opciones.w = omega_optimo(M.A); end
    tic;
    switch lower(metodo)
        case 'jacobi'
            [x, k, hist, conv] = jacobi(M.A, b, opciones.x0, opciones.tol, opciones.kmax);
        case {'gauss-seidel', 'gauss_seidel', 'gs'}
            [x, k, hist, conv] = gauss_seidel(M.A, b, opciones.x0, opciones.tol, opciones.kmax);
        case 'sor'
            [x, k, hist, conv] = sor(M.A, b, opciones.x0, opciones.w, opciones.tol, opciones.kmax);
        otherwise
            error('resolver_red:metodo', 'Metodo desconocido: %s', metodo);
    end
    info = struct('iteraciones', k, 'historial', hist, 'convergio', conv, ...
        'tiempo_s', toc, 'w', opciones.w, 'residuo', norm(b(:) - M.A*x));
    if ~conv
        warning('resolver_red:noconv', '%s no alcanzo la tolerancia en %d iteraciones.', metodo, k);
    end
    phi = [0; x];
end
