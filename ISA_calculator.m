function [rho, a, V, q, Re, mu] = ISA_calculator (M, h, derived_vars, fixed_vars)
    % Also takes M and h as input (because Mach and height differ 
    % for the different disciplines)
    % Run once per case after the new cruise M and h are determined 
    % stays constant during MDA convergence

    % Temperature at altitude h, 
    % only two bands considered according to h_cruise bounds
    if h < 11000
        T_h = fixed_vars.T_0 - fixed_vars.a_0 * h; % K
        p_h = fixed_vars.p_0 * (1 - ((fixed_vars.a_0/fixed_vars.T_0) * h))^(fixed_vars.g_0/(fixed_vars.R_air * fixed_vars.a_0)); % Pa

    elseif h >= 11000 && h <= 20000
        T_h = fixed_vars.T_11; % K
        p_h = fixed_vars.p_11 * exp(-fixed_vars.g_0 * (h - 11000)/(fixed_vars.R_air * T_h)); % Pa

    else
        error("Incorrect h input in ISA_calculator");
    end
    
    %Density with perfect gas law
    rho = p_h /(fixed_vars.R_air * T_h);
    
    %Speed of sound
    a = sqrt(fixed_vars.gamma_air * fixed_vars.R_air * T_h);
    
    %Velocity from Mach and speed of sound
    V = M * a;
    
    %Dynamic pressure
    q = 0.5 * rho * V^2;
    
    %Dynamic viscosity (Sutherlands formula)
    mu = fixed_vars.mu_0 * (T_h/fixed_vars.T_0)^(3/2) * (fixed_vars.T_0 + fixed_vars.Suth) / (T_h + fixed_vars.Suth);

    %Reynolds number
    Re = (rho * V * derived_vars.MAC) / mu;

end