function C = costo_operativo(M, t)
%COSTO_OPERATIVO Tasa de costo de la red C(t) [UE*min/h]:
%   C(t) = sum_e |f_e(t)| * ( c0_e + r_e*|f_e(t)| ).   Vectorizada en t.
    F = abs(flujos_en_t(M, t));
    C = sum(F .* (M.c0(:)' + M.r(:)' .* F), 2);
    C = reshape(C, size(t));
end
