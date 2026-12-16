function [d, mda_info] = evaluate_design(v, d, f)

% Evaluate the current aircraft design

%% 1. Update geometry

d = update_geometry(v, d, f);

%% 2. Update atmospheric properties

d = update_atmosphere(v, d, f);

%% 3. Converge coupled disciplines

[d, mda_info] = converge_mda(v, d, f);

end