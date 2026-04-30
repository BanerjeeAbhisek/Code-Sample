%clear; clc; 
addpath('auxiliary functions','mex functions','models')
 
%% Load and set up the dataset used:  They did
%BH19data = readtimetable('data_BH_AER_updated.xlsx' ,'Sheet','Export');
%Yraw = [100*diff(log(BH19data.Production)),  100*diff(log(BH19data.WpppppppP)),...
 %   100*diff(log(BH19data.rRAC)),  BH19data.dInv(2:end)];
%dates = BH19data.dates(2:end);
%start_date = datetime(1975,2,1); % First date of the sample
%end_date = datetime(2019,12,31); % Last date of the sample  
%idx_sample = and(dates>=start_date, dates<=end_date);
%idx_train = dates<=start_date;
%y = Yraw(idx_sample,:);
%dates = dates(idx_sample); 
%p = 12;





%% Load and set up the dataset used:  I did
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


%% Estimate the non-Gaussian model
tic;
[output_baseline_NG] = model_BH19_NG(input);
toc;
save('results/output_baseline_NG.mat','output_baseline_NG')

%% Estimate the Gaussian model
tic;
[output_baseline_Gauss] = model_BH19_Gaussian(input);
toc;
save('results/output_baseline_Gauss.mat','output_baseline_Gauss')
%xx = output_baseline_Gauss.gamma_A_mcmc(:, end-899:end);
%% Estimate Student's t  model
%tic;
%[output_baseline_NG_student_t] = model_BH19_NG_student_t(input);
%toc;
%save('results/output_baseline_NG_student_t.mat','output_baseline_NG_student_t')



