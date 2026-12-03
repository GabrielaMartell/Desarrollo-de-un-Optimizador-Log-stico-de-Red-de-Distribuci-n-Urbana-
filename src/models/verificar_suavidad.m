function [ok, arcos_cruce] = verificar_suavidad(M, t)
%VERIFICAR_SUAVIDAD Detecta arcos cuyo flujo cambia de signo en la ventana
%   (|f| no es derivable alli y las reglas de orden alto pierden orden).
    if nargin < 2, t = linspace(M.op.t_ini, M.op.t_fin, 641); end
    F = flujos_en_t(M, t);
    s = sign(F);
    arcos_cruce = find(any(s ~= s(1,:), 1));
    ok = isempty(arcos_cruce);
end
