function [v, d, f] = initialisation()

% Load input parameters
[v, d, f] = input_parameters();

% Update wing geometry and fuel tank volume
d = update_geometry(v, d, f);

% Constraint references are frozen only after the run 0 MDA.

% Update atmospheric properties
d = update_atmosphere(v, d, f);

% Calculate fixed reference dynamic pressure
[~, ~, ~, f.q_cruise_ref, ~, ~] = ...
    ISA_calculator(f.M_cruise_ref, ...
    f.h_cruise_ref, d, f);

end

