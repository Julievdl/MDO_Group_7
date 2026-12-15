clear
clc
close all

format long g

%% 1. Load original aircraft and adaptive test

B = load('baseline_verified.mat');

A = load('adaptive_fmincon_results.mat');

fprintf('\n====================================\n');
fprintf('       FULL MDF OPTIMISATION\n');
fprintf('====================================\n');

%% 2. Restore complete design space

[z_baseline,lb,ub,box] = ...
    design_space(B.v_initial,B.f_initial);

n_vars = numel(z_baseline);

%% 3. Select optimisation starting point

z0 = A.z_test(:);

[v_start,x_start] = decode_design(z0,box);

%% 4. Verify design bounds

assert(n_vars == 18)

assert(all(isfinite(z0)))

assert(all(z0 >= lb(:)))

assert(all(z0 <= ub(:)))

assert(abs(box.hi(17)-B.f_initial.M_MO_ref) < 1e-10)

%% 5. Create adaptive MDF functions

cache_file = 'MDF_evaluation_cache_v2.mat';

[objective,nonlcon,get_stats] = ...
    create_adaptive_mdf_functions( ...
    box,B.d_initial,B.f_initial, ...
    B.CO2_initial,lb,ub,cache_file);

%% 6. Create full optimisation options

options = create_full_optimisation_options(n_vars);

assert(options.SpecifyObjectiveGradient)

assert(options.SpecifyConstraintGradient)

assert(~options.UseParallel)

%% 7. Create optimisation logger

history_file = 'full_optimisation_history.mat';

[outputFcn,get_history] = ...
    create_optimisation_logger( ...
    B.CO2_initial,history_file);

options.OutputFcn = outputFcn;

%% 8. Verify initial aircraft evaluation

J0 = objective(z0);

[c0,ceq0] = nonlcon(z0);

assert(isempty(ceq0))

assert(abs(J0-A.fval) < 1e-8)

assert(max(abs(c0(:)-A.c_test(:))) < 1e-8)

initial_stats = get_stats();

%% 9. Display settings

fprintf('\n--- Original baseline ---\n');

fprintf('Initial CO2: %.2f kg\n',B.CO2_initial);

fprintf('Initial MTOW: %.2f kg\n', ...
        B.d_initial.m_TO);

fprintf('\n--- Starting aircraft ---\n');

fprintf('Starting objective: %.8f\n',J0);

fprintf('Starting CO2 reduction: %.4f %%\n', ...
        100*(1-J0));

fprintf('Starting constraint violation: %.8f\n', ...
        max([0;c0(:)]));

fprintf('Starting Mach: %.6f\n', ...
        v_start.M_cruise);

fprintf('Starting altitude: %.2f m\n', ...
        v_start.h_cruise);

fprintf('\n--- Optimisation settings ---\n');

fprintf('Design variables: %d\n',n_vars);

fprintf('Maximum Mach: %.4f\n',box.hi(17));

fprintf('Maximum iterations: %d\n', ...
        options.MaxIterations);

fprintf('Maximum function evaluations: %d\n', ...
        options.MaxFunctionEvaluations);

fprintf('Cached designs: %d\n', ...
        initial_stats.total_saved_designs);

%% 10. Run full optimisation

fprintf('\n--- Starting full optimisation ---\n');

timer_full = tic;

try

    [z_opt,fval,exitflag,output, ...
        lambda,grad,hessian] = ...
        fmincon(objective, ...
                z0, ...
                [],[], ...
                [],[], ...
                lb,ub, ...
                nonlcon, ...
                options);

catch ME

    H = get_history();

    stats = get_stats();

    elapsed_time = toc(timer_full);

    error_message = ME.message;

    error_identifier = ME.identifier;

    save('full_optimisation_interrupted.mat', ...
         'H','stats','elapsed_time', ...
         'error_message','error_identifier', ...
         'z0','lb','ub','box');

    fprintf('\nOptimisation interrupted.\n');

    fprintf('Elapsed time: %.2f hours\n', ...
            elapsed_time/3600);

    fprintf('Intermediate results saved.\n');

    rethrow(ME)

end

%% 11. Retrieve results

elapsed_time = toc(timer_full);

H = get_history();

stats = get_stats();

%% Save raw solver output before postprocessing

save('full_optimisation_raw.mat', ...
     'z_opt','fval','exitflag','output', ...
     'lambda','grad','hessian', ...
     'H','stats','elapsed_time', ...
     'z0','lb','ub','box');

