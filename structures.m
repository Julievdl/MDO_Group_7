function[m_wing, m_to, m_ZF] = structures(design_vars, derived_vars, fixed_vars)
    
    %Write airfoil.dat from CST coefficients
    write_airfoil(design_vars)

    %Set up required EMWET files
    EMWET_write_init(design_vars, derived_vars, fixed_vars)
    EMWET_write_loads(design_vars, derived_vars)

    %Run EMWET using the generated files
    EMWET EMWET_iteration
    
    %Read total wing weight from the first line in the EMWET output
    fid = fopen("EMWET_iteration.weight", "r");
    line_1 = fgetl(fid);
    m_wing = str2double(line_1(23:end));
    fclose(fid);
    
    %Recalculate the maximum takeoff mass
    m_to = fixed_vars.m_fixed + derived_vars.m_f + m_wing;

    %Recalculate the zero fuel mass
    m_ZF = fixed_vars.m_fixed + m_wing;

end