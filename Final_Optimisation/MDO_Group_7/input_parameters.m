function[v,d,f] = input_parameters()
    % Contains three structs, one for the design variables (v), 
    % one for the derived variables (d) and
    % one for the fixed variables (f)
    
    %  DESIGN VARIABLES
    % ------------------------------------------------------------------------
    v.A_u         = [0.17423871, 0.05284294, 0.21809650, 0.03605164, 0.23310675, 0.40161414];   % Upper CST coefficients A_{u,0..5}
    v.A_l         = [-0.16723959, -0.12639636, -0.01939477, -0.37741376, 0.07318980, 0.37160210];   % Lower CST coefficients A_{l,0..5}
    v.c_r         = 10.8969;         % Root chord [m]
    v.lambda_kt   = 0.332799;        % Outboard taper c_t/c_k [-]
    v.s           = 23.785;          % Semispan [m]
    v.Lambda_LE   = 35.2;            % Leading-edge sweep [deg]
    v.M_cruise    = 0.80198;         % Cruise Mach number [-]
    v.h_cruise    = 11887.2;         % Cruise altitude [m]
    

    % DERIVED GEOMETRY AND AIRFOIL QUANTITIES
    % Calculated by update_geometry.m
    % ------------------------------------------------------------------------

    d.airfoil     = 'airfoil.dat';  % Airfoil dat file name (for EMWET)
    d.b           = NaN;            % Full span 2s [m]
    d.c_k         = NaN;            % Kink chord [m]
    d.c_t         = NaN;            % Tip chord [m]
    d.c_y         = NaN;            % Local chord c(y) [m]
    d.c_e         = NaN;            % Chord at tank endpoint [m]
    d.k_thick     = 0.7434;         % Initial thickness-scaling factor [-]
    d.S           = NaN;            % Full planform area [m^2]
    d.MAC         = NaN;            % Model mean aerodynamic chord [m]
    d.AR          = NaN;
    d.y_e         = NaN;            % Tank endpoint 0.85s [m]
    d.I_tank      = NaN;            % Normalized tank-section integral [-]
    d.A_tank      = NaN;            % Local geometric tank cross-sectional area [m^2]
    d.V_tank      = NaN;            % Combined geometric tank volume [m^3]
    d.V_usable    = NaN;            % Usable volume f_tank*V_tank [m^3]
  
    
    %  DISCIPLINARY QUANTITIES AND MASSES
    % ------------------------------------------------------------------------
 
    d.C_L_des     = NaN;    % Lift coefficient, cruise design [-]
    d.C_L_nmax    = NaN;    % Lift coefficient, sizing condition [-]
    d.C_D_des     = NaN;    % Total-aircraft drag coefficient [-]
    d.C_D_wing    = NaN;    % Wing drag coefficient [-]
    d.D_AW        = NaN;    % Aircraft-less-wing drag force, current [N]
    d.c_l         = NaN;    % Local section lift coefficient [-]
    d.c_m         = NaN;    % Local section pitching-moment coefficient [-]
    d.y_clcm      = NaN;    % Y-location of VLM strips [m]
    d.c_clcm      = NaN;    % Chord at VLM strips [m]
    d.V_cruise    = NaN;    % Cruise true airspeed [m/s]
    d.a_sound     = NaN;    % Local speed of sound [m/s]
    d.V_MO_ref    = NaN;    % Sizing speed M_MO,ref*a(h_cruise) [m/s]
    d.q_cruise    = NaN;    % Cruise dynamic pressure [Pa]
    d.Re_cruise   = NaN;    % Reynolds number based on MAC [-]
    d.rho_cruise  = NaN;    % Air density [kg/m^3]
    d.q_MO        = NaN;    % Maximum operating dynamic pressure [Pa]
    d.Re_MO       = NaN;    % Sizing Reynolds number based on MAC [-]
    d.mu          = NaN;    % Dynamic viscosity [Pa s]
    d.c_T         = NaN;    % Weight-based thrust-specific fuel consumption [1/s]
    d.eta         = NaN;    % Engine performance correction factor [-]
    d.m_f         = NaN;    % Required mission fuel mass [kg]
    d.m_wing      = NaN;    % Wing structural mass [kg]
    d.m_TO        = NaN;    % Maximum takeoff mass [kg]
    d.m_des       = NaN;    % Mid-cruise design mass [kg]
    d.m_ZF        = NaN;    % Design zero-fuel mass [kg]
    d.m_CO2       = NaN;    % Emitted CO2 mass 3.16*m_f [kg]
    d.V_fuel      = NaN;    % Required fuel volume m_f/rho_f [m^3]
    d.E_LD        = NaN;    % Aircraft aerodynamic efficiency [-]
    d.phi         = NaN;    % Mission fuel fraction m_f/m_TO [-]
    d.W_S         = NaN;    % Wing loading [N/m^2]

    %  FIXED PARAMETERS AND REFERENCE DATA
    % ------------------------------------------------------------------------
    
    f.b_k           = 7.92;          % Kink station from centreline [m]
    f.b_eng         = 7.92;          % Engine station from centreline [m]
    f.Lambda_TE_k   = 10.5;          % Inboard trailing-edge sweep [deg]
    f.b_tank_start  = 0;             % Tank start at centreline [m]
    f.eta_tank_end  = 0.85;          % Tank extent, fraction of semispan [-]
    f.xi_f          = 0.15;          % Front spar chord fraction [-]
    f.xi_a          = 0.60;          % Rear spar chord fraction [-]
    f.zeta_TE_u     = -0.00105004;   % Normalized upper trailing-edge height [-]
    f.zeta_TE_l     = -0.00150172;   % Normalized lower trailing-edge height [-]
    f.f_tank        = 0.93;          % Usable-volume fraction [-]
    f.rho_f         = 817;           % Fuel density [kg/m^3]
    f.S_ref         = 283.3;         % Dataset wing area [m^2]
    f.MAC_ref       = 6.98;          % Dataset MAC [m]
    f.m_TO_ref      = 156489;        % Dataset maximum takeoff mass [kg]
    f.m_PL          = 24795;         % Design payload mass [kg]
    f.m_f_data      = 44559;         % Dataset fuel mass [kg]
    f.m_ZF_ref      = 126099;        % Dataset zero-fuel mass [kg]
    f.m_OE_ref     = 87135;          % Operational empty mass [kg]
    f.m_fixed       = NaN;           % Aircraft less wing and fuel mass [kg]
    f.m_eng         = 4440.7;        % Reported engine mass [kg]
    f.h_cruise_ref  = 11887.2;       % Reference altitude [m]
    f.V_cruise_ref  = 236.64;        % Reference true airspeed [m/s]
    f.M_cruise_ref  = 0.80198;       % Reference Mach number [-]
    f.M_MO_ref      = 0.86;          % Maximum operating Mach [-]
    f.q_cruise_ref  = NaN;           % Reference dynamic pressure [Pa]
    f.c_T_ref       = 1.8639e-4;     % Reference weight-based SFC [1/s]
    f.R_range       = 7.44504e6;     % Design range [m]
    f.N_eng         = 2;             % Engine count [-]
    f.n_max         = 2.5;           % Maximum load factor [-]
    f.p_rib         = 0.5;           % Rib pitch [m]
    f.E_al          = 70000;         % Aluminium elasticity modulus [N/mm^2]
    f.rho_al        = 2800;          % Aluminium density [kg/m^3]
    f.sigma_yield_tens = 295;        % Tensile yield stress [N/mm^2]
    f.sigma_yield_comp = 295;        % Compressive yield stress [N/mm^2]
    f.eta_stringer  = 0.96;          % Z-stringer efficiency [-]
    f.g_0           = 9.80665;       % Standard gravitational acceleration [m/s^2]
    f.gamma_air     = 1.4;           % Air heat-capacity ratio [-]
    f.R_air         = 287.05287;     % Air gas constant [J/(kg K)]
    f.mu_0          = 1.7894e-5;     % Dynamic viscosity at 288.15 K [kg/(m s)]
    f.Suth          = 110.4;         % Sutherland's constant [K]
    f.p_0           = 101325;        % Pressure at h = 0 m [Pa]
    f.p_11          = 22632.06;      % Pressure at h = 11000 [Pa]
    f.T_0           = 288.15;        % Temperature at h = 0 m [K]
    f.T_11          = 216.65;        % Temperature at h = 11000 [K]
    f.a_0           = 0.0065;        % Troposphere lapse rate [K/m] 
    f.V_tank_0      = NaN;       % Initial tank-volume normalization reference [m^3]
    f.m_ZF_design = f.m_OE_ref + f.m_PL;    % Zero-fuel mass at design loading conditions
    
    %  DRAG CALIBRATION, MDA AND FIXED ANGLES
    % ------------------------------------------------------------------------
    f.D_AW_ref      =  NaN;             % Aircraft-less-wing drag force, calibrated [N]
    f.C_D_AW        =  NaN;             % Aircraft-less-wing drag coefficient [-]
    f.E_ref         = 16;            % Assumed reference total L/D [-]
    f.eps_MDA       = 1e-5;          % Inner-loop residual tolerance [-]
    f.K_max         = 100;           % Inner-loop iteration limit [-]
    f.omega_MDA     = 0.5;
    f.Q3D_K_max     = 150;           % Q3D iteration limit [-]
    f.theta_r       = 4.3;             % Root incidence [deg]
    f.theta_k       = -1;             % Kink twist [deg]
    f.theta_t       = -3;             % Tip twist [deg]
    f.Gamma_dihedral = 6;            % Dihedral [deg]
    f.m_wing_ref    = NaN;             % Reference EMWET wing mass [kg]
    f.C_L_ref       = NaN;             % Reference lift coefficient [-]
    f.C_D_wing_ref  = NaN;             % Reference wing drag coefficient [-]
end
