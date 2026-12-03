function [c0, r, R2, RMSE] = ajustar_arcos(obs, E)
%AJUSTAR_ARCOS Modulo 1a: regresion lineal por minimos cuadrados de la
%   funcion de costo de cada arco  t_e(f) = c0_e + r_e * f.
%   c0_e : tiempo a flujo libre (min);  r_e : resistencia de congestion (min por UE/h).
    c0 = zeros(E,1); r = zeros(E,1); R2 = zeros(E,1); RMSE = zeros(E,1);
    for e = 1:E
        o = obs(obs.arco == e, :);
        if height(o) < 3, error('ajustar_arcos:datos', 'Arco %d con menos de 3 observaciones.', e); end
        X = [ones(height(o),1), o.flujo_UEh];
        c = mc_ecuaciones_normales(X, o.tiempo_min);
        if c(2) <= 0
            error('ajustar_arcos:resistencia', 'Arco %d: resistencia estimada no positiva (r = %.4g).', e, c(2));
        end
        s = estadisticas_ajuste(X, o.tiempo_min, c);
        c0(e) = c(1); r(e) = c(2); R2(e) = s.R2; RMSE(e) = s.RMSE;
    end
end
