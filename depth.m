%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Script da autoria de: Rodrigo Brito, Miguel Santos, José Bernardo
% AIs utilizadas: Google Gemini -> Ajuda com a construção dos plots e com 
% debugging
% Objetivo: Modelação do conceito apresentado de estimativa da posição de
% obstáculos no percurso de um astronauta e posterior distribuição sonora
% por dois autifalantes baseada na distância e posição angular. Emitidas de
% acordo com um modelo de criticidade
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Terreno 10x10 m com plano inclinado + ondulacao suave + cratera + rocha
[X, Y] = meshgrid(linspace(-5, 5, 200), linspace(0, 10, 200));

Z0 = 1.8; k_slope = 0.25; % camara inclinada: mais longe = maior depth
Z_plano = Z0 + k_slope * Y;

% Ondulacao suave (gaussiana larga de baixa amplitude)
ondulacao = 0.12 * exp(-((X - 0.5).^2 + (Y - 5.0).^2) / (2 * 3.5^2));

% Cratera (depressao -> +Z) e Rocha (elevacao -> -Z)
cratera =  1.1 * exp(-((X + 2.2).^2 + (Y - 3.8).^2) / (2 * 0.55^2));
rocha   = -1 * exp(-((X - 2.8).^2 + (Y - 6.5).^2) / (2 * 0.45^2));

rng(1);
Z = Z_plano + ondulacao + cratera + rocha + 0.02 * randn(size(X));

%% Detecao usando o residuo face ao plano nominal (Z_res)
Z_res = Z - Z_plano;
[Gx, Gy] = gradient(Z_res, X(1,2)-X(1,1), Y(2,1)-Y(1,1));
gradMag = sqrt(Gx.^2 + Gy.^2);
mask = gradMag > 0.65;

mask_cratera = mask & (Z_res >  0.15);
mask_rocha   = mask & (Z_res < -0.15);

xc_det = mean(X(mask_cratera)); 
yc_det = mean(Y(mask_cratera));
xr_det = mean(X(mask_rocha));   
yr_det = mean(Y(mask_rocha));

dc0 = hypot(xc_det, yc_det);
dr0 = hypot(xr_det, yr_det);
theta_c = atan2(xc_det, yc_det);
theta_r = atan2(xr_det, yr_det);

%% Panning L/R, curva w(d) e transicao no tempo
d_min = 1.0; d_max = 10.0;

theta_vec = linspace(-pi/2, pi/2, 200);
alpha_vec = (theta_vec + pi/2) / pi;
gL = cos(pi/2 * alpha_vec);
gR = sin(pi/2 * alpha_vec);

d_vec = linspace(0.5, 10.5, 200);
w_d = max(0, min(1, (d_max - d_vec) / (d_max - d_min)));

% Simulacao da caminhada (0.5 m/s em y)
dt = 0.02;
t = 0:dt:14;
ya = 0.5 * t;
w_bruto = zeros(size(t));
w_suave = zeros(size(t));
tau = 0.6;
alpha_f = dt / (tau + dt);

for i = 1:numel(t)
    dc = hypot(xc_det, yc_det - ya(i));
    dr = hypot(xr_det, yr_det - ya(i));
    if ya(i) <= yc_det
        d_alvo = dc;
    else
        d_alvo = dr;
    end
    w_bruto(i) = max(0, min(1, (d_max - d_alvo) / (d_max - d_min)));
    if i == 1
        w_suave(i) = w_bruto(i);
    else
        w_suave(i) = (1 - alpha_f) * w_suave(i-1) + alpha_f * w_bruto(i);
    end
end

%% Figura 2x2 com legendas e etiquetas sem sobreposicao
figure('Name','Simulacao Completa (2x2)','Position',[80 60 1100 760]);
tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

