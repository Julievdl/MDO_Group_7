function d = update_atmosphere(v, d, f)

% Calculate atmospheric properties at cruise conditions
[d.rho_cruise, d.a_sound, d.V_cruise, ...
    d.q_cruise, d.Re_cruise, d.mu] = ...
    ISA_calculator(v.M_cruise, v.h_cruise, d, f);

% Calculate atmospheric properties at critical sizing conditions
[~, ~, d.V_MO_ref, d.q_MO, d.Re_MO, ~] = ...
    ISA_calculator(f.M_MO_ref, v.h_cruise, d, f);

end