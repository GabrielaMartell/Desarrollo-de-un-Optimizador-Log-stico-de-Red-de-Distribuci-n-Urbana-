function [M, info] = resolver_superposicion(M, metodo, opciones)
%RESOLVER_SUPERPOSICION Como A no depende de t y b(t) = gR(t)*DR + gC(t)*DC,
%   por linealidad phi(t) = gR(t)*phiR + gC(t)*phiC. Basta resolver 2 sistemas
%   con el metodo iterativo; luego el flujo en cualquier t es inmediato.
    if nargin < 2, metodo = 'SOR'; end
    if nargin < 3, opciones = struct(); end
    [phiR, iR] = resolver_red(M, M.DR(2:end), metodo, opciones);
    [phiC, iC] = resolver_red(M, M.DC(2:end), metodo, opciones);
    M.fR = calcular_flujos(phiR, M); M.fC = calcular_flujos(phiC, M);
    M.phiR = phiR; M.phiC = phiC;
    info.iteraciones = iR.iteraciones + iC.iteraciones;
    info.w = iR.w; info.historial = iR.historial; info.convergio = iR.convergio && iC.convergio;
end
