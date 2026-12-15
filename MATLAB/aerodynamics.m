function [CL_des, CD_wing, D_AW, CD_des, m_des] = aerodynamics(design_vars, derived_vars, fixed_vars)
    %Run viscous Q3D to get the aircraft drag and lift coefficients
    %At design conditions
    
    %Calculate cruise design mass
    m_des = sqrt(derived_vars.m_TO * (derived_vars.m_TO - derived_vars.m_f));
    derived_vars.m_des = m_des;
    
    %Run Q3D
     % Clear previous warning information
    lastwarn('');

    % Run viscous cruise analysis
    Res = Q3D_runner(1, design_vars, ...
                 derived_vars, fixed_vars);

    % Retrieve latest solver warning
    warning_message = lastwarn;
    
    % Detect transonic solver divergence
if contains(lower(warning_message), ...
            'airfoil transonic analysis diverged')

    error('Q3D:InvalidAerodynamics', ...
        'Q3D transonic analysis diverged at Mach %.6f.', ...
        design_vars.M_cruise);

end

    % Check Q3D aerodynamic convergence

    if ~isfield(Res,'CDwing') || ...
            ~isfield(Res,'CLwing') || ...
            ~isscalar(Res.CDwing) || ...
            ~isscalar(Res.CLwing) || ...
            ~isreal(Res.CDwing) || ...
            ~isreal(Res.CLwing) || ...
            ~isfinite(Res.CDwing) || ...
            ~isfinite(Res.CLwing) || ...
            Res.CDwing <= 0 || ...
            Res.CLwing <= 0

        error('Q3D:InvalidAerodynamics', ...
            'Q3D viscous analysis failed at Mach %.6f.', ...
            design_vars.M_cruise);

    end

    CL_des = Res.CLwing;
    CD_wing = Res.CDwing;

    %Correct wingless drag with dynamic pressure
    D_AW = (derived_vars.q_cruise / fixed_vars.q_cruise_ref) * fixed_vars.D_AW_ref;
    CD_AW = D_AW / (derived_vars.q_cruise * derived_vars.S);

    CD_des = CD_wing + CD_AW;
    
end