%% 12. Decode returned design

[v_opt,x_opt] = decode_design(z_opt,box);

[c_opt,ceq_opt] = nonlcon(z_opt);

%% 13. Verify successful aircraft evaluation

C = load(cache_file,'Z','J_cache','C_cache');

idx_opt = find(all(C.Z == z_opt(:),1),1);

assert(~isempty(idx_opt), ...
    'Returned aircraft has no successful MDA evaluation.')

assert(abs(C.J_cache(idx_opt)-fval) < 1e-10)

assert(max(abs(C.C_cache(:,idx_opt) ...
    - c_opt(:))) < 1e-10)

%% 14. Determine feasibility

feasible = ...
    all(c_opt <= options.ConstraintTolerance) ...
    && isempty(ceq_opt) ...
    && all(z_opt(:) >= lb(:)-1e-10) ...
    && all(z_opt(:) <= ub(:)+1e-10);

stats = get_stats();

%% 15. Save final optimisation results

CO2_initial = B.CO2_initial;

CO2_opt = fval*CO2_initial;

save('full_optimisation_results.mat', ...
     'z_opt','x_opt','v_opt', ...
     'fval','exitflag','output', ...
     'lambda','grad','hessian', ...
     'H','stats','elapsed_time', ...
     'z0','z_baseline','lb','ub','box', ...
     'CO2_initial','CO2_opt', ...
     'J0','c0','c_opt','ceq_opt', ...
     'feasible');

%% 16. Display optimisation results

fprintf('\n====================================\n');
fprintf('     FULL OPTIMISATION RESULTS\n');
fprintf('====================================\n');

fprintf('Exit flag: %d\n',exitflag);

fprintf('Iterations: %d\n',output.iterations);

fprintf('Function evaluations: %d\n', ...
        output.funcCount);

fprintf('Normalised objective: %.8f\n',fval);

fprintf('Original CO2: %.2f kg\n',CO2_initial);

fprintf('Returned CO2: %.2f kg\n',CO2_opt);

fprintf('CO2 reduction: %.4f %%\n', ...
        100*(1-fval));

fprintf('Maximum constraint violation: %.8e\n', ...
        max([0;c_opt(:)]));

fprintf('First-order optimality: %.8e\n', ...
        output.firstorderopt);

fprintf('Elapsed time: %.2f hours\n', ...
        elapsed_time/3600);

fprintf('Aircraft feasible: %d\n',feasible);

%% 17. Constraint comparison

Constraint = [
    "MTOW"
    "Fuel capacity"
    "Wing loading"
];

Constraint_results = table( ...
    Constraint, ...
    c0(:), ...
    c_opt(:), ...
    100*max(c_opt(:),0), ...
    c_opt(:) <= options.ConstraintTolerance, ...
    'VariableNames', ...
    {'Constraint','Starting','Returned', ...
     'Violation_percentage','Satisfied'});

disp(Constraint_results)

%% 18. Design variable comparison

Variable = [
    "Upper CST A0"
    "Upper CST A1"
    "Upper CST A2"
    "Upper CST A3"
    "Upper CST A4"
    "Upper CST A5"
    "Lower CST A0"
    "Lower CST A1"
    "Lower CST A2"
    "Lower CST A3"
    "Lower CST A4"
    "Lower CST A5"
    "Root chord"
    "Taper ratio"
    "Semispan"
    "LE sweep"
    "Cruise Mach"
    "Cruise altitude"
];

Design_results = table( ...
    Variable, ...
    box.x0(:), ...
    x_start(:), ...
    x_opt(:), ...
    z_baseline(:), ...
    z0(:), ...
    z_opt(:), ...
    'VariableNames', ...
    {'Variable','Original','Starting', ...
     'Returned','OriginalNorm', ...
     'StartingNorm','ReturnedNorm'});

disp(Design_results)

%% 19. Computational statistics

disp('--- MDF statistics ---')

disp(stats)

disp('--- Termination message ---')

disp(output.message)

%% 20. Generate convergence plots

plot_optimisation_history(H,options);

savefig(gcf,'full_optimisation_convergence.fig');

exportgraphics(gcf, ...
    'full_optimisation_convergence.png', ...
    'Resolution',300);

%% 21. Save tables

writetable(Design_results, ...
    'full_design_results.xlsx');

writetable(Constraint_results, ...
    'full_constraint_results.xlsx');

fprintf('\nFull optimisation run completed.\n');