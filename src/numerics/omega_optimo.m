function [w, rhoJ, rhoGS] = omega_optimo(A)
%OMEGA_OPTIMO Factor de relajacion optimo de SOR (Young):
%   w = 2 / (1 + sqrt(1 - rho_J^2)),  rho_J = radio espectral de Jacobi.
    n = size(A,1);
    TJ = eye(n) - diag(1 ./ diag(A)) * A;      % T_J = I - D^-1 A
    rhoJ = radio_espectral(TJ);
    if rhoJ >= 1, error('omega_optimo:diverge', 'rho(T_J) >= 1: Jacobi no converge.'); end
    w = 2 / (1 + sqrt(1 - rhoJ^2));
    if nargout > 2
        Lw = tril(A); TG = eye(n);              % T_GS = I - (D+L)^-1 A
        for j = 1:n
            TG(:,j) = TG(:,j) - sustitucion_adelante(Lw, A(:,j));
        end
        rhoGS = radio_espectral(TG);
    end
end
