function[C_L_nmax, y_clcm, c_l, c_m, c_clcm] = loads(design_vars, derived_vars, fixed)

    % Perform the Q3D analysis in inviscid mode at MMO conditions
    Res = Q3D_runner(0, design_vars, derived_vars, fixed);
    
    C_L_nmax = Res.CLwing;
    y_clcm = Res.Wing.Yst;
    c_l = Res.Wing.cl;
    c_m = Res.Wing.cm_c4;
    c_clcm = Res.Wing.chord;

end
