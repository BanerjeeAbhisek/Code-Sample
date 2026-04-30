%clear; clc; 
addpath('auxiliary functions','mex functions','models')
 





%% Load and set up the dataset used:  Moderation Period
p = 4;  % this is number of lags in VAR
%kcum = 0;   % 0: not cumulated; 1: cumulated for IRFs and var decomps
load data2.txt;   % 1970:Q1 to 2008:Q4
% col 1 = real GDP 
% col 2 = potential real GDP 
% col 3 = GDP deflator (not used)
% col 4 = CPI (not used)
% col 5 = PCE deflator
% col 6 = fed funds rate (average of 3 months during quarter)
% col 7 = Moody's seasoned Baa corporate bond yield - 10-year Treasury
%         yield
% col 8 = CRB commodity spot price index
% col 9 = average hourly earnings
gap = 100*(log(data2(5:end,1)) - log(data2(5:end,2)));
infl = 100*(log(data2(5:end,5)) - log(data2(1:end-4,5))); % inflation is year over year change in PCE deflator
ffr = data2(5:end,6);
spread = data2(5:end,7);
comm = 100*(log(data2(5:end,8)) - log(data2(1:end-4,8)));
wage = 100*(log(data2(5:end,9)) - log(data2(1:end-4,9)));
yall = [gap infl ffr];
%
%
tstart = 61;                % start estimation with 1986:Q1
tend = size(yall,1) - 1;    % end estimation with 2008:Q3
y = yall(tstart:tend,:);
date_start = 1986;
date_end = 2008.5;
time = (1986:0.25:2008.5)';


%% calculate variance-covariance matrix of univariate AR residuals
T = tend - tstart + 1;n = 3;e = zeros(T,n); nlags = 4; 
i = 0;
while i < n
   i = i+1;
   if nlags > 0
      ylags = yall(tstart-1:tend-1,i);
      ilags = 1;
      while ilags < nlags
         ilags = ilags + 1;
         ylags = [ylags yall(tstart-ilags:tend-ilags,i)];
      end
      ylags = [ylags ones(T,1)];
   else
      ylags = ones(T,1);
   end
   e(:,i) = yall(tstart:tend,i) - ylags*inv(ylags'*ylags)*ylags'*yall(tstart:tend,i);
end
Sstar = e'*e/T;
Sstar


%Redefine dates vector
% Define start and end dates
startYear = 1986;
endYear = 2008;
quarters = 1:4;
numQuarters = (endYear - startYear + 1) * length(quarters);
dates = datetime('NaT', 'Format', 'yyyy:QQ', 'Locale', 'en_US');
index = 1;
for year = startYear:endYear
    % Check if it's the end year
    if year == endYear
        maxQuarter = 3; % End at Q3 for the end year
    else
        maxQuarter = 4;
    end
    
    for quarter = quarters(1:maxQuarter)
        dates(index) = datetime(year, (quarter-1)*3+1, 1);
        index = index + 1;
    end
end
dates = dates(~isnat(dates));
dates = dates';







%% Specify the prior distributions:
% 1) Priors on autoregressive parameters and shock variances
[TpP , n]=size(y);
T = TpP - p ;
prior.iV_vA =  10* speye(n*(p*n)); % prior precision of a+  5  1./100*speye(n*(p*n));
prior.m_vA =  zeros(n*(p*n),1)+0.75; % prior mean of a+           +2         
% 2)Prior parameters of the DPMM: alpha, s, S, m, tau
nclusters_prior = 3;
options = optimoptions('lsqnonlin','Display','off');
[alpha_rot, res] = lsqnonlin(@(alpha)alpha*(psi(alpha+T)-psi(alpha))-nclusters_prior,1,0,[],options);
prior.alpha = alpha_rot*ones(n,1); % Rule of thumb for alpha
[prior.s, prior.S] = solve_moments_gamma(2,1.5); % Weakly informative hyperprior (2,1.5)
prior.m = 0; % Uninformative hyperprior
prior.tau = 1;  % Uninformative hyperprior
%prior.Sstar = Sstar;
prior.domain = linspace(-5,5,200)'; % Domain at which the standardized posterior predictive is evaluated
% 3) Set the prior for each column of Ai (see function prior_A_Bh19.m)
prior.priorAi = @(Ai,i)prior_A_BH19( Ai, i );
%% Input
input.y = y; % time series
input.p = p; % lag length
input.ndraws = 10000; %10000
input.nthin = 10;    %10
input.nburn = 1000;   %1000
input.pr = prior;
input.pr.nuub = 5;

