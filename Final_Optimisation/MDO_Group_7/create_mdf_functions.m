function [objective, nonlcon, get_stats] = ...
    create_mdf_functions(box, d_initial, ...
                         f_initial, CO2_initial)

    % Create objective and constraint functions
    % sharing the same cached MDA evaluation

    %% Initialise cache

    z_last = [];

    f_last = [];

    c_last = [];

    ceq_last = [];

    %% Initialise computational statistics

    n_MDA = 0;

    n_cache_hits = 0;

    n_MDA_iterations = 0;

    %% Create function handles

    objective = @objective_function;

    nonlcon = @constraint_function;

    get_stats = @evaluation_statistics;

    %% Shared aircraft evaluation

    function evaluate_cached(z)

        % Ensure column vector
        z = z(:);

        % Check whether design has already been evaluated
        if isequal(z, z_last)

            n_cache_hits = n_cache_hits + 1;

            return

        end

        % Run complete aircraft evaluation
        [f_current, d_current, info_current] = ...
            aircraft_objective(z, box, ...
            d_initial, f_initial, CO2_initial);

        % Calculate nonlinear constraints
        [c_current, ceq_current] = ...
            aircraft_constraints(d_current, f_initial);

        % Verify successful evaluation
        if ~info_current.converged

            error('MDF:NoConvergence', ...
                'MDA did not converge.');

        end

        % Store successfully evaluated design
        z_last = z;

        f_last = f_current;

        c_last = c_current;

        ceq_last = ceq_current;

        % Update computational statistics
        n_MDA = n_MDA + 1;

        n_MDA_iterations = n_MDA_iterations ...
                         + info_current.iterations;

    end

    %% Objective function

    function f_hat = objective_function(z)

        evaluate_cached(z);

        f_hat = f_last;

    end

    %% Nonlinear constraint function

    function [c, ceq] = constraint_function(z)

        evaluate_cached(z);

        c = c_last;

        ceq = ceq_last;

    end

    %% Evaluation statistics

    function stats = evaluation_statistics()

        stats.MDA_evaluations = n_MDA;

        stats.cache_hits = n_cache_hits;

        stats.total_MDA_iterations = n_MDA_iterations;

    end

end