%EXPERIMENTO_COMPLETO Reproduce todas las tablas y figuras del informe/paper.
%   Ejecutar desde la carpeta raiz del proyecto:  run scripts/experimento_completo.m
clear; clc; close all;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(raiz, 'src')));
out = fullfile(raiz, 'results'); if ~isfolder(out), mkdir(out); end
datos = cargar_datos(fullfile(raiz, 'data'));

%% 1) Minimos cuadrados
M = construir_modelo(datos);
fprintf('=== MODULO 1: MINIMOS CUADRADOS ===\n');
fprintf('Arcos: R2 minimo = %.4f, R2 medio = %.4f\n', min(M.ajuste_arcos.R2), mean(M.ajuste_arcos.R2));
disp(M.tabla_H); fprintf('Armonicos seleccionados H = %d\n', M.H);
writetable(M.ajuste_arcos, fullfile(out, 'tabla_ajuste_arcos.csv'));
writetable(M.tabla_H, fullfile(out, 'tabla_seleccion_H.csv'));

%% 2) Sistemas iterativos en la hora de referencia (12:00)
fprintf('\n=== MODULO 2: SISTEMAS ITERATIVOS ===\n');
[w, rhoJ, rhoGS] = omega_optimo(M.A);
fprintf('cond(A) = %.2f | rho(TJ) = %.4f | rho(TGS) = %.4f | rho(TJ)^2 = %.4f | w_opt = %.4f\n', ...
    cond(M.A), rhoJ, rhoGS, rhoJ^2, w);
[gR, gC] = perfil_demanda(M, 12); b = gR*M.DR(2:end) + gC*M.DC(2:end);
xref = M.A \ b;                            % solo para VALIDACION (no se usa en el pipeline)
metodos = {'Jacobi', 'Gauss-Seidel', 'SOR'}; it = zeros(3,1); er = it; tt = it; H = cell(3,1);
for k = 1:3
    [phi, inf_] = resolver_red(M, b, metodos{k}, struct('w', w, 'tol', 1e-10));
    it(k) = inf_.iteraciones; er(k) = norm(phi(2:end) - xref, inf) / norm(xref, inf);
    tt(k) = inf_.tiempo_s; H{k} = inf_.historial;
end
T2 = table(metodos', it, er, tt, 'VariableNames', {'Metodo','Iteraciones','ErrorRel_vs_directo','Tiempo_s'});
disp(T2); writetable(T2, fullfile(out, 'tabla_iterativos.csv'));
figure('Name','Convergencia'); hold on;
for k = 1:3, semilogy(1:numel(H{k}), H{k}, 'LineWidth', 1.6); end
set(gca, 'YScale', 'log'); grid on; legend(metodos); xlabel('Iteracion k'); ylabel('Residuo relativo');
title('Convergencia de los metodos iterativos (t = 12:00)'); exportgraphics(gcf, fullfile(out, 'f5_convergencia.png'));
ws = 1:0.05:1.95; its = zeros(size(ws));
for k = 1:numel(ws), [~, inf_] = resolver_red(M, b, 'SOR', struct('w', ws(k))); its(k) = inf_.iteraciones; end
figure('Name','Omega'); plot(ws, its, 'o-'); xline(w, '--r'); grid on;
xlabel('\omega'); ylabel('Iteraciones'); title('Sensibilidad de SOR a \omega'); exportgraphics(gcf, fullfile(out, 'f6_omega.png'));

%% 3) Superposicion + integracion numerica
fprintf('\n=== MODULO 3: INTEGRACION NUMERICA ===\n');
M = resolver_superposicion(M, 'SOR');
assert(verificar_suavidad(M), 'Algun flujo cambia de signo: revisar el orden de convergencia.');
f = @(t) costo_operativo(M, t);
[Iref, ~] = romberg(f, 6, 22, 14);
ns = [6 12 24 48 96 192 384 768]; E = zeros(numel(ns), 4);
for k = 1:numel(ns)
    E(k,1) = abs(trapecio_compuesto(f, 6, 22, ns(k)) - Iref);
    E(k,2) = abs(simpson13_compuesto(f, 6, 22, ns(k)) - Iref);
    E(k,3) = abs(simpson38_compuesto(f, 6, 22, ns(k)) - Iref);
    E(k,4) = abs(gauss_legendre_compuesto(f, 6, 22, ns(k)/3, 3) - Iref);
end
ordenes = log2(E(1:end-1,:) ./ E(2:end,:));
T3 = array2table([ns' E], 'VariableNames', {'n','Trapecio','Simpson13','Simpson38','GaussLegendre3'});
disp(T3); disp('Orden observado p = log2(E_n / E_2n):'); disp(ordenes);
writetable(T3, fullfile(out, 'tabla_integracion.csv'));
fprintf('Costo diario (Romberg) = %.2f UE*min = S/ %.2f\n', Iref, Iref * M.op.costo_UEmin);
figure('Name','Errores'); loglog(ns, E, 'o-', 'LineWidth', 1.4); grid on;
legend('Trapecio','Simpson 1/3','Simpson 3/8','Gauss-Legendre 3p'); xlabel('n'); ylabel('|Error|');
title('Convergencia de la integracion'); exportgraphics(gcf, fullfile(out, 'f8_integracion.png'));

%% 4) Escenarios
fprintf('\n=== ESCENARIOS ===\n');
L5_13 = 1.25 * norm(M.xy(5,:) - M.xy(13,:)); t0n = L5_13 / 45 * 60; rn = t0n / 400;
nuevo = struct('arcos_nuevos', [5 13 t0n rn], 'cap_nuevos', 400);
esc = {'E0 Base', struct(); ...
       'E1 Demanda +20%', struct('factor_demanda', 1.2); ...
       'E2 Cierre Cercado-Yanahuara', struct('arcos_cerrados', 5); ...
       'E3 Nueva via C.Colorado-Sachaca', nuevo; ...
       'E4 Demanda +20% + nueva via', setfield(nuevo, 'factor_demanda', 1.2)}; %#ok<SFLD>
res = zeros(size(esc,1), 5);
for k = 1:size(esc,1)
    R = evaluar_escenario(datos, esc{k,2});
    res(k,:) = [R.soles, R.pico, R.util_max, R.arcos_sobre_90, R.iteraciones];
end
T4 = array2table(res, 'VariableNames', {'Costo_diario_S','Costo_pico_S_h','Util_max','Arcos_sobre_90','Iter_SOR'}, ...
    'RowNames', esc(:,1)');
disp(T4); writetable(T4, fullfile(out, 'tabla_escenarios.csv'), 'WriteRowNames', true);
