function [gR, gC] = perfil_demanda(M, t)
%PERFIL_DEMANDA Evalua los perfiles ajustados por MC en los instantes t (horas).
    X = base_trigonometrica(t, M.H);
    gR = X * M.coefR; gC = X * M.coefC;
end
