# Group 7 | Run 0 and Nour's returned SQP aircraft

Use comparison.csv and variables.csv directly in Excel or MATLAB. Run 0 is the assignment reference. The Starting column in the original optimisation spreadsheets describes a different warm start. Check the final CO₂ value of 174592.205 kg to identify this run.

## Tables

The objective is mission CO₂ mass. Physical constraints are actual minus limit, with nonpositive values feasible. The mass and wing-loading denominators are Run 0 values. Tank residuals use Run 0 usable volume for scaling. Run 0 exceeds its usable tank volume by 0.575 m³. Weights in N use 9.80665 m/s². Fixed means aircraft less wing and fuel, including payload. The variable scaling uses the original 0.86 Mach upper endpoint even though the SQP cruise limit is 0.802.

Alpha is the signed Q3D Alpha output in degrees. CDi wing is estimated by summing chord × local induced drag coefficient × projected strip width over the semispan and multiplying by 2/S. Strip midpoints were checked against Q3D. Total wing CD comes directly from Q3D.

## Plot pairs

Overlay Run0_ and Optimised_ files. Each y is distance from centreline in metres. Use each curve's own stations.

| Plot | CSV suffix and columns |
|---|---|
| Mid-cruise lift | cruise.csv, y_m vs cCl_m |
| Critical lift | critical.csv, y_m vs cCl_m |
| Mid-cruise drag | cruise.csv cCdi_m and profile_wave.csv cCd_profile_wave_m versus their respective y_m. Four curves across the two aircraft. |
| Normalised section | airfoil.csv, upper and lower versus x_c. Add a zoom detail. |
| Planform | geometry.csv, y_m vs xLE_m and xLE_m + chord_m |
| Isometric | geometry.csv gives root, kink and tip leading edges, chord and relative twist. Scale airfoil.csv by local chord. Root incidence is 4.3 degrees for both. Mirror about y=0 for the left wing. State the rotation convention used in your drawing. |

Use comparison.csv for caption conditions. Cruise uses cruise mass, n=1 and cruise V, Mach and Re. Critical uses MTOW, n=2.5 and sizing V, Mach and Re. Altitude is the same for the two conditions within each aircraft. Multiply mass by g for weight. The PDF is a geometry preview.

## Sources

Run export_comparison from this folder to rebuild the CSVs with MATLAB. No optimisation, Q3D or EMWET installation is required for conversion. baseline_v3.mat contains the Run 0 data. results.mat and validation.mat belong to Nour. aero1.mat and aero2.mat contain fresh Q3D cruise and critical outputs for Run 0 and the returned aircraft respectively. Cruise CL and CD matched the stored data. Critical CL differed by 0.00001 on both designs when re-evaluated at the final mass.
