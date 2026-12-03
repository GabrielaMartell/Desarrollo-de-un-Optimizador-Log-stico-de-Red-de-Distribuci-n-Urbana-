function s = estadisticas_ajuste(X, y, c)
%ESTADISTICAS_AJUSTE R^2, RMSE, AIC y BIC de un ajuste lineal y ~ X*c.
    y = y(:); e = y - X*c; [m, p] = size(X);
    sse = e' * e; sst = sum((y - mean(y)).^2);
    s.R2   = 1 - sse / sst;
    s.RMSE = sqrt(sse / m);
    s.AIC  = m * log(sse / m) + 2 * p;
    s.BIC  = m * log(sse / m) + p * log(m);
    s.residuos = e;
end
