# MDO Group 7 | Computer 1

This package starts the full wing optimisation from the original converged Run 0 aircraft. Computer 2 uses Variant 1 with the same frozen reference and numerical settings.

## Before sharing

Keep this package local until distribution has been cleared. The supplied materials do not establish permission to redistribute Q3D_solver.p, EMWET.p, vgk.exe or vgkcon.exe through a private repository. Confirm course and rights-holder terms before uploading. The upstream [AVL](https://web.mit.edu/drela/Public/web/avl/) and [XFOIL](https://web.mit.edu/drela/Public/web/xfoil/) projects specify GPL conditions. Verify the licence version and corresponding source obligations for the exact course builds before sharing binaries. The jsystem MIT licence is included.

## Run

1. Use Windows with MATLAB R2026a (tested with Update 5), Optimization Toolbox and the standard MATLAB JVM. Older releases have not been verified. The Windows executables in Storage must be allowed to run. Use the supplied Q3D and EMWET P-code and jsystem.
2. Clone the authorised repository or extract its ZIP to a writable local folder. Keep the directory structure intact. Use a separate working copy per computer. Avoid concurrent jobs in the same folder because solver scratch filenames are shared.
3. Start MATLAB, open the folder containing this README as the Current Folder and enter the following command once.

~~~matlab
run_full_optimisation
~~~

This launches the full optimisation immediately. No arguments, manual path changes or prior runs are needed. Allow about two days for 30 iterations on hardware similar to the diagnostic machine. The first gradient can take an hour. Runtime varies with hardware, convergence and retries. Keep the machine awake.

## Expected start

The 18 inputs come from baseline_v3.mat. These include the original 12 CST coefficients, root chord 10.8969 m, taper 0.332799, semispan 23.785 m, leading-edge sweep 35.2 degrees, Mach 0.80198 and altitude 11887.2 m. The solver generates airfoil.dat from CST. The separate Whitcomb data and CST fit are included for provenance.

| Reference | Run 0 |
|---|---:|
| Normalised objective | 1 |
| MTOW | 176990.17 kg |
| Fuel | 62017.67 kg |
| Structural wing | 31270.50 kg |
| CO₂ | 195975.84 kg |
| Area | 283.30039 m² |
| Wing loading | 6126.64 N/m² |
| Constraints in MTOW, fuel, loading order | 0, +0.007634, 0 |

The first fresh MDA can differ slightly within its tolerance. The positive fuel constraint is intentional. Leave it for SQP to resolve. All three inequalities use the convention c ≤ 0.

## Progress and results

The driver creates a new run0_YYYYMMDD_HHMMSS folder and an empty evaluation cache for each launch. Inspect the Command Window for MDA residuals, gradient steps and SQP progress. Individual EMWET convergence messages refer only to the wing solver.

- preflight.mat records the initial evaluation. history.mat tracks iteration reports. MDF_evaluation_cache_v3_run0.mat stores successful evaluations.
- raw.mat preserves the solver return. validation.mat contains an independent MDA check. results.mat contains the design, objective, constraints, feasibility, exit flag and solver output.
- Inspect exitflag, output.message, output.firstorderopt, feasible and validation.mat together. Exit flag 1 with verified feasibility indicates first-order convergence. Flag 0 indicates a limit. Review other flags individually. A completed export alone does not establish optimality.
- design_results.xlsx, constraint_results.xlsx, convergence.fig and convergence.png provide the summary.

## Failure or interruption

A rejected gradient perturbation may be followed by a valid alternative. Ordinary failed trials or exhausted gradient retries stop the run. A caught error during evaluation or SQP saves interrupted.mat with the phase, history and exception. Files ending in _q3d_failure.mat or _mdf_failures.mat are saved in the project root. Manual termination or power loss may leave only the last saved history and cache.

Preserve the run folder and error messages before restarting. Inspect the failure with the team. Rerunning the command starts a fresh Run 0 calculation and does not restore SQP state. Send the entire timestamped folder, any matching failure files and the final Command Window message to the team. Do not send solver scratch files.

See [PREFLIGHT.md](PREFLIGHT.md) for numerical checks, comparison and file inventory.
