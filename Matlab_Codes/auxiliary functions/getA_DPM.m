function A = getA_DPM( x )
%-------------------------------------------------------------------------
% DESCRIPTION:
% This function constructs the A matrix of the Baumeister and Hamilton model. 
% INPUT:
%   - x: Parameter vector of size (8 (now: 5), 1) containing the following elements:
%                OlD    New
%        - x(1): a_qp   a_s
%        - x(2): a_yp   b_d
%        - x(3): b_qy   g_d
%        - x(4): b_qp   rho_shi_y
%        - x(5): psi_1  rho_shi_pie
%        - x(6): psi_3   rho
%        - x(7): chi      -
%        - x(8): rhostar  -
%
%   AUTHOR:
%   Robin Braun
%   robin.braun@bankofengland.co.uk
%   Bank of England
%
%   DATE:
%   04/05/2023
%-------------------------------------------------------------------------

a_s  = x(1);
b_d  = x(2);
g_d  = x(3);
rho = x(4);
%rho_shi_y  = x(4);
%rho_shi_pie = x(5);
%psi_3 = x(6);
%chi = x(7);
%rhostar = x(8);  
%a1 = 1./sqrt( rhostar/(1-rhostar)*chi^(-2)*1.3 );
%a2 = -chi./sqrt( rhostar/(1-rhostar)*chi^(-2)*1.3 );
%A =  [1,     0,    -a_qp,       0,          0;...
%    0,      1,    -a_yp,       0,          0;...
%    1,  -b_qy,    -b_qp,       0,         -1;...
%    -psi_1,     0 ,   -psi_3,       0,          1;...
%    0,       0,        0,           a1,        a2]; 
A =  [1,     -a_s,    0;...
    1,      -b_d,    -g_d;...
    -(1-rho)*0.5,  -(1-rho)*1.5,         1];
    
end

