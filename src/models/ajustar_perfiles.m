function [coefR, coefC, H, tabla] = ajustar_perfiles(dem, Hmax, umbral)
%AJUSTAR_PERFILES Modulo 1b: ajusta por minimos cuadrados los perfiles horarios
%   de demanda g_R(t) (residencial) y g_C(t) (comercial) con una base
%   trigonometrica de H armonicos. H se elige por parsimonia: el menor H cuyo
%   RMSE este a menos de 'umbral' (5 %) del mejor RMSE para H = 1..Hmax.
    if nargin < 2, Hmax = 6; end
    if nargin < 3, umbral = 0.05; end
    t = dem.hora; yR = dem.factor_residencial; yC = dem.factor_comercial;
    rmR = zeros(Hmax,1); rmC = rmR; condN = rmR; difQR = rmR;
    for h = 1:Hmax
        X = base_trigonometrica(t, h);
        [cR, info] = mc_ecuaciones_normales(X, yR);
        cC = mc_ecuaciones_normales(X, yC);
        sR = estadisticas_ajuste(X, yR, cR); sC = estadisticas_ajuste(X, yC, cC);
        rmR(h) = sR.RMSE; rmC(h) = sC.RMSE; condN(h) = info.condN;
        difQR(h) = norm(cR - mc_qr_householder(X, yR), inf);
    end
    okR = find(rmR <= (1 + umbral) * min(rmR), 1);
    okC = find(rmC <= (1 + umbral) * min(rmC), 1);
    H = max(okR, okC);
    X = base_trigonometrica(t, H);
    coefR = mc_ecuaciones_normales(X, yR);
    coefC = mc_ecuaciones_normales(X, yC);
    tabla = table((1:Hmax)', rmR, rmC, condN, difQR, ...
        'VariableNames', {'H', 'RMSE_res', 'RMSE_com', 'cond_XtX', 'dif_NE_vs_QR'});
end
