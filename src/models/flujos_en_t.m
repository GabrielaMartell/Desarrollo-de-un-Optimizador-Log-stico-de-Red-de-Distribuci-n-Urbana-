function F = flujos_en_t(M, t)
%FLUJOS_EN_T Matriz numel(t) x E con los flujos de cada arco en cada instante.
    [gR, gC] = perfil_demanda(M, t);
    F = gR(:) * M.fR(:)' + gC(:) * M.fC(:)';
end
