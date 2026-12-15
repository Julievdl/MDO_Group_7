function d = update_geometry(v, d, f)

    % Update wing geometry and fuel tank volume
    % based on the current design variables

    %% 1. Wing geometry

    % Check semispan
    if v.s <= f.b_k
        error('Semispan must be larger than kink position.');
    end

    % Full wingspan
    d.b = 2 * v.s;

    % Kink chord
    d.c_k = v.c_r - f.b_k * ...
        (tand(v.Lambda_LE) - tand(f.Lambda_TE_k));

    % Tip chord
    d.c_t = v.lambda_kt * d.c_k;

    % Check chord lengths
    chords = [v.c_r, d.c_k, d.c_t];

    if any(~isfinite(chords)) || any(chords <= 0)
        error('All wing chords must be positive and finite.');
    end

    %% 2. Wing area and mean aerodynamic chord

    % Full wing planform area
    d.S = (v.c_r + d.c_k) * f.b_k ...
        + (d.c_k + d.c_t) * (v.s - f.b_k);

    % Mean aerodynamic chord
    d.MAC = 2 / (3 * d.S) * ( ...
        f.b_k * (v.c_r^2 + v.c_r*d.c_k + d.c_k^2) ...
        + (v.s - f.b_k) * ...
        (d.c_k^2 + d.c_k*d.c_t + d.c_t^2));

    % Aspect ratio
    d.AR = d.b^2 / d.S;

    %% 3. Airfoil geometry

    % Check complete airfoil for intersecting surfaces
    x = linspace(0, 1, 1001)';

    [upper, lower] = D_airfoil2(v.A_u, v.A_l, x);

    thickness = upper(:,2) - lower(:,2);

    if any(~isfinite(thickness)) || ...
       any(thickness(2:end-1) <= 0)
        error('Invalid airfoil geometry.');
    end

    % Chordwise coordinates between front and rear spars
    xi = linspace(f.xi_f, f.xi_a, 301)';

    % Calculate current airfoil coordinates
    [upper, lower] = D_airfoil2(v.A_u, v.A_l, xi);

    % Dimensionless tank cross-sectional area
    d.I_tank = trapz(xi, upper(:,2) - lower(:,2));

    %% 4. Fuel tank geometry

    % Tank start and end positions
    y_start = f.b_tank_start;
    d.y_e = f.eta_tank_end * v.s;

    % Check tank boundaries
    if y_start < 0 || d.y_e > v.s || y_start >= d.y_e
        error('Invalid fuel tank boundaries.');
    end

    % Define spanwise stations
    y = [0, f.b_k, v.s];

    % Corresponding chord lengths
    c = [v.c_r, d.c_k, d.c_t];

    % Chord at tank endpoint
    d.c_e = interp1(y, c, d.y_e, 'linear');

    % Include kink if located inside the tank
    if y_start < f.b_k && d.y_e > f.b_k
        y_tank = [y_start, f.b_k, d.y_e];
    else
        y_tank = [y_start, d.y_e];
    end

    % Calculate chords at tank stations
    c_tank = interp1(y, c, y_tank, 'linear');

    %% 5. Fuel tank volume

    % Initialise tank volume
    V_half = 0;

    % Integrate each trapezoidal wing panel
    for i = 1:length(y_tank)-1

        dy = y_tank(i+1) - y_tank(i);

        c1 = c_tank(i);
        c2 = c_tank(i+1);

        V_half = V_half + d.I_tank * dy / 3 * ...
            (c1^2 + c1*c2 + c2^2);

    end

    % Total geometric tank volume for both wings
    d.V_tank = 2 * V_half;

    % Usable fuel tank volume
    d.V_usable = f.f_tank * d.V_tank;

end