function [derived_vars] = coupled_disciplines(design_vars, derived_vars, fixed_vars)
    %Runs all the disciplines in succession and updates the derived_vars
    %struct

    %To get the updated derived_vars struct outside of the scope of this
    %function, call it as:
    %
    % var_name = coupled_disciplines(design_vars, derived_vars, fixed)
    %
    % With var_name any name you wanna give the updated derived variables
    % struct.

    
    %Run the loads discipline
    disp("loads")
    [derived_vars.C_L_nmax, derived_vars.y_clcm, ...
     derived_vars.c_l, derived_vars.c_m, ...
     derived_vars.c_clcm] = loads(design_vars, derived_vars, fixed_vars);
    
    %Run the structures discipline
    disp("structures")
    [derived_vars.m_wing, derived_vars.m_TO, ...
     derived_vars.m_ZF] = structures(design_vars, derived_vars, fixed_vars);
    
    %Run the aerodynamics discipline
    disp("Aerodynamics")
    [derived_vars.C_L_des, derived_vars.C_D_wing, ...
     derived_vars.D_AW, derived_vars.C_D_des, ...
     derived_vars.m_des] = aerodynamics(design_vars, derived_vars, fixed_vars);
    
    %Run the performance discipline
    disp("Performance")
    [derived_vars.eta, derived_vars.c_T, ...
     derived_vars.m_f] = performance(design_vars, derived_vars, fixed_vars);

    %Calculate CO2 mass from fuel mass
    derived_vars.m_CO2 = 3.16 * derived_vars.m_f;

end