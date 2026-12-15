function [f_hat, d, mda_info] = aircraft_objective( ...
    z, box, d_initial, f, CO2_initial)

% Calculate normalised aircraft CO2 emissions
% for the current design vector

%% 1. Decode normalised design variables

v = decode_design(z, box);

%% 2. Initialise coupled variables

d = d_initial;

%% 3. Evaluate current aircraft design

[d, mda_info] = evaluate_design(v, d, f);

%% 4. Check MDA convergence

if ~mda_info.converged

    error('Objective:NoConvergence', ...
        'MDA did not converge.');

end

%% 5. Check objective reference value

if ~isfinite(CO2_initial) || CO2_initial <= 0

    error('Objective:InvalidReference', ...
        'Invalid reference CO2 emissions.');

end

%% 6. Calculate normalised objective

f_hat = d.m_CO2 / CO2_initial;

%% 7. Check objective validity

if ~isreal(f_hat) || ~isfinite(f_hat) || f_hat <= 0

    error('Objective:InvalidValue', ...
        'Invalid objective function value.');

end

end