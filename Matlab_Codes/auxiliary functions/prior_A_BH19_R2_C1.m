function [ check, logprior ] = prior_A_BH19_R2_C1( Ai, i )
%------------------------------------------------------------------------- 
% DESCRIPTION:
%   This function checks the constraints and computes the log prior
%   probability for the parameters underlying the ith row of the
%   structural matrix A in the oil market model
%
% INPUTS:
%   - Ai: The i-th row of A
%   - i: 
%
% OUTPUTS:
%   - check: A flag indicating if the parameter satisfies the constraints.
%   - logprior: The log prior probability for the parameter. 
%-------------------------------------------------------------------------  



check = 0; logprior = -inf;
% The A matrix in the BH19 model is:
% A =  [1,     0,    -a_qp,       0,          0;...
%     0,      1,    -a_yp,       0,          0;...
%     1,  -b_qy,    -b_qp,       0,         -1;...
%     -psi_1,     0 ,   -psi_3,       0,          1;...
%     0,       0,        0, 1./sig5, -chi./sig5];



% A =  [1,     -a_s,              0;...
%     1,      -b_d,              -g_d;...
%     -(1-rho)*0.5,  -(1-rho)*1.5,    1];




check = 0; logprior = -inf;
if i == 1
    a_s = -Ai(2); % alpha(s): Effect of π on supply (sign: positive)
    if a_s>-2
        check = 1;        
        c_alpha_s = 2; sigma_alpha_s = 0.4; nu_alpha_s = 3;
        logprior = -.5*(nu_alpha_s+1)./2*log(1+((a_s-c_alpha_s)./sigma_alpha_s).^2./nu_alpha_s);
    end
elseif i == 2
    b_d = -Ai(2);  % beta(d): Effect of π on demand (sign: unrestricted)
    g_d = -Ai(3);  % gamma(d): Effect of r on demand (sign: negative)
    if g_d<0
        check = 1; 
        c_beta_d = 0.75; sigma_beta_d = 0.4; nu_beta_d = 3;
        c_gamma_d = -1; sigma_gamma_d = 0.4; nu_gamma_d = 3;
        lp1 = -.5*(nu_beta_d+1)./2*log(1+((b_d-c_beta_d)./sigma_beta_d).^2./nu_beta_d);
        lp2 = -.5*(nu_gamma_d+1)./2*log(1+((g_d-c_gamma_d)./sigma_gamma_d).^2./nu_gamma_d);
        logprior = lp1 + lp2;
    end
elseif i == 3
    rho1 = -Ai(1)/0.5;rho=1-rho1; % -(1-rho)shi(y): Fed response to y (sign: positive)
    %rho_shi_pie = -Ai(2); % -(1-rho)shi(π): Fed response to π (sign: positive)
    
    if  rho <1 && rho > 0%rho_shi_y>0 && rho_shi_pie>0 && rho_shi_y <1 && rho_shi_pie < 1
        check = 1;
        alpha_k = 2.6; beta_k = 2.6;
        %c_rho_shi_y = 0.5; sigma_rho_shi_y = 0.4; nu_rho_shi_y = 3;
        %c_rho_shi_pie = 1.5; sigma_rho_shi_pie = 0.4; nu_rho_shi_pie = 3;
        %lp1 = -.5*(nu_rho_shi_y+1)./2*log(1+((rho_shi_y-c_rho_shi_y)./sigma_rho_shi_y).^2./nu_rho_shi_y);
        %lp2 = -.5*(nu_rho_shi_pie+1)./2*log(1+((rho_shi_pie-c_rho_shi_pie)./sigma_rho_shi_pie).^2./nu_rho_shi_pie);
        %lp1 = beta_prior(rho_shi_y,alpha_k,beta_k);
        % x = [chi,rhostar]
        feval=@(x)[ -0.5*(1-x(1)) ; -1.5*(1-x(1))];
        J = Gradp(feval,rho);
        ldetJ = LogAbsDet(J);
        lp1 = beta_prior(rho,alpha_k,beta_k);   %rand; 
        lp2 = beta_prior(rho,alpha_k,beta_k);   %rand; 

        logprior = log(lp1) +log(lp2)-ldetJ;
    end 
end
 


end











 
% A =  [1,     0,    -a_qp,       0,          0;...
%     0,      1,    -a_yp,       0,          0;...
%     1,  -b_qy,    -b_qp,       0,         -1;...
%     -psi_1,     0 ,   -psi_3,       0,          1;...
%     0,       0,        0, 1./sig5, -chi./sig5];




