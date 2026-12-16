function [eta_engine, cT, m_f] = performance(design_vars, derived_vars, fixed_vars)
    
    %Unpack used variables from structs
    V = derived_vars.V_cruise;
    V_ref = fixed_vars.V_cruise_ref;
    h = design_vars.h_cruise;
    h_ref = fixed_vars.h_cruise_ref;
    cT_ref = fixed_vars.c_T_ref;
    m_TO = derived_vars.m_TO;
    R = fixed_vars.R_range;
    CD = derived_vars.C_D_des;
    CL = derived_vars.C_L_des;


%Performance equations
% Calculate engine efficiency correction
eta_engine = exp(-((V - V_ref)^2 / (2 * 70^2)) ...
                 -((h - h_ref)^2 / (2 * 2500^2)));

cT = cT_ref / eta_engine;
m_f = m_TO * (1 - 0.938 * exp(-1 * R * (cT/V) * (CD/CL)));

end