% Mapa de profundidade Z(x,y)
nexttile;
imagesc(X(1,:), Y(:,1), Z); axis xy equal tight; colorbar;
hold on;
plot(0, 0, 'ko', 'MarkerFaceColor','w', 'MarkerSize', 7);
plot(xc_det, yc_det, 'r+', 'MarkerSize', 12, 'LineWidth', 2);
plot(xr_det, yr_det, 'c+', 'MarkerSize', 12, 'LineWidth', 2);
text(xc_det - 0.1, yc_det + 0.85, sprintf('Cratera\n(%.1f m)', dc0), ...
    'Color','w', 'FontWeight','bold', 'FontSize',8, 'HorizontalAlignment','center');
text(xr_det - 0.1, yr_det + 0.85, sprintf('Rocha\n(%.1f m)', dr0), ...
    'Color','w', 'FontWeight','bold', 'FontSize',8, 'HorizontalAlignment','center');
text(0.35, 0.45, 'Astronauta', 'Color','w', 'FontSize',8, 'FontWeight','bold');
title('Mapa de profundidade Z(x,y) [m]');
xlabel('x (m)'); ylabel('y (m)');

% Ganho direcional (Intensidade Igual)
nexttile;
plot(rad2deg(theta_vec), gL, 'LineWidth', 1.8); hold on;
plot(rad2deg(theta_vec), gR, 'LineWidth', 1.8);
xline(rad2deg(theta_c), '--k', sprintf('Cratera (%.1f°)', rad2deg(theta_c)), ...
    'LabelVerticalAlignment','bottom', 'LabelHorizontalAlignment','left', 'FontSize',8);
xline(rad2deg(theta_r), ':k',  sprintf('Rocha (%.1f°)', rad2deg(theta_r)), ...
    'LabelVerticalAlignment','bottom', 'LabelHorizontalAlignment','right', 'FontSize',8);
ylim([0 1.15]); xlim([-90 90]); grid on;
legend('g_L (Esquerdo)', 'g_R (Direito)', 'Location', 'northoutside', 'Orientation','horizontal');
title('Ganho direcional (equal-power panning)');
xlabel('Ângulo \theta (graus)'); ylabel('Ganho normalizado');

% Intensidade do alerta vs. distancia
nexttile;
plot(d_vec, w_d, 'LineWidth', 2, 'Color', [0.85 0.33 0.1]); hold on;
wc0 = max(0, min(1, (d_max - dc0) / (d_max - d_min)));
wr0 = max(0, min(1, (d_max - dr0) / (d_max - d_min)));
plot(dc0, wc0, 'ro', 'MarkerFaceColor','r', 'MarkerSize', 7);
plot(dr0, wr0, 'co', 'MarkerFaceColor','c', 'MarkerSize', 7);
text(dc0 + 0.35, wc0 + 0.08, sprintf('Cratera (%.1f m)', dc0), 'FontSize',8, 'HorizontalAlignment','left');
text(dr0 - 0.35, wr0 - 0.10, sprintf('Rocha (%.1f m)', dr0),   'FontSize',8, 'HorizontalAlignment','right');
ylim([-0.05 1.12]); xlim([0.5 10.5]); grid on;
title('Intensidade do alerta vs. distância');
xlabel('Distância d (m)'); ylabel('Fator de intensidade w(d)');

% Intensidade do alerta ao longo da caminhada
nexttile;
plot(t, w_bruto, '--', 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1]); hold on;
plot(t, w_suave, '-',  'LineWidth', 2.0, 'Color', [0 0.45 0.74]);
xline(yc_det/0.5, ':k', 'Passa a cratera', ...
    'LabelVerticalAlignment','bottom', 'LabelHorizontalAlignment','right', 'FontSize',8);
ylim([0 1.12]); xlim([0 14]); grid on;
legend('Troca brusca', 'Transição suave (\tau = 0.6 s)', ...
    'Location', 'northoutside', 'Orientation','horizontal');
title('Intensidade do alerta ao longo da caminhada');
xlabel('Tempo t (s)'); ylabel('Fator de intensidade w(d)');