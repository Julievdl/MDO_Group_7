function [d, info] = converge_mda(v, d, f)

    % Multidisciplinary Analysis (MDA)
    % Gauss-Seidel iterative coupling of the four disciplines

    %% 1. Initialise convergence parameters

    info.converged = false;

    % Check convergence settings
    validateattributes(f.K_max, {'numeric'}, ...
        {'scalar','integer','positive','finite'});

    validateattributes(f.eps_MDA, {'numeric'}, ...
        {'scalar','positive','finite'});

    % Preallocate convergence history
    info.residual_history = NaN(f.K_max, 1);
    info.mass_history = NaN(f.K_max, 3);

    % Check reference calibration
    reference = [f.m_fixed, f.q_cruise_ref, f.D_AW_ref];

    if any(~isfinite(reference)) || any(reference <= 0)
        error('MDA:InvalidReference', ...
            'Reference calibration is incomplete.');
    end

    % Check initial mass guesses
    initial_mass = [d.m_f, d.m_wing];

    if any(~isfinite(initial_mass)) || any(initial_mass <= 0)
        error('MDA:InvalidInitialMass', ...
            'Invalid initial mass guesses.');
    end

    % Ensure initial mass consistency
    d.m_ZF = f.m_fixed + d.m_wing;
    d.m_TO = d.m_ZF + d.m_f;

    %% 2. MDA convergence loop

    for k = 1:f.K_max

        % Store masses before the current iteration
        old_mass = [d.m_TO; d.m_f; d.m_wing];

        % Run one Gauss-Seidel discipline sweep
        d = coupled_disciplines(v, d, f);

        % Update takeoff mass with the latest fuel mass
        d.m_ZF = f.m_fixed + d.m_wing;
        d.m_TO = d.m_ZF + d.m_f;

        % Store updated masses
        new_mass = [d.m_TO; d.m_f; d.m_wing];

        % Check validity of calculated masses
        if ~isreal(new_mass) || any(~isfinite(new_mass)) ...
                || any(new_mass <= 0)

            error('MDA:InvalidMass', ...
                'Invalid masses at iteration %d.', k);

        end

        % Check aerodynamic outputs
        aero = [d.C_L_des, d.C_D_des, d.C_D_wing];

        if ~isreal(aero) || any(~isfinite(aero)) ...
                || any(aero <= 0)

            error('MDA:InvalidAerodynamics', ...
                'Invalid aerodynamic outputs at iteration %d.', k);

        end

        %% 3. Calculate convergence residual

        scale = max(abs(old_mass), abs(new_mass));
        scale = max(scale, 1);

        residual = max(abs(new_mass - old_mass) ./ scale);

        % Store convergence history
        info.residual_history(k) = residual;
        info.mass_history(k,:) = new_mass';

        % Display current iteration
        fprintf(['MDA iteration %d | Residual: %.3e | ' ...
                 'MTOW: %.2f kg | Fuel: %.2f kg | ' ...
                 'Wing: %.2f kg\n'], ...
                 k, residual, d.m_TO, d.m_f, d.m_wing);

        %% 4. Check convergence

        if residual <= f.eps_MDA

            info.converged = true;
            break

        end

        %% Under-relaxation near convergence

        if residual < 1e-4 && k < f.K_max

            % Relaxation factor
            omega = f.omega_MDA;

            % Relax fuel mass
            d.m_f = old_mass(2) + omega * ...
                (new_mass(2) - old_mass(2));

            % Relax structural wing mass
            d.m_wing = old_mass(3) + omega * ...
                (new_mass(3) - old_mass(3));

            % Ensure mass consistency
            d.m_ZF = f.m_fixed + d.m_wing;
            d.m_TO = d.m_ZF + d.m_f;

            % Store the relaxed masses used for the next iteration
            info.mass_history(k,:) = ...
                [d.m_TO, d.m_f, d.m_wing];

        end

    end

    %% 5. Store final convergence information

    info.iterations = k;
    info.residual = residual;

    info.residual_history = info.residual_history(1:k);
    info.mass_history = info.mass_history(1:k,:);

   if ~info.converged

       error('MDA:NoConvergence', ...
           'MDA did not converge within %d iterations.', ...
           f.K_max);

   end

    %% 6. Calculate final performance quantities

    % CO2 emissions
    d.m_CO2 = 3.16 * d.m_f;

    % Required fuel volume
    d.V_fuel = d.m_f / f.rho_f;

    % Aircraft lift-to-drag ratio
    d.E_LD = d.C_L_des / d.C_D_des;

    % Wing loading [N/m^2]
    d.W_S = d.m_TO * f.g_0 / d.S;

    d.phi = d.m_f / d.m_TO;

    if info.converged
    fprintf('MDA converged after %d iterations.\n', k);
    end

end