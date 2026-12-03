function [I, R] = romberg(f, a, b, niveles)
%ROMBERG Integracion de Romberg (extrapolacion de Richardson sobre el trapecio).
%   Se usa como valor de referencia de alta precision para validar el resto.
    R = zeros(niveles);
    for i = 1:niveles
        R(i,1) = trapecio_compuesto(f, a, b, 2^(i-1));
        for j = 2:i
            R(i,j) = R(i,j-1) + (R(i,j-1) - R(i-1,j-1)) / (4^(j-1) - 1);
        end
    end
    I = R(niveles, niveles);
end
