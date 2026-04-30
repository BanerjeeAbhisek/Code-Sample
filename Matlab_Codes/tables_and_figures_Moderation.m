%% Note: [see readme]
% Run this code only after running runme_Moderation

%% Add paths and load posterior output
%clear; clc;
addpath('auxiliary functions','results')
load('results/output_baseline_NG.mat') ;
load('results/output_baseline_Gauss.mat') ;
color_1 = [255, 0, 0]./255;
color_2 = [0, 102, 255]./255;
color_3 = [245, 197, 66]./255;
color_g = [255, 153, 0]./255;


%% Plots of the 3 variables from 1986 to 2008
% Define the custom color
custom_color = [255, 153, 0] ./ 255;  % Orange

% Step 1: Create the time variable
startDate = datetime(1986, 1, 1);
endDate = datetime(2008, 9, 30);
dates = startDate:calquarters(1):endDate;

% Determine the start of each year within the range
startYears = datetime(1986, 1, 1):calyears(1):datetime(2008, 1, 1);

% Step 3: Plotting
figure;

% Create a subplot for the first variable
ax1 = subplot(3,1,1);
plot(dates, y(:,1), 'Color', custom_color, 'LineWidth', 2); % Plot first variable in custom orange
ylabel('Output Gap', 'FontSize', 13);
title('Great Moderation Period', 'FontSize', 16);
ax1.XTickLabel = []; % Remove x-tick labels to avoid clutter

% Add vertical lines at the start of each year
for d = startYears
    line([d d], ax1.YLim, 'Color', [0.7 0.7 0.7], 'LineStyle', ':'); % Light grey, dotted line
end

% Create a subplot for the second variable
ax2 = subplot(3,1,2);
plot(dates, y(:,2), 'Color', custom_color, 'LineWidth', 2); % Plot second variable in custom orange
ylabel('Inflation Rate', 'FontSize', 13);
ax2.XTickLabel = []; % Remove x-tick labels to keep the plot clean

% Repeat vertical lines at the start of each year
for d = startYears
    line([d d], ax2.YLim, 'Color', [0.7 0.7 0.7], 'LineStyle', ':'); % Light grey, dotted line
end

% Create a subplot for the third variable
ax3 = subplot(3,1,3);
plot(dates, y(:,3), 'Color', custom_color, 'LineWidth', 2); % Plot third variable in custom orange
ylabel('Federal Funds Rate', 'FontSize', 13);
xlabel('Date', 'FontSize', 15); % Only the bottom plot gets the x-label

% Repeat vertical lines at the start of each year
for d = startYears
    line([d d], ax3.YLim, 'Color', [0.7 0.7 0.7], 'LineStyle', ':'); % Light grey, dotted line
end

% Improve the date formatting on the x-axis for the bottom plot
datetick(ax3, 'x', 'yyyy'); % Formats the date ticks to show year only
ax3.XLim = [dates(1) dates(end)]; % Ensure x-axis limits match the range of dates

% Optionally, sync the x-axes of all subplots (if needed)
linkaxes([ax1, ax2, ax3], 'x'); % This ensures the vertical lines align perfectly across all plots

%% Print Figure 3: posterior predictive densities of shocks
quants_fig3 = [.05,.5,.95];
FVALP = quantile(output_baseline_NG.pred_mcmc,quants_fig3,3);
facealpha = 0.2;
hFig3 = figure(3);
shocks = {'\tilde{\varepsilon}_{t}^{s}', '\tilde{\varepsilon}_{t}^{d}', ...
          '\tilde{\varepsilon}_{t}^{m}' };
