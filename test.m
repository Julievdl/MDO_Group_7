%EMWET_write_init()
[v, b, f] = test_params;

f.b_eng
v.s
b.C_D_wing

[b.rho_cruise, b.a_sound, b.V_MO_ref, b.q_MO, b.Re_MO, b.mu] = ISA_calculator(f.M_MO_ref, v.h_cruise, b, f);

b = coupled_disciplines(v, b, f);

%% D_Airfoil2 test
%withcomb CST 
fprintf("\nCST \n")
Au = [0.2332,    0.0838,    0.2591,    0.1074,    0.2607,    0.4068];


Al = [-0.2262,   -0.1573,   -0.0604,   -0.4488,    0.0456,    0.3664];

v.A_l = Al;
v.A_u = Au;

write_airfoil(v)

EMWET EMWET_iteration

%Read total wing weight from the first line in the EMWET output
fid = fopen("EMWET_iteration.weight", "r");
line_1 = fgetl(fid);
m_wing = str2double(line_1(23:end));
fclose(fid);


%actual airfoil
fprintf("\ndat \n")
fid = fopen('withcomb135.dat','r');
coor = fscanf(fid,'%g %g', [2, inf]);
fclose(fid);

copyfile('withcomb135.dat','airfoil.dat')

EMWET EMWET_iteration

%Read total wing weight from the first line in the EMWET output
fid = fopen("EMWET_iteration.weight", "r");
line_1 = fgetl(fid);
m_wing2 = str2double(line_1(23:end))
fclose(fid);

fprintf("\nWeight CST: %g, weight actual: %g\n", m_wing, m_wing2)
R = m_wing/m_wing2 * 100;
Rmin = (m_wing - m_wing2)/m_wing2 * 100;
fprintf("\nThe ratio is: %g \%, and the difference is: %g \%\n", R, Rmin)
