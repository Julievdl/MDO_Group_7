# MDO_Group_7


### Inputs
---
**input_parameters.m**

Contains the input values for the optimization. <br>
Has three structs: 
design variables, derived variables and fixed variables

**Inputs:** nothing, everything is inside the function <br>
**Ouputs:** the three structs<br>

**Called as:** design_vars, derived_vars, fixed_vars = input_parameters()

---
### Disciplines
---
**coupled_disciplines.m**

Couples all the disciplines together. 

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** updated derived variables struct<br>

**Called as:** var_name = coupled_disciplines(design_vars, derived_vars, fixed_vars)

---
**loads.m**

Runs the loads discipline using Q3D at critical conditions

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** C_L_nmax, y_clcm, c_l, c_m, c_clcm<br>

---
**structures.m**

Runs the loads discipline using EMWET at critical conditions

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** m_wing, m_TO, m_ZF<br>

---
**aerodynamics.m**

Runs the loads discipline using Q3D at cruise conditions

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** C_L_des, C_D_wing, D_AW, C_D_des, m_des<br>

---
**performance.m**

Runs the performance discipline

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** eta, c_T, m_f<br>

---
### Q3D 
---
**Q3D_runner.m**

Runs the Q3D_solver.p

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** Q3D results struct Res<br>

---
**Q3D_solver.p**

Black box software

---
### EMWET
---
**EMWET_write_init.m**

Writes the .init file for EMWET calculations

**Inputs:** design variables struct, derived variables struct, fixed variables struct <br>
**Ouputs:** Nothing directly but writes the EMWET_iteration.init file<br>

---
**EMWET_write_loads.m**

Writes the .load file for EMWET calculations by converting the dimensionless coefficients along the wing into forces.

**Inputs:** design variables struct, derived variables struct <br>
**Ouputs:** Nothing directly but writes the EMWET_iteration.load file<br>

---
### Helper functions
---
**ISA_calculator.m**

Calculates atmospheric properties at speed and altitude

**Inputs:** M, h, derived variables struct, fixed variables struct<br>
**Ouputs:** rho, a, V, q, Re, mu<br>

---
**write_airfoil.m**

Saves the airfoil x y coordinates from CST to a file for EMWET

---
**D_airfoil2.m**

Converts the airfoil CST coefficients into x y coordinates<br>
Taken from the CST tutorial

---
### Other folders
---
**matlab-jsystem-master**

Required for running the tools.

---
**Storage**

Required for running the tools.

---
**Test files**

Contains files for testing the discipline coupling using a test set of parameters.

---
**Documents**

Contains the assignment pdf files aand user manuals

---
**MDF tutorial**

Contains files with the solution from the MDF tutorial

---