for i =1:3
    subplot(1,3,i)
    horizon = output_baseline_NG.input.pr.domain;
    hold on; grid on;
    xgraph = [horizon',fliplr(horizon')];
    plot(horizon, normpdf(output_baseline_NG.input.pr.domain), 'b','LineWidth', 1.3,'markersize',3)
    plot(horizon, FVALP(:,i ,2), 'r','LineWidth', 1.3,'markersize',3)
    Y_1 = [FVALP( :, i,1)', fliplr(FVALP(:,i,3)')];
    bounds = fill(xgraph,Y_1,color_1,'LineStyle','none');
    set(bounds,'FaceColor',color_1,'EdgeColor',color_1,'FaceAlpha',facealpha,'EdgeAlpha',facealpha);
    xlim([horizon(1),horizon(end)])
    ylim([0,1])
    title(strcat('$',shocks{i},'$'),'Interpreter','latex', 'FontSize', 16)
    hold off
end
%sgtitle('Great Moderation Period', 'FontSize', 16);
set(hFig3,'PaperPositionMode','auto')
set(hFig3, 'Position', [30 20 800 400])
hFig3 = tightfig(hFig3);
print(hFig3,'results/Figures/Figure_3_NonGaussianity', '-painters' ,'-dpdf')
%close(hFig3)

