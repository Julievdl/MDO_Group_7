function [c, ceq] = aircraft_constraints(d, f)

% Calculate normalised aircraft constraints
% All inequality constraints must satisfy c <= 0

%% 1. Maximum takeoff mass constraint

g_MTOW = d.m_TO / f.m_TO_ref - 1;

%% 2. Fuel tank capacity constraint

g_fuel = (d.V_fuel - d.V_usable) / ...
    (f.f_tank * f.V_tank_0);

%% 3. Wing loading constraint

g_WS = (d.m_TO / d.S) / ...
    (f.m_TO_ref / f.S_ref) - 1;

%% 4. Collect inequality constraints

c = [g_MTOW;
    g_fuel;
    g_WS];

%% 5. Equality constraints

ceq = [];

%% 6. Check constraint validity

if ~isreal(c) || any(~isfinite(c))

    error('Constraints:InvalidValue', ...
        'Invalid constraint function values.');

end

end