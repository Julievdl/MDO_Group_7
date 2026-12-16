function [d, f] = calibrate_reference(v, d, f, m_fuel_ref)

% Reference aircraft calibration
% Performed once before optimisation

%% 1. Initialise reference masses

d.m_TO = f.m_TO_ref;
d.m_f = m_fuel_ref;
d.m_ZF = d.m_TO - d.m_f;

if ~isfinite(d.m_f) || d.m_f <= 0 || d.m_ZF <= 0
    error('Invalid reference loading condition.');
end

%% 2. Calculate reference sizing loads

[d.C_L_nmax, d.y_clcm, ...
    d.c_l, d.c_m, d.c_clcm] = ...
    loads(v, d, f);

%% 3. Calculate reference structural wing mass

f.m_wing_ref = calculate_wing_mass(v, d, f);

d.m_wing = f.m_wing_ref;

%% 4. Calculate fixed aircraft mass

f.m_fixed = f.m_TO_ref - m_fuel_ref ...
    - f.m_wing_ref;

if ~isfinite(f.m_fixed) || f.m_fixed <= 0
    error('Invalid fixed aircraft mass.');
end

%% 5. Calculate reference mid-cruise mass

d.m_des = sqrt(d.m_TO * (d.m_TO - d.m_f));

%% 6. Run viscous Q3D analysis

Res_ref = validated_cruise(v, d, f);

%% 7. Store reference aerodynamic coefficients

f.C_L_ref = Res_ref.CLwing;
f.C_D_wing_ref = Res_ref.CDwing;

if ~isfinite(f.C_L_ref) || f.C_L_ref <= 0 || ...
        ~isfinite(f.C_D_wing_ref) || f.C_D_wing_ref <= 0

    error('Invalid reference aerodynamic coefficients.');

end

%% 8. Calculate aircraft-less-wing drag coefficient

f.C_D_AW = f.C_L_ref / f.E_ref ...
    - f.C_D_wing_ref;

if ~isfinite(f.C_D_AW) || f.C_D_AW <= 0
    error('Invalid aircraft-less-wing drag coefficient.');
end

%% 9. Calculate aircraft-less-wing drag force

f.D_AW_ref = f.q_cruise_ref * d.S * f.C_D_AW;

%% 10. Display reference calibration results

fprintf('\n--- Reference calibration ---\n');

fprintf('Reference takeoff mass: %.2f kg\n', d.m_TO);
fprintf('Reference fuel mass: %.2f kg\n', d.m_f);
fprintf('Reference zero-fuel mass: %.2f kg\n', d.m_ZF);
fprintf('Reference wing mass: %.2f kg\n', f.m_wing_ref);
fprintf('Fixed aircraft mass: %.2f kg\n', f.m_fixed);
fprintf('Reference CL: %.6f\n', f.C_L_ref);
fprintf('Reference wing CD: %.6f\n', f.C_D_wing_ref);
fprintf('Aircraft-less-wing CD: %.6f\n', f.C_D_AW);
fprintf('Aircraft-less-wing drag: %.2f N\n', f.D_AW_ref);

end