%% First column of R3
[output_robustness_R1_C1_NG] = model_BH19_NG_R4_C1(input);
save('results/output_robustness_R1_C1_NG.mat','output_robustness_R1_C1_NG')
[output_robustness_R1_C1_Gaussian] = model_BH19_Gaussian_R4_C1(input);
save('results/output_robustness_R1_C1_Gaussian.mat','output_robustness_R1_C1_Gaussian')
%% Second column of R3
% 1) Priors on autoregressive parameters and shock variances
[TpP , n]=size(y);
T = TpP - p ;
prior.iV_vA =  10* speye(n*(p*n)); % prior precision of a+  5  1./100*speye(n*(p*n));
prior.m_vA =  zeros(n*(p*n),1)+0.75; % prior mean of a+           +2         
% 2)Prior parameters of the DPMM: alpha, s, S, m, tau
nclusters_prior = 6;
options = optimoptions('lsqnonlin','Display','off');
[alpha_rot, res] = lsqnonlin(@(alpha)alpha*(psi(alpha+T)-psi(alpha))-nclusters_prior,1,0,[],options);
prior.alpha = alpha_rot*ones(n,1); % Rule of thumb for alpha
[prior.s, prior.S] = solve_moments_gamma(2,1.5); % Weakly informative hyperprior (2,1.5)
prior.m = 0; % Uninformative hyperprior
prior.tau = 1;  % Uninformative hyperprior
%prior.Sstar = Sstar;
prior.domain = linspace(-5,5,200)'; % Domain at which the standardized posterior predictive is evaluated
% 3) Set the prior for each column of Ai (see function prior_A_Bh19.m)
prior.priorAi = @(Ai,i)prior_A_BH19( Ai, i );
input.pr.priorAi = @(Ai,i)prior_A_BH19_R3_C2( Ai, i ); 
input.y = y; % time series
input.p = p; % lag length
input.ndraws = 10000; %10000
input.nthin = 10;    %10
input.nburn = 1000;   %1000
input.pr = prior;
input.pr.nuub = 5;
[output_robustness_R1_C2_NG] = model_BH19_NG(input);
save('results/output_robustness_R1_C2_NG.mat','output_robustness_R1_C2_NG')
[output_robustness_R1_C2_Gaussian] = model_BH19_Gaussian(input);
save('results/output_robustness_R1_C2_Gaussian.mat','output_robustness_R1_C2_Gaussian')
%% Third column of R3
% 1) Priors on autoregressive parameters and shock variances
[TpP , n]=size(y);
T = TpP - p ;
prior.iV_vA =  10* speye(n*(p*n)); % prior precision of a+  5  1./100*speye(n*(p*n));
prior.m_vA =  zeros(n*(p*n),1)+0.75; % prior mean of a+           +2         
% 2)Prior parameters of the DPMM: alpha, s, S, m, tau
nclusters_prior = 3;
options = optimoptions('lsqnonlin','Display','off');
[alpha_rot, res] = lsqnonlin(@(alpha)alpha*(psi(alpha+T)-psi(alpha))-nclusters_prior,1,0,[],options);
prior.alpha = alpha_rot*ones(n,1); % Rule of thumb for alpha
[prior.s, prior.S] = solve_moments_gamma(2,1.5); % Weakly informative hyperprior (2,1.5)
prior.m = 0; % Uninformative hyperprior
prior.tau = 1;  % Uninformative hyperprior
%prior.Sstar = Sstar;
prior.domain = linspace(-5,5,200)'; % Domain at which the standardized posterior predictive is evaluated
% 3) Set the prior for each column of Ai (see function prior_A_Bh19.m)
prior.priorAi = @(Ai,i)prior_A_BH19( Ai, i );
input.pr.priorAi = @(Ai,i)prior_A_BH19_R3_C2( Ai, i ); 
input.y = y; % time series
input.p = p; % lag length
input.ndraws = 10000; %10000
input.nthin = 20;    %10
input.nburn = 1000;   %1000
input.pr = prior;
input.pr.nuub = 5;
input.pr.priorAi = @(Ai,i)prior_A_BH19_R3_C3( Ai, i ); 
[output_robustness_R1_C3_NG] = model_BH19_NG(input);
save('results/output_robustness_R1_C3_NG.mat','output_robustness_R1_C3_NG')
[output_robustness_R1_C3_Gaussian] = model_BH19_Gaussian(input);
save('results/output_robustness_R1_C3_Gaussian.mat','output_robustness_R1_C3_Gaussian')
%% Fourth column of R1
% 1) Priors on autoregressive parameters and shock variances
[TpP , n]=size(y);
T = TpP - p ;
prior.iV_vA =  10* speye(n*(p*n)); % prior precision of a+  5  1./100*speye(n*(p*n));
prior.m_vA =  zeros(n*(p*n),1)+0.75; % prior mean of a+           +2         
% 2)Prior parameters of the DPMM: alpha, s, S, m, tau
nclusters_prior = 6;
options = optimoptions('lsqnonlin','Display','off');
[alpha_rot, res] = lsqnonlin(@(alpha)alpha*(psi(alpha+T)-psi(alpha))-nclusters_prior,1,0,[],options);
prior.alpha = alpha_rot*ones(n,1); % Rule of thumb for alpha
[prior.s, prior.S] = solve_moments_gamma(2,1.5); % Weakly informative hyperprior (2,1.5)
prior.m = 0; % Uninformative hyperprior
prior.tau = 1;  % Uninformative hyperprior
%prior.Sstar = Sstar;
prior.domain = linspace(-5,5,200)'; % Domain at which the standardized posterior predictive is evaluated
% 3) Set the prior for each column of Ai (see function prior_A_Bh19.m)
prior.priorAi = @(Ai,i)prior_A_BH19( Ai, i );
input.pr.priorAi = @(Ai,i)prior_A_BH19_R3_C2( Ai, i ); 
input.y = y; % time series
input.p = p; % lag length
input.ndraws = 10000; %10000
input.nthin = 10;    %10
input.nburn = 1000;   %1000
input.pr = prior;
input.pr.nuub = 10;
input.pr.priorAi = @(Ai,i)prior_A_BH19_R3_C4( Ai, i ); 
[output_robustness_R1_C4_NG] = model_BH19_NG(input);
save('results/output_robustness_R1_C4_NG.mat','output_robustness_R1_C4_NG')
[output_robustness_R1_C4_Gaussian] = model_BH19_Gaussian(input);
save('results/output_robustness_R1_C4_Gaussian.mat','output_robustness_R1_C4_Gaussian')
%% Compute the Robustness plot 
color_1 = [255, 0, 0]./255;
color_2 = [0, 102, 255]./255;
color_3 = [245, 197, 66]./255;
color_g = [255, 153, 0]./255;
addpath('auxiliary functions','results')
load('results/output_robustness_R1_C1_NG.mat') ;
load('results/output_robustness_R1_C1_Gaussian.mat') ;
quants_IRFsFEVDs = [0.05,  0.5,  0.95]; % Posterior Quantile Level
shocks = {' u_{t}^{s}', ' u_{t}^{d}',' u_{t}^{m}' };
shocks2 = {'Supply Shock','Demand Shock','Monetary Policy Shock'};
cumsumdummys = [1, 1 , 1 ]; % cumsumdummys = [1, 1 , 1, 1 ];
variables = { ' y_t',' \pi_t' , ' r_t'};
nrep = size(output_robustness_R1_C1_NG.gamma_A_mcmc,2);
% Impulse Response and FEVD Analysis of the Non-Gaussian Model
h = 21; n = size(output_robustness_R1_C1_NG.input.y,2); p = output_robustness_R1_C1_NG.input.p;
cumsumdummys_location = repmat(logical(cumsumdummys),1,3);  % ??
FEVD_save = zeros(h+1,n*(n),nrep);
irf_save = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C1_NG.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C1_NG.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C1_NG.shockvar_mcmc(:,j)];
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
nrep = size(output_robustness_R1_C1_Gaussian.gamma_A_mcmc,2);
FEVD_save2 = zeros(h+1,n*(n),nrep);
irf_save2 = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C1_Gaussian.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C1_Gaussian.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C1_Gaussian.shockvar_mcmc(:,j)];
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

