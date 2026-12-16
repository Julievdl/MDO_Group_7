function m_wing = calculate_wing_mass(v, d, f)

% Calculate structural wing mass using EMWET

%% 1. Generate airfoil coordinates

write_airfoil(v);

%% 2. Generate EMWET input files

EMWET_write_init(v, d, f);
EMWET_write_loads(v, d);

%% 3. Remove previous generated output

filename = 'EMWET_iteration.weight';

if isfile(filename)
    delete(filename);
end

%% 4. Run EMWET

EMWET EMWET_iteration

%% 5. Read structural wing mass

fid = fopen(filename, 'r');

if fid == -1
    error('EMWET output file could not be opened.');
end

line_1 = fgetl(fid);

fclose(fid);

if ~ischar(line_1) || length(line_1) < 23
    error('Unexpected EMWET output format.');
end

m_wing = str2double(line_1(23:end));

%% 6. Check validity of structural wing mass

if ~isfinite(m_wing) || m_wing <= 0

    error('Invalid structural wing mass from EMWET.');

end

end