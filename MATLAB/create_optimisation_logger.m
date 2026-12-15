function [outputFcn, get_history] = ...
    create_optimisation_logger(CO2_initial,history_file)

    if nargin < 2
        history_file = 'optimisation_history.mat';
    end

    % Creates an optimisation history logger for fmincon

    history.iteration = [];
    history.objective = [];
    history.CO2 = [];
    history.constraint_violation = [];
    history.first_order_optimality = [];
    history.step_size = [];
    history.function_evaluations = [];
    history.elapsed_time = [];
    history.z = [];

    start_time = tic;

    outputFcn = @record_iteration;
    get_history = @return_history;

    function stop = record_iteration(z,optimValues,state)

        stop = false;

        switch state

            case {'init','iter'}

                % Avoid duplicate iteration records
                if ~isempty(history.iteration) && ...
                   history.iteration(end) == optimValues.iteration
                    return
                end

                % Iteration number
                history.iteration(end+1,1) = ...
                    optimValues.iteration;

                % Normalised objective
                history.objective(end+1,1) = ...
                    optimValues.fval;

                % Physical CO2 emissions
                history.CO2(end+1,1) = ...
                    optimValues.fval * CO2_initial;

                % Maximum constraint violation
                history.constraint_violation(end+1,1) = ...
                    optimValues.constrviolation;

                % First-order optimality
                if isfield(optimValues,'firstorderopt') && ...
                ~isempty(optimValues.firstorderopt)

                    history.first_order_optimality(end+1,1) = ...
                        optimValues.firstorderopt;

                else

                    history.first_order_optimality(end+1,1) = NaN;

                end

                % Optimisation step size
                if isfield(optimValues,'stepsize') && ...
                 ~isempty(optimValues.stepsize)
                    history.step_size(end+1,1) = ...
                        optimValues.stepsize;

                else

                    history.step_size(end+1,1) = NaN;

                end

                % Number of function evaluations
                history.function_evaluations(end+1,1) = ...
                    optimValues.funccount;

                % Elapsed time
                history.elapsed_time(end+1,1) = ...
                    toc(start_time);

                % Normalised design vector
                history.z(end+1,:) = z(:)';

                % Save intermediate optimisation history
                save(history_file,'history');

                fprintf('\n--- Optimisation progress ---\n');

                fprintf('Iteration: %d\n', ...
                        optimValues.iteration);

                fprintf('Normalised objective: %.8f\n', ...
                        optimValues.fval);

                fprintf('CO2 emissions: %.2f kg\n', ...
                        optimValues.fval * CO2_initial);

                fprintf('Constraint violation: %.6e\n', ...
                        optimValues.constrviolation);

                fprintf('Elapsed time: %.2f min\n', ...
                        toc(start_time)/60);

            case 'done'

                save(history_file,'history');

                fprintf('\nOptimisation history saved.\n');

        end

    end

    function H = return_history()

        H = history;

    end

end