%% Create Table 2: Skewness and Kurtosis
quants_tab2 = [.05,.5,.95];
Spost = round(quantile(output_baseline_NG.shockskew_mcmc,quants_tab2,2),2)';
Kpost = round(quantile(output_baseline_NG.shockkurt_mcmc,quants_tab2,2),2)';
Skewness_table = table(quants_tab2',Spost(:,1),Spost(:,2),Spost(:,3));
Skewness_table.Properties.VariableNames={'quantile','supply','demand','monetary policy'};
Kurtosis_table = table(quants_tab2',Kpost(:,1),Kpost(:,2),Kpost(:,3));
Kurtosis_table.Properties.VariableNames={'quantile','supply','demand','monetary policy'};
disp('Skewness:')
disp(Skewness_table)
table2latex(Skewness_table, 'results\Tables\table_2_skewness.tex');
disp('Kurtosis:')
disp(Kurtosis_table)
table2latex(Kurtosis_table, 'results\Tables\table_2_kurtosis.tex');


%% Independence Test

hFig4 = figure(4);
alpha_fc = 0.3;
subplot(2,2,4)
hold on; grid on;
p1 = histogram(output_baseline_Gauss.MontielOlseaStat_mcmc(1,:),50,'Normalization','pdf','FaceColor',color_2,'FaceAlpha',alpha_fc) ;
p1.LineStyle = '--';
p2 = histogram(output_baseline_Gauss.MontielOlseaStat_mcmc(2,:),50,'Normalization','pdf','FaceColor',color_3,'FaceAlpha',alpha_fc);
xlim([0,0.3])
legendEntries = legend([p1 p2],{'$S(E)$','$S_{0}(E)$'},'interpreter','latex');
titleHandle = title('$S(E)$ (Gaussian)','interpreter','latex');
legendEntries.FontSize = 14;  % Increase the font size of the legend
titleHandle.FontSize = 16;    % Increase the font size of the title
hold off

subplot(2,2,3)
hold on; grid on;
p1 = histogram(output_baseline_Gauss.MattesonTsayStat_mcmc(1,:),50,'Normalization','pdf','FaceColor',color_2,'FaceAlpha',alpha_fc) ;
p1.LineStyle = '--'; 
p2 = histogram(output_baseline_Gauss.MattesonTsayStat_mcmc(2,:),50,'Normalization','pdf','FaceColor',color_3,'FaceAlpha',alpha_fc);
legendEntries = legend([p1 p2],{'$U(E)$','$U_{0}(E)$'},'interpreter','latex');
titleHandle = title('$U(E)$ (Gaussian)','interpreter','latex');
legendEntries.FontSize = 14;
titleHandle.FontSize = 16;
xlim([-0.3,1])
hold off

subplot(2,2,2)
hold on; grid on;
p1 = histogram(output_baseline_NG.MontielOlseaStat_mcmc(1,:),50,'Normalization','pdf','FaceColor',color_1,'FaceAlpha',alpha_fc) ;
p1.LineStyle = '--'; 
p2 = histogram(output_baseline_NG.MontielOlseaStat_mcmc(2,:),50,'Normalization','pdf','FaceColor',color_3,'FaceAlpha',alpha_fc);
xlim([0,0.3])
titleHandle = title('$S(E)$ (Non-Gaussian)','interpreter','latex');
legendEntries = legend([p1 p2],{'$S(E)$','$S_{0}(E)$'},'interpreter','latex');
legendEntries.FontSize = 14;
titleHandle.FontSize = 16;
hold off

subplot(2,2,1)
hold on; grid on;
p1 = histogram(output_baseline_NG.MattesonTsayStat_mcmc(1,:),50,'Normalization','pdf','FaceColor',color_1,'FaceAlpha',alpha_fc) ;
p1.LineStyle = '--'; 
p2 = histogram(output_baseline_NG.MattesonTsayStat_mcmc(2,:),50,'Normalization','pdf','FaceColor',color_3,'FaceAlpha',alpha_fc);
legendEntries = legend([p1 p2],{'$U(E)$','$U_{0}(E)$'},'interpreter','latex');
titleHandle = title('$U(E)$ (Non-Gaussian)','interpreter','latex');
legendEntries.FontSize = 14;
titleHandle.FontSize = 16;
xlim([-0.3,1])
hold off

set(hFig4,'PaperPositionMode','auto')
set(hFig4, 'Position', [30 20 800 400])
hFig4 = tightfig(hFig4); 

print(hFig4,'results/Figures/Figure_4_Independence', '-painters' ,'-dpdf')
%close(hFig4)

%% Figure 5 (main text) and D.2 (appendix): prior vs posterior density of key  parameters
%clear; clc;
addpath('auxiliary functions','results')
load('results/output_baseline_NG.mat') ;
load('results/output_baseline_Gauss.mat') ;
color_1 = [255, 0, 0]./255;
color_2 = [0, 102, 255]./255;
color_3 = [245, 197, 66]./255;
color_g = [255, 153, 0]./255;
% alpha(s): Effect of π on supply (sign: positive)
c_a_s = 2; sigma_a_s = 0.4; nu_a_s = 3;
prior_a_s = makedist('tlocationscale',c_a_s,sigma_a_s,nu_a_s);
priors{1} = truncate(prior_a_s,0,inf);
% beta(d): Effect of π on demand (sign: unrestricted)
c_b_d = 0.75; sigma_b_d = 0.4; nu_b_d = 3;
priors{2}  = makedist('tlocationscale',c_b_d,sigma_b_d,nu_b_d);
%priors{2} = truncate(prior_b_d,-inf,0);
% gamma(d): Effect of r on demand (sign: negative)
c_g_d = -1; sigma_g_d = 0.4; nu_g_d = 3;
prior_g_d = makedist('tlocationscale',c_g_d,sigma_g_d,nu_g_d);
priors{3} = truncate(prior_g_d,-inf,0);
% rho_shi(y): Fed response to y (sign: positive)
%c_rho_shi_y =0.5; sigma_rho_shi_y = 0.4; nu_rho_shi_y = 3;
%prior_rho_shi_y = makedist('tlocationscale',c_rho_shi_y,sigma_rho_shi_y,nu_rho_shi_y);
%priors{4} = truncate(prior_rho_shi_y,0,inf);
% pie(π): Fed response to π (sign: positive)
alpha_pie = 2.6; beta_pie = 2.6;
priors{4} = makedist('Beta',alpha_pie,beta_pie);
%priors{5} = truncate(prior_rho_shi_pie,0,1);
% psi3: short-run price elasticity of inventory demand (sign: unrestricted)
%c_psi3 = 0; sigma_psi3 = 0.5; nu_psi3 = 3;
%priors{6} = makedist('tlocationscale',c_psi3,sigma_psi3,nu_psi3);
% xi
%priors{7} = makedist('Beta', 15, 10 );
%priors{8} = makedist('Beta', 3, 9 );
params = {'\alpha^{s}', '\beta^{d}', '\gamma^{d}', '\rho'};
xlims = [0,4;   -2,2;   -2,0;   0,1];
ylims = [0, 1; 0, 1.2; 0, 1.2; 0, 5]; %[0, 1; 0, 2; 0, 40; 0, 5]; %
set_1 = 1:4;
set_2 = 5:8;
alpha_fc = 0.3;
% Plotting
hFig5 = figure(5);
for a = 1:size(set_1, 2)
    i = set_1(a);
    subplot(2, size(set_1, 2), a)
    histogram(output_baseline_Gauss.gamma_A_mcmc(i,:), 50, 'Normalization', 'pdf', 'FaceColor', color_2, 'FaceAlpha', alpha_fc)
    hold on; grid on;
    grid_plot = linspace(xlims(i, 1), xlims(i, 2), 1000);
    plot(grid_plot, priors{i}.pdf(grid_plot), 'color', color_g, 'LineWidth', 2)
    xlim([grid_plot(1), grid_plot(end)])
    ylim(ylims(a,:)) % Set y-axis limits
    titleHandle = title(strcat('$', params{i}, '$'), 'interpreter', 'latex');
    titleHandle.FontSize = 15; % Increase the title font size
    if a == 1
        ylabelHandle = ylabel('Gaussian', 'interpreter', 'latex');
        ylabelHandle.FontSize = 16; % Increase the ylabel font size
    end
    hold off
end

for a = 1:size(set_1, 2)
    i = set_1(a);
    subplot(2, size(set_1, 2), size(set_1, 2) + a)
    histogram(output_baseline_NG.gamma_A_mcmc(i,:), 'Normalization', 'pdf', 'FaceColor', color_1, 'FaceAlpha', alpha_fc)
    hold on; grid on;
    grid_plot = linspace(xlims(i, 1), xlims(i, 2), 1000);
    plot(grid_plot, priors{i}.pdf(grid_plot), 'color', color_g, 'LineWidth', 2)
    xlim([grid_plot(1), grid_plot(end)])
    ylim(ylims(a,:)) % Set y-axis limits
    titleHandle = title(strcat('$', params{i}, '$'), 'interpreter', 'latex');
    titleHandle.FontSize = 15; % Increase the title font size
    if a == 1
        ylabelHandle = ylabel('non-Gaussian', 'interpreter', 'latex');
        ylabelHandle.FontSize = 16; % Increase the ylabel font size
    end
    hold off
end

set(gcf, 'PaperPositionMode', 'auto')
set(hFig5, 'Position', [30 50 900 400])
hFig5 = tightfig(hFig5);
print(hFig5, 'results/Figures/Figure_5_posteriors', '-painters', '-dpdf')
%close(hFig5)



%% Figure 6: Posterior median IRFs with 90% credible intervals (shaded areas)


quants_IRFsFEVDs = [0.05,  0.5,  0.95]; % Posterior Quantile Level
shocks = {' \varepsilon_{t}^{s}', ' \varepsilon_{t}^{d}',' \varepsilon_{t}^{m}' };
shocks2 = {'Supply Shock','Demand Shock','Monetary Policy Shock'};
cumsumdummys = [1, 1 , 1 ]; % cumsumdummys = [1, 1 , 1, 1 ];
variables = { ' y_t',' \pi_t' , ' r_t'};
nrep = size(output_baseline_NG.gamma_A_mcmc,2);
% Impulse Response and FEVD Analysis of the Non-Gaussian Model
h = 21; n = size(output_baseline_NG.input.y,2); p = output_baseline_NG.input.p;
cumsumdummys_location = repmat(logical(cumsumdummys),1,3);  % ??
FEVD_save = zeros(h+1,n*(n),nrep);
irf_save = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_baseline_NG.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_baseline_NG.vA_mcmc(:,j),n,n);
    Sig2j = [output_baseline_NG.shockvar_mcmc(:,j)];
    Bj = inv(Aj)*diag(sqrt(Sig2j));
    Bsd = Bj; %./[Bj(3,1),Bj(3,2),Bj(3,3),Bj(3,4),Bj(4,5)];
    FEVD = zeros(n,n,h+1);
    Theta = zeros(n,n,h+1);
    Theta2 = zeros(n,n,h+1);
    for ii = 0:h
        Theta(:,:,ii+1) = Phis(:,:,ii+1)*Bsd(1:n,:);
        Theta2(:,:,ii+1) = Phis(:,:,ii+1)*Bj(1:n,:);
        FEVD(:,:,ii+1) = sum(Theta2(:,:,1:ii+1).^2,3)./sum(sum(Theta2(:,:,1:ii+1).^2,3),2);
    end
    irfs = reshape(Theta,n*(n),h+1)';
    irf_save(:,:,j) = irfs;
    FEVD_save(:,:,j) = reshape(FEVD,n*(n),h+1)';
end

IRFqs_NGsave= irf_save;
IRFqs_NG = quantile(irf_save,quants_IRFsFEVDs,3);
FEVDqs_NG  = quantile(FEVD_save,quants_IRFsFEVDs,3);
% Impulse Response and FEVD Analysis of the Gaussian Model
nrep = size(output_baseline_Gauss.gamma_A_mcmc,2);
FEVD_save2 = zeros(h+1,n*(n),nrep);
irf_save2 = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_baseline_Gauss.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_baseline_Gauss.vA_mcmc(:,j),n,n);
    Sig2j = [output_baseline_Gauss.shockvar_mcmc(:,j)];
    Bj = inv(Aj)*diag(sqrt(Sig2j));
    Bsd = Bj; %./[Bj(3,1),Bj(3,2),Bj(3,3),Bj(3,4),Bj(4,5)];
    FEVD = zeros(n,n,h+1);
    Theta = zeros(n,n,h+1);
    Theta2 = zeros(n,n,h+1);
    for ii = 0:h
        Theta(:,:,ii+1) = Phis(:,:,ii+1)*Bsd(1:n,:);
        Theta2(:,:,ii+1) = Phis(:,:,ii+1)*Bj(1:n,:);
        FEVD(:,:,ii+1) = sum(Theta2(:,:,1:ii+1).^2,3)./sum(sum(Theta2(:,:,1:ii+1).^2,3),2);
    end
    irfs = reshape(Theta,n*(n),h+1)';
    irf_save2(:,:,j) = irfs;
    FEVD_save2(:,:,j) = reshape(FEVD,n*(n),h+1)';
