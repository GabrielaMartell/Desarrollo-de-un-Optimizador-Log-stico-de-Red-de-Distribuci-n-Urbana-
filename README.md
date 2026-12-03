# Optimizador Logístico de Red — Versión B (Métodos Numéricos, UNSA 2026)

Pipeline **Mínimos Cuadrados → Sistemas Iterativos (Jacobi / Gauss-Seidel / SOR) → Integración numérica**
para distribuir el flujo de reparto en una red urbana de Arequipa (14 nodos, 24 arcos) y calcular el costo operativo diario.

## Requisitos
- MATLAB R2020b o superior (GUI con `uifigure`, `exportgraphics`). Sin toolboxes.
- El núcleo numérico (`src/numerics`) también funciona en GNU Octave.

## Ejecución
```matlab
main                                  % abre la GUI
run tests/run_all_tests.m             % 5 grupos de pruebas automatizadas
run scripts/experimento_completo.m    % tablas y figuras del paper -> results/
```

## Estructura
| Carpeta | Contenido |
|---|---|
| `data/` | `nodos.csv`, `arcos.csv`, `observaciones_arcos.csv`, `demanda_horaria.csv` (datos sintéticos calibrados) |
| `src/numerics/` | Algoritmos propios: Cholesky, QR Householder, Jacobi, Gauss-Seidel, SOR, método de la potencia, ω óptimo, Trapecio, Simpson 1/3 y 3/8, Gauss-Legendre, Romberg |
| `src/models/` | Modelo de la red: ajuste de arcos/perfiles, Laplaciano, flujos, costo, escenarios |
| `src/ui/` | `app_optimizador.m` (GUI) |
| `tests/` | Pruebas unitarias, de integración y casos borde |
| `scripts/` | `experimento_completo.m` |
| `results/` | Salidas y `valores_referencia.txt` para verificar la ejecución |
| `docs/` | Informe del trabajo final |

## Modelo
- Costo por arco: `t_e(f) = c0_e + r_e f` (mínimos cuadrados).
- Asignación de costo cuadrático mínimo → `A φ = d` (Laplaciano reducido, SPD), `f_e = (φ_j − φ_i)/r_e`.
- Superposición: `φ(t) = g_R(t) φ_R + g_C(t) φ_C`.
- Costo diario: `K = 0.75 ∫_6^22 Σ_e |f_e| (c0_e + r_e |f_e|) dt` (S/).

## Tags sugeridos
`v0.9-beta` (núcleo + GUI preliminar) y `v1.0` (correcciones del changelog del Reporte QA).
