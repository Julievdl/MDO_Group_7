# Run 0 preflight | 16 December 2026

## Scope and comparison

Computer 1 takes the exact normalised baseline vector from design_space. Computer 2 uses the previously verified Variant 1 at the same cap, with J about 0.920897. Only the starting vector differs mathematically. Variant 1 is run separately from its existing installation. No optimiser was started for this test.

| Setting | Both computers |
|---|---|
| Formulation | MDF, Gauss–Seidel MDA, fmincon SQP, 18 normalised variables |
| Reference | Same baseline_v3.mat, fixed CO₂, MTOW, wing loading and tank geometry |
| Bounds | Same design_space, cruise Mach 0.721782–0.802 via ub(17), structural Mach 0.860 |
| Sizing | MAC moment, Q3D iteration limit 150 |
| MDA | Relative residual 1e-5, maximum 100, near-convergence relaxation 0.5 |
| SQP | 30 iterations, 500 evaluations, serial, TypicalX all ones |
| Tolerances | Constraint 1e-4, optimality 1e-3, step 1e-4 |
| Gradients | Objective and constraints supplied, adaptive signed one-sided steps, three levels |
| Invalid designs | Reject, log, no artificial penalties. Only derivative probes can retry. |

Three MATLAB copies differ from the verified framework. run_full_optimisation.m accepts no arguments, anchors the working folder and selects case 0 at 0.802. setup_v3.m checks local solver resolution and selects only the baseline vector. run_v3.m uses full settings without historical diagnostic files or iteration overrides and isolates the evaluation cache under a fresh timestamped run directory. Logging, interruption handling and final uncached validation remain in place. All other MATLAB source files match the verified originals byte for byte.

## Independent results

A fresh MATLAB R2026a Update 5 process used a separate copy with MATLABPATH cleared and the default search path restored. Project functions resolved locally. Dependency analysis reported MATLAB and Optimization Toolbox. Storage initially held just the four executables. No optimiser history or cache was supplied. This is path isolation on the test computer, not an operating-system sandbox or a test of another machine.

The original 12 CST coefficients and six remaining variables matched the baseline. The independent starting evaluation converged after one MDA iteration from saved masses with residual 8.648414e-7. The fresh cache evaluation agreed to within 1e-9 in objective and constraints.

| Quantity | Frozen reference | Fresh evaluation |
|---|---:|---:|
| J | 1 | 1.00000086484 |
| MTOW kg | 176990.170128 | 176990.223764 |
| Fuel kg | 62017.670128 | 62017.723764 |
| Wing kg | 31270.5 | 31270.5 |
| CO₂ kg | 195975.837605 | 195976.007093 |
| MTOW constraint | 0 | 3.03042e-7 |
| Fuel constraint | +0.007633735 | +0.007634607 |
| Wing loading constraint | 0 | 3.03042e-7 |

Reference area is 283.300387267 m² and loading is 6126.644120163 N/m². The fresh lift-to-drag ratio was 15.96125158. Differences are within MDA tolerance. The fuel shortfall remains above SQP tolerance.

The 71.95-minute check loaded zero prior designs and saved 19 successful designs in its disposable cache, totalling 139 MDA iterations plus the independent base check. There were no detected Q3D failures. The validator separately rejected five injected cases covering a masked sectional warning, transonic divergence, lift mismatch, nonfinite sectional drag and nonfinite wing drag. The protected solver cannot be checked for silent internal failures. A warning-free preflight does not guarantee future trial convergence.

## All inputs and gradients

Derivatives are with respect to normalised coordinates. Each row was reconstructed from a distinct accepted perturbation in the empty-at-start cache and checked to 1e-9. Mach used a backward step to stay within bounds. No step reductions were required.

