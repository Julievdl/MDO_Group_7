    function [] = EMWET_write_loads(design_vars, derived_vars)
    % Writes the loads input file for the current cl(y) and cm(y)
    % Converted to actual forces at the load scenario
    
    % Extrapolate cl_y and cm_y to root and tip using a spline
    y = [0, transpose(derived_vars.y_clcm), design_vars.s];
    cl_y = spline(derived_vars.y_clcm, derived_vars.c_l, y);
    cm_y = spline(derived_vars.y_clcm, derived_vars.c_m, y);
    c_y = [design_vars.c_r, transpose(derived_vars.c_clcm), derived_vars.c_t];
    
    % Calculate dimensionless spanwise positions for EMWET
    eta_y = y ./ design_vars.s;
    
% Calculate lift per unit span
L_y = derived_vars.q_MO * cl_y .* c_y;

% Calculate pitching moment per unit span
% TODO: Verify Q3D cm_c4 normalisation with TA

% Current implementation (MAC-based)
%M_y = derived_vars.q_MO * derived_vars.MAC * cm_y .* c_y;

% Alternative implementation (local chord-based)
M_y = derived_vars.q_MO * cm_y .* (c_y.^2);
    

    % Write file in correct format
    fid = fopen('EMWET_iteration.load','wt');
    assert(fid ~= -1, 'Cannot open EMWET load file.');
    
    for line = 1:numel(y)
        fprintf(fid,'%.12f\t%.12f\t%.12f\n',eta_y(line),L_y(line),M_y(line));
    end
    
    fclose(fid);
end