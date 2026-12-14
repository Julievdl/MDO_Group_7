function[] = EMWET_write_loads(design_vars, derived_vars)
    %Writes the loads input file for the current cl(y) and cm(y)
    %Converted to actual forces at the load scenario
    
    %Extrapolate cl_y and cm_y to root and tip using a spline
    y = [0, transpose(derived_vars.y_clcm), design_vars.s];
    cl_y = spline(derived_vars.y_clcm, derived_vars.c_l, y);
    cm_y = spline(derived_vars.y_clcm, derived_vars.c_m, y);
    c_y = [design_vars.c_r, transpose(derived_vars.c_clcm), derived_vars.c_t];
    
    %Calculate the lift per section of span
    L_y = derived_vars.q_MO * cl_y .* c_y;

    %Calculate the moment per section of span
    M_y = derived_vars.q_MO * derived_vars.MAC * cm_y .* c_y;
    
    %Return y to normalized form
    y = y ./ design_vars.s;

    %Write file in correct format
    fid = fopen( 'EMWET_iteration.load','wt');
    
    for line = 1:numel(y)
        fprintf(fid,'%f\t%f\t%f\n',y(line),L_y(line),M_y(line));
    end
    
    fclose(fid);
end