end
IRFqs_Gsave= irf_save2;
IRFqs_G = quantile(irf_save2,quants_IRFsFEVDs,3);
FEVDqs_G = quantile(FEVD_save2,quants_IRFsFEVDs,3);

% Plotting the Impulse Response Functions
hFig6 = figure(6);
horizon = (0:h)';
xgraph = [horizon', fliplr(horizon')];
a = 1;
facealpha = 0.2;
for i = 1:n
    for ii = 1:n
        subplot(n, n, a)
        hold on; grid on;
        p1 = plot(horizon, IRFqs_G(:, (ii*n-n) + i, 2), 'b', 'LineWidth', 1.3, 'markersize', 3);
        p1.LineStyle = '--';
        plot(horizon, IRFqs_NG(:, (ii*n-n) + i, 2), 'r', 'LineWidth', 1.3, 'markersize', 3)
        line([horizon(1), horizon(end)], [0,0], 'color', [105,105,105] ./ 255)
        Y_1 = [IRFqs_NG(:, (ii*n-n) + i, 1)', fliplr(IRFqs_NG(:, (ii*n-n) + i, 3)')];
        bounds = fill(xgraph, Y_1, color_1, 'LineStyle', '-');
        set(bounds, 'FaceColor', color_1, 'EdgeColor', color_1, 'FaceAlpha', facealpha);
        Y_1 = [IRFqs_G(:, (ii*n-n) + i, 1)', fliplr(IRFqs_G(:, (ii*n-n) + i, 3)')];
        bounds = fill(xgraph, Y_1, color_2, 'LineStyle', '--');
        set(bounds, 'FaceColor', color_2, 'EdgeColor', color_2, 'FaceAlpha', facealpha);
        hold off
        xlim([horizon(1), horizon(end)])
        ylim([-1.5, 1.5])
        title(strcat('$', shocks{ii}, ' \rightarrow', variables{i}, '$'), 'Interpreter', 'latex', 'FontSize', 15)
        xticks([0, 4:4:h])
        a = a + 1;
    end