robustness_mGauss(:,1:3,:)= IRFqs_G(:, 7:9, :);
robustness_mNGauss(:,1:3  ,:)= IRFqs_NG(:, 7:9, :);



addpath('auxiliary functions','results')
load('results/output_robustness_R1_C2_NG.mat') ;
load('results/output_robustness_R1_C2_Gaussian.mat') ;
quants_IRFsFEVDs = [0.05,  0.5,  0.95]; % Posterior Quantile Level
shocks = {' u_{t}^{s}', ' u_{t}^{d}',' u_{t}^{m}' };
shocks2 = {'Supply Shock','Demand Shock','Monetary Policy Shock'};
cumsumdummys = [1, 1 , 1 ]; % cumsumdummys = [1, 1 , 1, 1 ];
variables = { ' y_t',' \pi_t' , ' r_t'};
nrep = size(output_robustness_R1_C2_NG.gamma_A_mcmc,2);
% Impulse Response and FEVD Analysis of the Non-Gaussian Model
h = 21; n = size(output_robustness_R1_C2_NG.input.y,2); p = output_robustness_R1_C2_NG.input.p;
cumsumdummys_location = repmat(logical(cumsumdummys),1,3);  % ??
FEVD_save = zeros(h+1,n*(n),nrep);
irf_save = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C2_NG.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C2_NG.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C2_NG.shockvar_mcmc(:,j)];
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
nrep = size(output_robustness_R1_C2_Gaussian.gamma_A_mcmc,2);
FEVD_save2 = zeros(h+1,n*(n),nrep);
irf_save2 = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C2_Gaussian.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C2_Gaussian.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C2_Gaussian.shockvar_mcmc(:,j)];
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


