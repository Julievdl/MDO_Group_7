function[] = EMWET_write_loads(design_vars, derived_vars, fixed)
    %Writes the loads input file for the current cl(y) and cm(y)
    %Converted to actual forces at the load scenario
    fid = fopen( 'EMWET_iteration.load','wt');

    fprintf(fid,"a");
    
end