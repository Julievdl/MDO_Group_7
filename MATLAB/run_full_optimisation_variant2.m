% Run from a separate local project copy with Q3D and EMWET installed.
% Variant 2 changes the starting design only. Run the entire script.
clear
clc
close all
format long g

%% Reference, alternative starting point and full bounds
assert(isfile('baseline_verified.mat') && isfile('full_optimisation_start.mat'), ...
    'Open the project folder containing both input MAT files first.')
B = load('baseline_verified.mat');
A = load('full_optimisation_start.mat','z_start','J_start','c_start');
[z_baseline,lb,ub,box] = design_space(B.v_initial,B.f_initial);
n_vars = numel(z_baseline);
z0 = A.z_start(:);
assert(n_vars == 18 && numel(z0) == n_vars && all(isfinite(z0)))
assert(all(z0 >= lb(:)) && all(z0 <= ub(:)))
assert(abs(box.hi(17)-B.f_initial.M_MO_ref) < 1e-10)
assert(isscalar(A.J_start) && numel(A.c_start) == 3)
[v_start,x_start] = decode_design(z0,box);

%% Separate local cache and a fresh output folder for each run
cache_file = 'MDF_evaluation_cache_variant2.mat';
outdir = fullfile(pwd,['variant2_' datestr(now,'yyyymmdd_HHMMSS')]);
assert(~isfolder(outdir),'Output folder already exists.')
mkdir(outdir);
outfile = @(name) fullfile(outdir,['variant2_' name]);
history_file = outfile('history.mat');
fprintf('\nFULL MDF OPTIMISATION - VARIANT 2\nResults in %s\n',outdir);

[objective,nonlcon,get_stats] = create_adaptive_mdf_functions( ...
    box,B.d_initial,B.f_initial,B.CO2_initial,lb,ub,cache_file);
options = create_full_optimisation_options(n_vars);
assert(options.SpecifyObjectiveGradient && options.SpecifyConstraintGradient)
assert(~options.UseParallel)
[outputFcn,get_history] = create_optimisation_logger(B.CO2_initial,history_file);
options.OutputFcn = outputFcn;
CO2_initial = B.CO2_initial;

%% Validate before starting SQP
timer_full = tic;
phase = 'Starting design verification';
try
    J0 = objective(z0);
    [c0,ceq0] = nonlcon(z0);
    assert(isempty(ceq0) && numel(c0)==3)
    fprintf('Starting objective %.10f (saved %.10f)\n',J0,A.J_start);
    fprintf('Maximum constraint difference %.3e\n',max(abs(c0(:)-A.c_start(:))));
    assert(abs(J0-A.J_start)<1e-8,'Starting objective differs from saved value.')
    assert(max(abs(c0(:)-A.c_start(:)))<1e-8,'Starting constraints differ from saved values.')
    initial_stats = get_stats();
    fprintf('Baseline CO2 %.2f kg, MTOW %.2f kg\n',CO2_initial,B.d_initial.m_TO);
    fprintf('Starting CO2 reduction %.4f %%, violation %.8f\n',100*(1-J0),max([0;c0(:)]));
    fprintf('Mach %.6f, altitude %.2f m\n',v_start.M_cruise,v_start.h_cruise);
    fprintf('%d variables, maximum Mach %.4f\n',n_vars,box.hi(17));
    fprintf('Limits %d iterations, %d evaluations\n',options.MaxIterations,options.MaxFunctionEvaluations);
    fprintf('Cached designs %d\n',initial_stats.total_saved_designs);
    save(outfile('preflight.mat'),'z0','J0','c0','initial_stats','lb','ub','box');

    %% Same SQP problem as the original run
    phase = 'SQP';
    timer_full = tic;
    [z_opt,fval,exitflag,output,lambda,grad,hessian] = ...
        fmincon(objective,z0,[],[],[],[],lb,ub,nonlcon,options);
    elapsed_time = toc(timer_full);
    H = get_history();
    stats = get_stats();
    save(outfile('raw.mat'),'z_opt','fval','exitflag','output','lambda', ...
        'grad','hessian','H','stats','elapsed_time','z0','lb','ub','box');

    %% Confirm that the returned design has a successful cached analysis
    phase = 'Returned design verification';
    [v_opt,x_opt] = decode_design(z_opt,box);
    [c_opt,ceq_opt] = nonlcon(z_opt);
    C = load(cache_file,'Z','J_cache','C_cache');
    idx_opt = find(all(C.Z == z_opt(:),1),1);
    assert(~isempty(idx_opt),'Returned aircraft has no successful MDA evaluation.')
    assert(abs(C.J_cache(idx_opt)-fval)<1e-10)
    assert(numel(c_opt)==3 && max(abs(C.C_cache(:,idx_opt)-c_opt(:)))<1e-10)
    feasible = all(c_opt(:)<=options.ConstraintTolerance) && isempty(ceq_opt) ...
        && all(z_opt(:)>=lb(:)-1e-10) && all(z_opt(:)<=ub(:)+1e-10);
    stats = get_stats();
    CO2_opt = fval*CO2_initial;
    save(outfile('results.mat'),'z_opt','x_opt','v_opt','fval','exitflag','output', ...
        'lambda','grad','hessian','H','stats','elapsed_time','z0','z_baseline', ...
        'lb','ub','box','CO2_initial','CO2_opt','J0','c0','c_opt','ceq_opt','feasible');
catch ME
    elapsed_time = toc(timer_full);
    H = get_history();
    stats = get_stats();
    error_message = ME.message;
    error_identifier = ME.identifier;
    error_stack = ME.stack;
    save(outfile('interrupted.mat'),'phase','H','stats','elapsed_time','error_message', ...
        'error_identifier','error_stack','z0','lb','ub','box');
    rethrow(ME)
end

%% Summary and comparison tables
fprintf('\nVARIANT 2 RESULTS\nExit flag %d, iterations %d, evaluations %d\n', ...
    exitflag,output.iterations,output.funcCount);
fprintf('Objective %.8f, CO2 %.2f kg, reduction %.4f %%\n',fval,CO2_opt,100*(1-fval));
fprintf('Violation %.8e, optimality %.8e\n',max([0;c_opt(:)]),output.firstorderopt);
fprintf('Solver time %.2f hours, feasible %d\n',elapsed_time/3600,feasible);
Constraint = ["MTOW";"Fuel capacity";"Wing loading"];
Constraint_results = table(Constraint,c0(:),c_opt(:),100*max(c_opt(:),0), ...
    c_opt(:)<=options.ConstraintTolerance,'VariableNames', ...
    {'Constraint','Starting','Returned','Violation_percentage','Satisfied'});
Variable = ["Upper CST A"+string((0:5)');"Lower CST A"+string((0:5)'); ...
    "Root chord";"Taper ratio";"Semispan";"LE sweep";"Cruise Mach";"Cruise altitude"];
Design_results = table(Variable,box.x0(:),x_start(:),x_opt(:),z_baseline(:),z0(:), ...
    z_opt(:),'VariableNames',{'Variable','Original','Starting','Returned', ...
    'OriginalNorm','StartingNorm','ReturnedNorm'});
disp(Constraint_results)
disp(Design_results)
disp(stats)
disp(output.message)
writetable(Design_results,outfile('design_results.xlsx'));
writetable(Constraint_results,outfile('constraint_results.xlsx'));
plot_optimisation_history(H,options);
savefig(gcf,outfile('convergence.fig'));
exportgraphics(gcf,outfile('convergence.png'),'Resolution',300);
fprintf('Variant 2 completed. Results in %s\n',outdir);
