function rho = radio_espectral(T, kmax)
%RADIO_ESPECTRAL Estima rho(T) con el metodo de la potencia (implementacion propia).
%   Usa el cociente ||T^(k+2) v|| / ||T^k v|| (raiz cuadrada) para ser robusto
%   cuando T tiene autovalores dominantes +rho y -rho.
    if nargin < 2, kmax = 2000; end
    n = size(T,1); v = ones(n,1) / sqrt(n); rho = 0;
    for k = 1:kmax
        v1 = T*v; v2 = T*v1;
        nv2 = norm(v2);
        if nv2 == 0, rho = 0; return; end
        rn = sqrt(nv2 / norm(v));
        v = v2 / nv2;
        if abs(rn - rho) < 1e-12 * max(1, rn), rho = rn; return; end
        rho = rn;
    end
end
