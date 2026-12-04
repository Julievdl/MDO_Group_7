function [] = write_airfoil(design_vars)
    % Use D_airfoil2 function to turn CST coefficients back into x-y
    x = (0:0.01:1)';
    [xu,xl,d,l,g] = D_airfoil2(design_vars.A_u,design_vars.A_l,x);
    
    %Column vectors
    xu_col = flip(xu)';
    xl_col = xl';
    xl_col = xl_col(:,2:end);
    
    airfoil_coor = [xu_col,xl_col]'

    fid = fopen("airfoil.dat","wt");
    
    
    for c = 1:size(airfoil_coor,1)
        fprintf(fid, "%g \t %g \n", airfoil_coor(c,1),airfoil_coor(c,2));
    end
    
    fclose(fid);
end