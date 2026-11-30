function[] = loads(Q3D_maxIters, design_vars, derived_vars, fixed)
    % Perform the Q3D analysis in inviscid mode at MMO conditions
    Res = Q3D_runner(1, Q3D_maxIters, design_vars, derived_vars, fixed);
    
    derived_vars.y_clcm = Res.Wing.Yst;
    derived_vars.c_l = Res.Wing.cl;
    derived_vars.c_m = Res.Wing.cm_c4;
    derived_vars.c_clcm = Res.Wing.chord;
end
