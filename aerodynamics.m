function [CL_des, CD_wing, D_AW, CD_des, m_des] = aerodynamics(design_vars, derived_vars, fixed_vars)
    %Run viscous Q3D to get the aircraft drag and lift coefficients
    %At design conditions
    
    %Calculate cruise design mass
    m_des = sqrt(derived_vars.m_TO * (derived_vars.m_TO - derived_vars.m_f));
    derived_vars.m_des = m_des;
    
    %Run Q3D
    Res = Q3D_runner(0, design_vars, derived_vars, fixed_vars);

    CL_des = Res.CLwing;
    CD_wing = Res.CDiwing;

    %Correct wingless drag with dynamic pressure
    D_AW = (derived_vars.q_cruise / fixed_vars.q_cruise_ref) * fixed_vars.D_AW_ref;
    CD_AW = D_AW / (derived_vars.q_cruise * derived_vars.S);

    CD_des = CD_wing + CD_AW;
    
end