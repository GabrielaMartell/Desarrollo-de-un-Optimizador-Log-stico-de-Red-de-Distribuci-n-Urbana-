function c = mc_qr_householder(X, y)
%MC_QR_HOUSEHOLDER Minimos cuadrados via factorizacion QR (reflexiones de Householder).
%   Numericamente mas estable que las ecuaciones normales (cond(R) = cond(X)).
%   Complejidad: O(2 m p^2 - 2 p^3/3).
    R = double(X); q = double(y(:));
    [m, p] = size(R);
    for k = 1:p
        x = R(k:m, k);
        if x(1) >= 0, a = -norm(x); else, a = norm(x); end
        v = x; v(1) = v(1) - a;
        nv = norm(v);
        if nv == 0, continue; end
        v = v / nv;
        R(k:m, k:p) = R(k:m, k:p) - 2 * v * (v' * R(k:m, k:p));
        q(k:m) = q(k:m) - 2 * v * (v' * q(k:m));
    end
    c = sustitucion_atras(R(1:p, 1:p), q(1:p));
end