robustness_mGauss(:,4:6,:)= IRFqs_G(:, 7:9, :);
robustness_mNGauss(:,4:6  ,:)= IRFqs_NG(:, 7:9, :);





addpath('auxiliary functions','results')
load('results/output_robustness_R1_C3_NG.mat') ;
load('results/output_robustness_R1_C3_Gaussian.mat') ;
quants_IRFsFEVDs = [0.05,  0.5,  0.95]; % Posterior Quantile Level
shocks = {' u_{t}^{s}', ' u_{t}^{d}',' u_{t}^{m}' };
shocks2 = {'Supply Shock','Demand Shock','Monetary Policy Shock'};
cumsumdummys = [1, 1 , 1 ]; % cumsumdummys = [1, 1 , 1, 1 ];
variables = { ' y_t',' \pi_t' , ' r_t'};
nrep = size(output_robustness_R1_C3_NG.gamma_A_mcmc,2);
% Impulse Response and FEVD Analysis of the Non-Gaussian Model
h = 21; n = size(output_robustness_R1_C3_NG.input.y,2); p = output_robustness_R1_C3_NG.input.p;
cumsumdummys_location = repmat(logical(cumsumdummys),1,3);  % ??
FEVD_save = zeros(h+1,n*(n),nrep);
irf_save = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C3_NG.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C3_NG.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C3_NG.shockvar_mcmc(:,j)];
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
nrep = size(output_robustness_R1_C3_Gaussian.gamma_A_mcmc,2);
FEVD_save2 = zeros(h+1,n*(n),nrep);
irf_save2 = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C3_Gaussian.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C3_Gaussian.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C3_Gaussian.shockvar_mcmc(:,j)];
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


robustness_mGauss(:,7:9,:)= IRFqs_G(:, 7:9, :);
robustness_mNGauss(:,7:9  ,:)= IRFqs_NG(:, 7:9, :);




