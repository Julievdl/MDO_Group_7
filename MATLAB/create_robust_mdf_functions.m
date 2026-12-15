function [objective, nonlcon, get_stats] = ...
    create_robust_mdf_functions( ...
    box,d_initial,f_initial,CO2_initial)

    % Robust MDF functions for diagnostic optimisation

    %% Original cached MDF functions

    [objective_original, constraints_original, ...
        original_stats] = create_mdf_functions( ...
        box,d_initial,f_initial,CO2_initial);

    %% Penalty settings

    objective_penalty = 5;

    constraint_penalty = [1;1;1];

    %% Failure storage

    failed_designs = zeros(numel(box.lo),0);

    failure_log = struct( ...
        'z',{}, ...
        'identifier',{}, ...
        'message',{}, ...
        'timestamp',{});

    penalty_hits = 0;

    %% Return function handles

    objective = @robust_objective;

    nonlcon = @robust_constraints;

    get_stats = @return_stats;

    %% Robust objective

    function J = robust_objective(z)

        validate_design(z);

        if has_failed(z)

            J = objective_penalty;

            penalty_hits = penalty_hits + 1;

            return

        end

        try

            J = objective_original(z);

            if ~isscalar(J) || ~isreal(J) || ...
                    ~isfinite(J) || J <= 0

                error('MDF:InvalidObjective', ...
                    'Invalid objective function value.');

            end

        catch ME

            if is_recoverable(ME)

                record_failure(z,ME);

                J = objective_penalty;

            else

                rethrow(ME)

            end

        end

    end

    %% Robust constraints

    function [c,ceq] = robust_constraints(z)

        validate_design(z);

        if has_failed(z)

            c = constraint_penalty;

            ceq = [];

            penalty_hits = penalty_hits + 1;

            return

        end

        try

            [c,ceq] = constraints_original(z);

            if numel(c) ~= 3 || ~isreal(c) || ...
                    any(~isfinite(c(:)))

                error('MDF:InvalidConstraints', ...
                    'Invalid inequality constraints.');

            end

            if ~isempty(ceq)

                error('MDF:UnexpectedEquality', ...
                    'Unexpected equality constraints.');

            end

            c = c(:);

        catch ME

            if is_recoverable(ME)

                record_failure(z,ME);

                c = constraint_penalty;

                ceq = [];

            else

                rethrow(ME)

            end

        end

    end

   %% Identify recoverable failures

function recoverable = is_recoverable(ME)

    recoverable_errors = { ...
        'Q3D:InvalidAerodynamics', ...
        'MDA:NoConvergence'};

    recoverable = any(strcmp( ...
        ME.identifier,recoverable_errors));

end

    %% Check previously failed designs

    function failed = has_failed(z)

        failed = any(all( ...
            failed_designs == z(:),1));

    end

    %% Record failed designs

    function record_failure(z,ME)

        failed_designs(:,end+1) = z(:);

        k = numel(failure_log) + 1;

        failure_log(k).z = z(:);

        failure_log(k).identifier = ME.identifier;

        failure_log(k).message = ME.message;

        failure_log(k).timestamp = datetime('now');

        save('diagnostic_Q3D_failures.mat', ...
             'failure_log','failed_designs');

        fprintf('\n--- MDF evaluation unsuccessful ---\n');

        fprintf('Error identifier: %s\n',ME.identifier);

        fprintf('Failure number: %d\n',k);

        fprintf('Reason: %s\n',ME.message);

        fprintf('Penalty applied.\n');

        fprintf('Optimisation continues.\n\n');

    end

    %% Validate design variables

    function validate_design(z)

        if ~isreal(z) || any(~isfinite(z(:)))

            error('MDF:InvalidDesign', ...
                'Design contains invalid values.');

        end

        if numel(z) ~= numel(box.lo)

            error('MDF:InvalidDimension', ...
                'Incorrect number of design variables.');

        end

        if any(z(:) < -1e-10) || ...
           any(z(:) > 1+1e-10)

            error('MDF:OutsideBounds', ...
                'Design outside normalised bounds.');

        end

    end

    %% Return computational statistics

    function stats = return_stats()

        stats = original_stats();

        stats.Q3D_failures = numel(failure_log);

        stats.penalty_cache_hits = penalty_hits;

    end

end