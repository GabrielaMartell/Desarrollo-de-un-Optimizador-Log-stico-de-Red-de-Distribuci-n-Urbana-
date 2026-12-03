%RUN_ALL_TESTS Ejecuta todas las pruebas unitarias e de integracion.
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(raiz, 'src'))); addpath(fullfile(raiz, 'tests'));
pruebas = {@test_minimos_cuadrados, @test_iterativos, @test_integracion, @test_pipeline, @test_errores};
ok = 0;
for k = 1:numel(pruebas)
    try
        pruebas{k}(raiz); fprintf('[PASA] %s\n', func2str(pruebas{k})); ok = ok + 1;
    catch err
        fprintf('[FALLA] %s -> %s\n', func2str(pruebas{k}), err.message);
    end
end
fprintf('\n%d de %d grupos de pruebas aprobados.\n', ok, numel(pruebas));
