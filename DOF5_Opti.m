%% 5-DOF PSO on (P*,G) grid: minimize Irms_pu s.t. P_pu = P*
clear; clc; close all;

%% ===================== User parameters =====================
lambda = 1.2;
n_max  = 51;

rhoP   = 2e3;   % power equality penalty

P_vec  = linspace(0.025, 1.00, 40);
G_vec  = linspace(0.05, 2.00, 40);

swarmSize = 100;
maxIter   = 200;

lb = [0,   0,   0,   0,   0];
ub = [pi, pi, pi/2,  pi, pi];

%% ===================== Precompute harmonics =====================
n = (1:1:n_max).';  



den   = (n.*lambda - 1./(n.*lambda));   % Xn/Zr
coefP = 1 ./ (n.^2 .* den);             % for power sum shape
wI    = 1 ./ (2 * n.^2 .* den.^2);      % for Irms_pu^2

S_P_max = lambda*(pi/2) * (sin(pi/(4*lambda))^2) / cos(pi/(2*lambda));

%% ===================== Allocate results =====================
NP = numel(P_vec);
NG = numel(G_vec);

Irms_PSO_5DOF_AS = nan(NG, NP);
PerrOpt = nan(NG, NP);

a1Opt = nan(NG, NP);
a2Opt = nan(NG, NP);
bOpt  = nan(NG, NP);
dOpt  = nan(NG, NP);
eOpt  = nan(NG, NP);

%% ===================== PSO options =====================
opts0 = optimoptions('particleswarm', ...
    'SwarmSize', swarmSize, ...
    'MaxIterations', maxIter, ...
    'Display', 'none', ...
    'FunctionTolerance', 1e-8);

%% ===================== Main loop =====================
for ig = 1:NG
    G = G_vec(ig);

    for ip = 1:NP
        Pstar = P_vec(ip);

        obj = @(x) objective_5dof(x, Pstar, G, n, coefP, wI, S_P_max, rhoP);


        [xbest, ~] = particleswarm(obj, 5, lb, ub, opts0);
        % ---- evaluate and store ----
        [Ppu, Irms_pu, alpha1, alpha2, beta, delta, epsi] = eval_P_I_5dof(xbest, G, n, coefP, wI, S_P_max);

        Irms_PSO_5DOF_AS(ig, ip) = Irms_pu;
        PerrOpt(ig, ip) = abs(Ppu - Pstar);

        a1Opt(ig, ip) = alpha1;
        a2Opt(ig, ip) = alpha2;
        bOpt(ig, ip)  = beta;
        dOpt(ig, ip)  = delta;
        eOpt(ig, ip)  = epsi;
    end

    fprintf('Done G = %.3f (%d/%d)\n', G, ig, NG);
end

%% ===================== Plot =====================
[Pgrid, Ggrid] = meshgrid(P_vec, G_vec);

figure('Color','w');
surf(Pgrid, Ggrid, Irms_PSO_5DOF_AS, 'FaceColor','c');hold on;
xlabel('P^* (normalized power)');
ylabel('G');
zlabel('min I_{rms,pu}');
title(sprintf('5-DOF PSO: min I_{rms,pu} s.t. P_{pu}=P^* (\\lambda=%.3g)', lambda));
grid on; box on; view(45,30); colorbar;


%% ===================== Local functions =====================

function J = objective_5dof(x, Pstar, G, n, coefP, wI, S_P_max, rhoP)
    [Ppu, Irms_pu] = eval_P_I_5dof(x, G, n, coefP, wI, S_P_max);
    if (x(5) > x(4))
        J = Irms_pu + rhoP*(Ppu - Pstar)^2+rhoP^2;
    else
        J = Irms_pu + rhoP*(Ppu - Pstar)^2;
    end

    if ((x(2)+x(1)) >pi )
           J =  J+rhoP^2;  
    end

end

function [Ppu, Irms_pu, alpha1, alpha2, beta, delta, epsi] = eval_P_I_5dof(x, G, n, coefP, wI, S_P_max)
    alpha1 = x(1); alpha2 = x(2); beta = x(3); delta = x(4); epsi = x(5);

    
    oddMask = mod(n,2)==1;% odd harmonics
    % --- symmetry canonicalization: alpha1 <= alpha2 ---
    if alpha1 > alpha2
        tmp = alpha1; alpha1 = alpha2; alpha2 = tmp;
    end  
 
    an = oddMask.*cos(n*alpha1/2) .* cos(n*alpha2/2);
    bn = sin(n*delta/2) .* sin(n*(delta - epsi)/2);  

    % Normalized power
    SP  = sum( oddMask.*coefP .* (an .* bn) .* sin(n*beta) );
    Ppu = SP / S_P_max;

    % RMS current (pu)
    An = (G*bn) .* sin(n*beta);
    Bn = (G*bn) .* cos(n*beta) - an;
    Irms_pu = sqrt( sum( wI .* (An.^2 + Bn.^2) ) );

 
end

