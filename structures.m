function[] = structures(design_vars, derived_vars, fixed)
    
    %Set up required EMWET files
    EMWET_write_init(design_vars, derived_vars, fixed)
    EMWET_write_loads(design_vars, derived_vars, fixed)


end