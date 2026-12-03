function f = calcular_flujos(phi, M)
%CALCULAR_FLUJOS Flujo en cada arco (positivo en el sentido origen -> destino):
%   f_e = (phi_destino - phi_origen) / r_e   (condicion de optimalidad KKT).
    f = (phi(M.arcos(:,2)) - phi(M.arcos(:,1))) ./ M.r;
end
