%EMWET_write_init()
[v, b, f] = test_params;

f.b_eng
v.s
b.C_D_wing

[b.rho_cruise, b.a_sound, b.V_MO_ref, b.q_MO, b.Re_MO, b.mu] = ISA_calculator(f.M_MO_ref, v.h_cruise, b, f);

%b = coupled_disciplines(v, b, f);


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
m_wing = str2double(line_1(23:end))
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

%% Test EMWET differences


% disp("loads")
% [b.C_L_nmax, b.y_clcm, b.c_l, b.c_m, b.c_clcm] = loads(v, b, f);
% disp("structures")
% [b.m_wing, b.m_TO, b.m_ZF] = structures(v, b, f);
% disp("Aerodynamics")
% [b.C_L_des, b.C_D_wing, b.D_AW, b.C_D_des, b.m_des] = aerodynamics(v, b, f);
% disp("Performance")
% [b.eta, b.c_T, b.m_f] = performance(v, b, f);
% %Calculate CO2 mass from fuel mass
% b.m_CO2 = 3.16 * b.m_f;

% y = [0.5179; 1.5536; 2.5893; 3.6250; 4.6607; 5.6964; 6.7321; 7.7679; 8.8036; 9.8393; 10.8750; 11.9107; 12.9464; 13.9821];
% 
% cl = [0.5663; 0.5804; 0.5918; 0.6013; 0.6092; 0.6157; 0.6209; 0.6244; 0.6259; 0.6245; 0.6182; 0.6029; 0.5674; 0.4728];
% 
% cm = [-0.1191; -0.1200; -0.1205; -0.1208; -0.1210; -0.1211; -0.1212; -0.1212; -0.1211; -0.1209; -0.1205; -0.1197; -0.1174; -0.1085];
% chord = [3.4250; 3.2750; 3.1250; 2.9750; 2.8250; 2.6750; 2.5250; 2.3750; 2.2250; 2.0750; 1.9250; 1.7750; 1.6250; 1.4750];
% 
% b.y_clcm = y;
% b.cl = cl;
% b.cm = cm;
% b.c_clcm = chord;
% v.s = 14.5;
% v.c_r = 3.5;
% b.c_t = 1.4;
% b.q_MO = (0.5 * 1.225 * 68^2);
% b.MAC = 2.2;
% 
% f.M_MO_ref = 0.2;
% v.h_cruise = 11000;

% EMWET_write_loads(v,b)
% EMWET EMWET_iteration
% 
% fid = fopen("EMWET_iteration.weight", "r");
% line_1 = fgetl(fid)
% line = str2double(line_1(23:end))