| Variable | Physical start | Signed normalised step | dJ | dMTOW constraint | dFuel constraint | dLoading constraint |
|---|---:|---:|---:|---:|---:|---:|
| Upper CST A0 | 0.17423871 | 0.03 | 0.0635370894203883 | 0.0204178321501658 | 0.0454487892711242 | 0.0204178321501658 |
| Upper CST A1 | 0.05284294 | 0.03 | -0.011206001401598 | -0.00742962220686335 | -0.0224780452303372 | -0.00742962220685965 |
| Upper CST A2 | 0.2180965 | 0.03 | -0.0619614117104428 | -0.033538787612708 | -0.110679097626362 | -0.0335387876127043 |
| Upper CST A3 | 0.03605164 | 0.03 | -0.00493627097707024 | -0.00244534875283309 | -0.0104249361420123 | -0.00244534875282939 |
| Upper CST A4 | 0.23310675 | 0.03 | -0.00994865158258825 | -0.00414519551116636 | -0.024934005171844 | -0.00414519551115896 |
| Upper CST A5 | 0.40161414 | 0.03 | -0.00442892254625867 | -0.00181557045756027 | -0.00597538127569223 | -0.00181557045755657 |
| Lower CST A0 | -0.16723959 | 0.03 | -0.0102882112354393 | -0.000535157162717681 | 0.00746049149670103 | -0.00053515716271028 |
| Lower CST A1 | -0.12639636 | 0.03 | -0.00791174100824484 | 0.00144640192442462 | 0.01878513456922 | 0.00144640192442462 |
| Lower CST A2 | -0.01939477 | 0.03 | -0.00302750871391533 | -0.000533508179171675 | 0.00123965821861831 | -0.000533508179167974 |
| Lower CST A3 | -0.37741376 | 0.03 | -0.0102182603653578 | 0.00440488097247134 | 0.0467684350428732 | 0.00440488097247134 |
| Lower CST A4 | 0.0731898 | 0.03 | -0.00477341913637612 | -0.00114527829372379 | -0.000128669792091342 | -0.00114527829372009 |
| Lower CST A5 | 0.3716021 | 0.03 | -0.00685245136534673 | -0.00266477926242903 | -0.00550514975471682 | -0.00266477926242533 |
| Root chord (m) | 10.8969 | 0.03 | -0.179850172642889 | -0.116902285201148 | -0.721705303723691 | -0.398023016716268 |
| Taper | 0.332799 | 0.03 | 0.0334984737777303 | 0.0234523229559673 | -0.0568971080137903 | -0.0901088821230263 |
| Semispan (m) | 23.785 | 0.03 | -0.0168343869196804 | 0.0600747329875917 | -0.12264335651571 | -0.0911950836392061 |
| LE sweep (deg) | 35.2 | 0.03 | 0.291461091788895 | 0.185654780462041 | 0.641061438067403 | 0.401396976317736 |
| Cruise Mach | 0.80198 | -0.015 | -0.24341288873931 | -0.100170724505559 | -0.245271038323573 | -0.100170724505559 |
| Altitude (m) | 11887.2 | 0.03 | 0.123019928974573 | 0.0536154599289832 | 0.123959030560623 | 0.0536154599289832 |

## Delivery tree

~~~text
MDO_Group_7/
  .gitignore
  adaptive_mdf_gradients.m
  aerodynamics.m
  aircraft_constraints.m
  aircraft_objective.m
  baseline_v3.mat
  calculate_wing_mass.m
  calibrate_reference.m
  check_viscous.m
  converge_mda.m
  coupled_disciplines.m
  create_adaptive_mdf_functions.m
  create_full_optimisation_options.m
  create_mdf_functions.m
  create_optimisation_logger.m
  create_persistent_mdf_functions.m
  create_robust_mdf_functions.m
  D_airfoil2.m
  decode_design.m
  design_space.m
  EMWET_write_init.m
  EMWET_write_loads.m
  EMWET.p
  evaluate_design.m
  initialisation.m
  input_parameters.m
  ISA_calculator.m
  loads.m
  performance.m
  plot_optimisation_history.m
  PREFLIGHT.md
  Q3D_runner.m
  Q3D_solver.p
  README.md
  run_full_optimisation.m
  run_v3.m
  setup_v3.m
  structures.m
  update_atmosphere.m
  update_geometry.m
  validated_cruise.m
  whitcomb_CST_baseline.mat
  withcomb135.dat
  write_airfoil.m
  matlab-jsystem-master/
    LICENSE.md
    src/
      jsystem.m
  Storage/
    avl.exe
    vgk.exe
    vgkcon.exe
    xfoil.exe
~~~
