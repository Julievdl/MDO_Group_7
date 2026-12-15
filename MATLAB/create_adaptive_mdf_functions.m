function [objective,nonlcon,get_stats] = ...
    create_adaptive_mdf_functions( ...
    box,d_initial,f_initial,CO2_initial, ...
    lb,ub,cache_file)

    % MDF functions with adaptive finite-difference gradients

    %% Create existing persistent MDF functions

    [objective_base,constraints_base, ...
        original_stats] = ...
        create_persistent_mdf_functions( ...
        box,d_initial,f_initial, ...
        CO2_initial,cache_file);

    %% Gradient cache

    z_gradient_last = [];

    gradJ_last = [];
    gradC_last = [];

    gradient_evaluations = 0;
    gradient_cache_hits = 0;

    backward_steps = 0;
    reduced_steps = 0;

    %% Return function handles

    objective = @objective_with_gradient;

    nonlcon = @constraints_with_gradient;

    get_stats = @return_stats;

    %% Objective function

    function [J,gradJ] = objective_with_gradient(z)

        z = z(:);

        J = objective_base(z);

        if nargout > 1

            [gradJ,~] = obtain_gradients(z);

        end

    end

    %% Constraint function

    function [c,ceq,gradC,gradCeq] = ...
            constraints_with_gradient(z)

        z = z(:);

        [c,ceq] = constraints_base(z);

        if nargout > 2

            [~,gradC] = obtain_gradients(z);

            gradCeq = [];

        end

    end

    %% Shared gradient calculation

    function [gradJ,gradC] = obtain_gradients(z)

        z = z(:);

        % Reuse gradients for identical design

        if ~isempty(z_gradient_last) && ...
                isequal(z,z_gradient_last)

            gradJ = gradJ_last;

            gradC = gradC_last;

            gradient_cache_hits = ...
                gradient_cache_hits + 1;

            return

        end

        %% Obtain base aircraft evaluation

        J0 = objective_base(z);

        [c0,~] = constraints_base(z);

        %% Verify successful physical evaluation

        C = load(cache_file,'Z');

        idx = find(all(C.Z == z,1),1);

        if isempty(idx)

            error('MDF:InvalidGradientBase', ...
                ['Cannot calculate gradients at ' ...
                 'an unsuccessful aircraft design.']);

        end

        %% Calculate adaptive gradients

        [gradJ,gradC,info] = ...
            adaptive_mdf_gradients( ...
            z,J0,c0, ...
            objective_base,constraints_base, ...
            lb,ub,cache_file);

        %% Verify gradient dimensions

        assert(isequal(size(gradJ), ...
                       [numel(z),1]))

        assert(isequal(size(gradC), ...
                       [numel(z),numel(c0)]))

        assert(all(isfinite(gradJ)))

        assert(all(isfinite(gradC(:))))

        %% Store successful gradients

        z_gradient_last = z;

        gradJ_last = gradJ;

        gradC_last = gradC;

        gradient_evaluations = ...
            gradient_evaluations + 1;

        backward_steps = backward_steps ...
            + sum(info.step < 0);

        initial_steps = 0.03*ones(numel(z),1);

        initial_steps(17) = 0.015;

        reduced_steps = reduced_steps ...
            + sum(abs(info.step) < initial_steps);

        %% Display gradient information

        fprintf('\n--- Adaptive gradients ---\n');

        fprintf('Gradient evaluation: %d\n', ...
                gradient_evaluations);

        fprintf('Maximum objective gradient: %.6f\n', ...
                norm(gradJ,inf));

        fprintf('Backward perturbations: %d\n', ...
                sum(info.step < 0));

        fprintf('Reduced perturbations: %d\n', ...
                sum(abs(info.step) < initial_steps));

    end

    %% Return statistics

    function stats = return_stats()

        stats = original_stats();

        stats.gradient_evaluations = ...
            gradient_evaluations;

        stats.gradient_cache_hits = ...
            gradient_cache_hits;

        stats.backward_steps = backward_steps;

        stats.reduced_steps = reduced_steps;

    end

end