end

set(gcf, 'PaperPositionMode', 'auto')
set(hFig6, 'Position', [30 50 900 700])
hFig6 = tightfig(hFig6);
print(hFig6, 'results/Figures/Figure_6_IRF', '-painters', '-dpdf')
%close(hFig6)


%robustness_mGauss(:,10:12,:)= IRFqs_G(:, 7:9, :);
%robustness_mNGauss(:,10:12  ,:)= IRFqs_NG(:, 7:9, :);

%% Table 3: Forecast Error Variance Decomposition  - Please see Console
horizon = [4,16]; idx = 1:9;%(1:n+1)*(n)-n+3;
FEVD_NG_table_50 = round(squeeze(FEVDqs_NG([4,16]+1,idx ,2)),2)
FEVD_G_table_50 = round(squeeze(FEVDqs_G([4,16]+1,idx,2)),2)
%FEVD_median = table(horizon,FEVD_NG_table_50,FEVD_G_table_50);
%FEVD_median.Properties.VariableNames = {'h','FEVD RPO non-Gaussian model (median)','FEVD RPO Gaussian model (median)'};
%table2latex(FEVD_median, 'results/Tables/table_3_fevds_median.tex');
%disp(FEVD_median)

FEVD_NG_table_05 = round(squeeze(FEVDqs_NG([4, 16]+1,idx ,1)),2)
FEVD_G_table_05 = round(squeeze(FEVDqs_G([4, 16]+1,idx ,1)),2)
%FEVD_05 = table(horizon,FEVD_NG_table_05,FEVD_G_table_05);
%FEVD_05.Properties.VariableNames = {'h','FEVD RPO non-Gaussian model (5\%)','FEVD RPO Gaussian model (5\%)'};
%table2latex(FEVD_05, 'results/Tables/table_3_fevds_05_quantiles.tex');
%disp(FEVD_05)

