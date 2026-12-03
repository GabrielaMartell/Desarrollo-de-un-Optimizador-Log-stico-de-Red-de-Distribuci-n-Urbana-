function X = base_trigonometrica(t, H, P)
%BASE_TRIGONOMETRICA Matriz de diseno [1 cos(wt) sin(wt) ... cos(Hwt) sin(Hwt)].
%   t en horas, H numero de armonicos, P periodo (24 h por defecto).
    if nargin < 3, P = 24; end
    t = t(:); w = 2*pi/P;
    X = zeros(numel(t), 2*H + 1);
    X(:,1) = 1;
    for h = 1:H
        X(:, 2*h)   = cos(h*w*t);
        X(:, 2*h+1) = sin(h*w*t);
    end
end
