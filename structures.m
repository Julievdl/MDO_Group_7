function[] = structures(design_vars, derived_vars, fixed)
    
    %Set up required EMWET files
    EMWET_write_init(design_vars, derived_vars, fixed)
    EMWET_write_loads(design_vars, derived_vars)

    %Run EMWET using the generated files
    EMWET EMWET_iteration
    
    %Read total wing weight from the first line in the EMWET output
    fid = fopen("EMWET_iteration.weight", "r");
    line_1 = fgetl(fid);
    derived_vars.m_wing = str2double(line_1(23:end));
    fclose(fid);
    
    %Recalculate the maximum takeoff mass
    derived_vars.m_to = fixed.m_fixed + derived_vars.m_f + derived_vars.m_wing;

    %Recalculate the zero fuel mass
    derived_vars.m_ZF = fixed.m_fixed + derived_vars.m_wing;

end