FEVD_NG_table_95 = round(squeeze(FEVDqs_NG([4, 16]+1,idx ,3)),2)
FEVD_G_table_95 = round(squeeze(FEVDqs_G([4, 16]+1,idx ,3)),2)
%FEVD_95 = table(horizon,FEVD_NG_table_95,FEVD_G_table_95);
%FEVD_95.Properties.VariableNames = {'h','FEVD RPO non-Gaussian model (95\%)','FEVD RPO Gaussian model (95\%)'};
%table2latex(FEVD_95, 'results/Tables/table_3_fevds_95_quantiles.tex');
%disp(FEVD_95)

%%  Markov Chain Monte Carlo output of each element of A 
params = {'\alpha^{s}', '\beta^{d}', '\gamma^{d}', '\rho'};

hfig13 = figure(13);

% Adjust figure size to provide space for the vertical labels
set(hfig13, 'Position', [30 50 1200 600])

% Gaussian
[n, irep] = size(output_baseline_Gauss.gamma_A_mcmc);
for i = 1:n
    subplot(2, 4, i) % Place these in the top row
    plot(1:irep, output_baseline_Gauss.gamma_A_mcmc(i, :), 'k')
    xlim([1, irep])
    title(strcat('$', params{i}, '$'), 'interpreter', 'latex', 'FontSize', 17)
