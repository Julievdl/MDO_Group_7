function [gradJ,gradC,info] = ...
    adaptive_mdf_gradients( ...
    z,J0,c0,objective,nonlcon,lb,ub,cache_file)

    % Adaptive finite differences for MDF optimisation

    z = z(:);
    lb = lb(:);
    ub = ub(:);
    c0 = c0(:);

    n = numel(z);

    %% Initial finite-difference step sizes

    h_initial = 0.03 * ones(n,1);

    % Smaller step for cruise Mach
    h_initial(17) = 0.015;

    %% Maximum number of step-size levels

    max_levels = 3;

    %% Allocate gradient arrays

    gradJ = NaN(n,1);

    % Each constraint gradient occupies one column
    gradC = NaN(n,numel(c0));

    %% Diagnostic information

    info.step = NaN(n,1);

    info.direction = strings(n,1);

    info.attempts = zeros(n,1);

    info.success = false(n,1);

    %% Validate base evaluation

    C = load(cache_file,'Z','J_cache','C_cache');

    idx = find(all(C.Z == z,1),1);

    if isempty(idx)

        error('MDF:InvalidGradientBase', ...
            'Base design has no successful evaluation.');

    end

    assert(abs(C.J_cache(idx)-J0) < 1e-10)

    assert(max(abs(C.C_cache(:,idx)-c0)) < 1e-10)

    %% Loop through design variables

    % Check the historically sensitive Mach direction first. No change to gradient order in outputs.
    for i = [17,1:16,18:n]

        fprintf('\nGradient variable %d of %d\n',i,n);

        found = false;

        for level = 1:max_levels

            h = h_initial(i)/2^(level-1);

            %% Forward and backward directions

            for direction = [1,-1]

                signed_step = direction*h;

                z_test = z;

                z_test(i) = z(i)+signed_step;

                %% Respect optimisation bounds

                if z_test(i) < lb(i) || ...
                   z_test(i) > ub(i)

                    continue

                end

                info.attempts(i) = ...
                    info.attempts(i)+1;

                %% Evaluate perturbed design

                try
                    J_test = objective(z_test);
                    [c_test,~] = nonlcon(z_test);
                catch ME
                    if ~ismember(string(ME.identifier),["Q3D:InvalidAerodynamics","MDA:NoConvergence"])
                        rethrow(ME)
                    end
                    fprintf('Rejected step %.6g, %s\n',signed_step,ME.message);
                    continue
                end

                %% Check successful aircraft evaluation

                C = load(cache_file,'Z');

                idx_test = find( ...
                    all(C.Z == z_test,1),1);

                if isempty(idx_test)

                    fprintf(['Unsuccessful perturbation. ' ...
                             'Trying alternative.\n']);

                    continue

                end

                %% Calculate objective gradient

                gradJ(i) = ...
                    (J_test-J0)/signed_step;

                %% Calculate constraint gradients

                gradC(i,:) = ...
                    ((c_test(:)-c0)/signed_step)';

                %% Store diagnostic information

                info.step(i) = signed_step;

                info.success(i) = true;

                if direction == 1

                    info.direction(i) = "Forward";

                else

                    info.direction(i) = "Backward";

                end

                fprintf('Selected step: %.6f\n', ...
                        signed_step);

                fprintf('Objective gradient: %.8f\n', ...
                        gradJ(i));

                found = true;

                break

            end

            if found
                break
            end

        end

        %% Never fabricate an unavailable gradient

        if ~found

            error('MDF:GradientUnavailable', ...
                ['No successful perturbation ' ...
                 'for variable %d.'],i);

        end

    end

    %% Final validation

    assert(all(isfinite(gradJ)))

    assert(all(isfinite(gradC(:))))

    assert(all(info.success))

end

