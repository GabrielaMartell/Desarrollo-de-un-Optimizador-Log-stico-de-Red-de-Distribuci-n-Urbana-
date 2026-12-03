function [x, k, hist, conv] = gauss_seidel(A, b, x0, tol, kmax)
%GAUSS_SEIDEL Metodo de Gauss-Seidel (caso particular de SOR con w = 1).
    [x, k, hist, conv] = sor(A, b, x0, 1.0, tol, kmax);
end