end

% Add a vertical label for the Gaussian row
ax = axes('Position', [0.1, 0.55, 0.01, 0.4], 'Box', 'off', 'Visible', 'off');
text(0, 0.5, 'Gaussian', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 15, 'FontWeight', 'bold', 'Interpreter', 'latex', 'Rotation', 90)

% Non-Gaussian
[n, irep] = size(output_baseline_NG.gamma_A_mcmc);
for i = 1:n
    subplot(2, 4, i + 4) % Place these in the bottom row
    plot(1:irep, output_baseline_NG.gamma_A_mcmc(i, :), 'k')
    xlim([1, irep])
    title(strcat('$', params{i}, '$'), 'interpreter', 'latex', 'FontSize', 17)
end

% Add a vertical label for the Non-Gaussian row
ax = axes('Position', [0.1, 0.09, 0.01, 0.4], 'Box', 'off', 'Visible', 'off');
text(0, 0.5, 'Non-Gaussian', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 15, 'FontWeight', 'bold', 'Interpreter', 'latex', 'Rotation', 90)

set(gcf, 'PaperPositionMode', 'auto')
hfig13 = tightfig(hfig13);
print(hfig13, 'results/Figures/Figure_B7_convergence', '-painters', '-dpdf')
%close(hfig13)


%% Sign Convention Check

% Non-Gaussian

% Assuming the matrix is named output_baseline_Gauss_gamma_A_mcmc in the workspace
matrix = output_baseline_NG.gamma_A_mcmc;

% Number of columns (iterations)
num_iterations = size(matrix, 2);

% Preallocate array to store the values of inverted matrices
inverted_values = zeros(9, num_iterations);

for i = 1:num_iterations
    % Generate the 3x3 matrix using the given function
    A = getA_DPM(matrix(:,i));
    
    % Check if A is invertible
    if det(A) == 0
        error(['Matrix is singular at iteration ', num2str(i)]);
    end
    
    % Invert the 3x3 matrix
    A_inv = inv(A);
    
    % Store the 9 values from the inverted matrix
    inverted_values(:, i) = A_inv(:);
end

% Plotting each of the 9 values from the inverted matrices over the 1000 iterations
figure;
for j = 1:9
    % Calculate the row and column for the subplot arrangement
    col = ceil(j / 3);
    row = mod(j - 1, 3) + 1;
    
    subplot(3, 3, (row-1)*3 + col);
    plot(inverted_values(j, :));
    title(['(' num2str(row) ',' num2str(col) ')']);
    xlabel('Iteration');
    ylabel('Value');
end

%Gaussian



% Assuming the matrix is named output_baseline_Gauss_gamma_A_mcmc in the workspace
matrix = output_baseline_Gauss.gamma_A_mcmc;

% Number of columns (iterations)
num_iterations = size(matrix, 2);

% Preallocate array to store the values of inverted matrices
inverted_values = zeros(9, num_iterations);

for i = 1:num_iterations
    % Generate the 3x3 matrix using the given function
    A = getA_DPM(matrix(:,i));
    
    % Check if A is invertible
    if det(A) == 0
        error(['Matrix is singular at iteration ', num2str(i)]);
    end
    
    % Invert the 3x3 matrix
    A_inv = inv(A);
    
    % Store the 9 values from the inverted matrix
    inverted_values(:, i) = A_inv(:);
end

% Plotting each of the 9 values from the inverted matrices over the 1000 iterations
figure;
for j = 1:9
    % Calculate the row and column for the subplot arrangement
    col = ceil(j / 3);
    row = mod(j - 1, 3) + 1;
    
    subplot(3, 3, (row-1)*3 + col);
    plot(inverted_values(j, :));
    title(['(' num2str(row) ',' num2str(col) ')']);
    xlabel('Iteration');
    ylabel('Value');
end