addpath('auxiliary functions','results')
load('results/output_robustness_R1_C4_NG.mat') ;
load('results/output_robustness_R1_C4_Gaussian.mat') ;
quants_IRFsFEVDs = [0.05,  0.5,  0.95]; % Posterior Quantile Level
shocks = {' u_{t}^{s}', ' u_{t}^{d}',' u_{t}^{m}' };
shocks2 = {'Supply Shock','Demand Shock','Monetary Policy Shock'};
cumsumdummys = [1, 1 , 1 ]; % cumsumdummys = [1, 1 , 1, 1 ];
variables = { ' y_t',' \pi_t' , ' r_t'};
nrep = size(output_robustness_R1_C4_NG.gamma_A_mcmc,2);
% Impulse Response and FEVD Analysis of the Non-Gaussian Model
h = 21; n = size(output_robustness_R1_C4_NG.input.y,2); p = output_robustness_R1_C4_NG.input.p;
cumsumdummys_location = repmat(logical(cumsumdummys),1,3);  % ??
FEVD_save = zeros(h+1,n*(n),nrep);
irf_save = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C4_NG.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C4_NG.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C4_NG.shockvar_mcmc(:,j)];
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
nrep = size(output_robustness_R1_C4_Gaussian.gamma_A_mcmc,2);
FEVD_save2 = zeros(h+1,n*(n),nrep);
irf_save2 = zeros(h+1,n*(n),nrep);
for j=1:nrep
    clc; disp(j/nrep)
    % IRFs
    Aplus_j =  reshape(output_robustness_R1_C4_Gaussian.vAplus_mcmc(:,j),n*p,n)';
    [AA, J] = companion(Aplus_j(:,1:n*p), 0);
    Apoweri = AA;
    Phis = zeros(n,n,h+1);
    Phis(:,:,1) = eye(n);
    for ii = 1:h
        Phis(:,:,ii+1) = J*Apoweri*J';
        Apoweri = Apoweri * AA;
    end
    Aj = reshape(output_robustness_R1_C4_Gaussian.vA_mcmc(:,j),n,n);
    Sig2j = [output_robustness_R1_C4_Gaussian.shockvar_mcmc(:,j)];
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


robustness_mGauss(:,10:12,:)= IRFqs_G(:, 7:9, :);
robustness_mNGauss(:,10:12  ,:)= IRFqs_NG(:, 7:9, :);

% Create the figure
hFig6 = figure(6);

% Define horizon based on the length of the first dimension
horizon = (0:size(robustness_mGauss, 1) - 1)'; % This ensures horizon has length 22
xgraph = [horizon', fliplr(horizon')];
a = 1;
facealpha = 0.2;
n_rows = 3; % Number of rows in the subplot grid
n_cols = 4; % Number of columns in the subplot grid

for i = 1:n_rows
    for ii = 1:n_cols
        subplot(n_rows, n_cols, a)
        hold on; grid on;
        
        % Calculate the correct index for accessing array elements
        idx = (ii - 1) * n_rows + i;
        if idx > size(robustness_mGauss, 2)
            continue; % Skip if index exceeds the number of columns
        end
        
        p1 = plot(horizon, robustness_mGauss(:, idx, 2), 'b', 'LineWidth', 1.3, 'markersize', 3);
        p1.LineStyle = '--';
        plot(horizon, robustness_mNGauss(:, idx, 2), 'r', 'LineWidth', 1.3, 'markersize', 3)
        line([horizon(1), horizon(end)], [0, 0], 'color', [105, 105, 105] / 255)
        
        Y_1 = [robustness_mNGauss(:, idx, 1)', fliplr(robustness_mNGauss(:, idx, 3)')];
        bounds = fill(xgraph, Y_1, color_1, 'LineStyle', '-');
        set(bounds, 'FaceColor', color_1, 'EdgeColor', color_1, 'FaceAlpha', facealpha);
        
        line([horizon(1), horizon(end)], [0, 0], 'color', [105, 105, 105] / 255)
        Y_1 = [robustness_mGauss(:, idx, 1)', fliplr(robustness_mGauss(:, idx, 3)')];
        bounds = fill(xgraph, Y_1, color_2, 'LineStyle', '--');
        set(bounds, 'FaceColor', color_2, 'EdgeColor', color_2, 'FaceAlpha', facealpha);
        
        hold off
        xlim([horizon(1), horizon(end)])
        ylim([-1.5, 1.5])
        
        xticks([0, 4:4:h])
        a = a + 1;
        
        
    end
end

% Check if the figure handle is valid before setting properties
if ishandle(hFig6)
    set(gcf, 'PaperPositionMode', 'auto')
    set(hFig6, 'Position', [30 50 900 700])
    hFig6 = tightfig(hFig6);
    print(hFig6, 'results/Figures/Figure_6_IRF', '-painters', '-dpdf')
    % close(hFig6)
else
    error('Figure handle is invalid or deleted.')
end