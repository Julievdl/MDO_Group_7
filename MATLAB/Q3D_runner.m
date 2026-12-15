function [Res] = Q3D_runner(viscous, design_vars, derived_vars, fixed_vars)
    % Setup the Q3D inputs according to the needs (viscous or inviscid)
    % Then run the program and return the results

    %Unpack used variables from structs

    
    % Wing planform geometry 
    %                x    y     z   chord(m)    twist angle (deg) 
    AC.Wing.Geom = [0, ...
                    0, ...
                    0, ...
                    design_vars.c_r, ...
                    0;

                    fixed_vars.b_k * tand(design_vars.Lambda_LE), ...
                    fixed_vars.b_k, ...
                    fixed_vars.b_k * tand(fixed_vars.Gamma_dihedral), ...
                    derived_vars.c_k, ...
                    fixed_vars.theta_k;

                    design_vars.s * tand(design_vars.Lambda_LE), ...
                    design_vars.s, ...
                    design_vars.s * tand(fixed_vars.Gamma_dihedral), ...
                    derived_vars.c_t, ...
                    fixed_vars.theta_t];

    % Wing incidence angle (degree)
    AC.Wing.inc  = fixed_vars.theta_r;   
                
                
    % Airfoil coefficients input matrix
    %                    | ->     upper curve coeff.                <-|   | ->       lower curve coeff.       <-| 
    AC.Wing.Airfoils   = [design_vars.A_u, design_vars.A_l;
                          design_vars.A_u, design_vars.A_l];

                      
    AC.Wing.eta = [0;1];  % Spanwise location of the airfoil sections
    
    % Viscous vs inviscid
    AC.Visc  = viscous;              % 0 for inviscid and 1 for viscous analysis
    AC.Aero.MaxIterIndex = fixed_vars.Q3D_K_max;    %Maximum number of Iteration for the
                                    %convergence of viscous calculation
    

    if viscous == 0
        %Inviscid analysis -> MMO
        %CL calculation
        CL_invisc = (derived_vars.m_TO * fixed_vars.g_0 * fixed_vars.n_max) / (derived_vars.q_MO * derived_vars.S);
        
        % Flight Condition
        AC.Aero.V     = derived_vars.V_MO_ref;            % flight speed (m/s)
        AC.Aero.rho   = derived_vars.rho_cruise;         % air density  (kg/m3)
        AC.Aero.alt   = design_vars.h_cruise;             % flight altitude (m)
        AC.Aero.Re    = derived_vars.Re_MO;        % reynolds number (bqased on mean aerodynamic chord)
        AC.Aero.M     = fixed_vars.M_MO_ref;           % flight Mach number 
        AC.Aero.CL    = CL_invisc;          % lift coefficient - comment this line to run the code for given alpha% 
    
    elseif viscous == 1 || viscous == 2
        %Viscous analysis -> cruise

        %CL calculation
        CL_visc = (derived_vars.m_des * fixed_vars.g_0) / (derived_vars.q_cruise * derived_vars.S);

        % Flight Condition
        AC.Aero.V     = derived_vars.V_cruise;            % flight speed (m/s)
        AC.Aero.rho   = derived_vars.rho_cruise;         % air density  (kg/m3)
        AC.Aero.alt   = design_vars.h_cruise;             % flight altitude (m)
        AC.Aero.Re    = derived_vars.Re_cruise;        % reynolds number (bqased on mean aerodynamic chord)
        AC.Aero.M     = design_vars.M_cruise;           % flight Mach number 
        AC.Aero.CL    = CL_visc;          % lift coefficient - comment this line to run the code for given alpha% 
    
    else
        %Invalid input -> Raise error
        error("Invalid Q3D_runner viscous parameter input")
    end
    
    if viscous == 2
        AC.Visc = 0;
    end
    Res = Q3D_solver(AC);
    disp("Q3D done")
end