function plot_optimisation_history(H,options)

    % Visualises the recorded fmincon optimisation history

    iteration = H.iteration;

    figure('Name','MDF Optimisation History', ...
           'Color','w');

    tiledlayout(3,2,'TileSpacing','compact', ...
                     'Padding','compact');

    %% 1. Normalised objective

    nexttile

    plot(iteration,H.objective,'-o', ...
         'LineWidth',1.5);

    hold on

    yline(1,'--k','Initial design');

    grid on

    xlabel('Optimisation iteration')
    ylabel('Normalised objective [-]')
    title('Objective convergence')

    %% 2. CO2 emissions

    nexttile

    plot(iteration,H.CO2/1000,'-o', ...
         'LineWidth',1.5);

    grid on

    xlabel('Optimisation iteration')
    ylabel('CO_2 emissions [tonnes]')
    title('CO_2 emissions')

    %% 3. Constraint violation

    nexttile

    semilogy(iteration, ...
             max(H.constraint_violation,1e-12), ...
             '-o','LineWidth',1.5);

    hold on

    yline(options.ConstraintTolerance, ...
          '--r','Tolerance');

    grid on

    xlabel('Optimisation iteration')
    ylabel('Maximum constraint violation')
    title('Constraint convergence')

    %% 4. First-order optimality

    nexttile

    semilogy(iteration, ...
             max(H.first_order_optimality,1e-12), ...
             '-o','LineWidth',1.5);

    hold on

    yline(options.OptimalityTolerance, ...
          '--r','Tolerance');

    grid on

    xlabel('Optimisation iteration')
    ylabel('First-order optimality')
    title('Optimality convergence')

    %% 5. Step size

    nexttile

    step = H.step_size;

    step(step <= 0) = NaN;

    semilogy(iteration,step,'-o', ...
             'LineWidth',1.5);

    hold on

    yline(options.StepTolerance, ...
          '--r','Tolerance');

    grid on

    xlabel('Optimisation iteration')
    ylabel('Step size')
    title('Optimisation step size')

    %% 6. Function evaluations

    nexttile

    plot(iteration,H.function_evaluations, ...
         '-o','LineWidth',1.5);

    grid on

    xlabel('Optimisation iteration')
    ylabel('Cumulative function evaluations')
    title('Computational effort')

    sgtitle('MDF optimisation convergence')

end