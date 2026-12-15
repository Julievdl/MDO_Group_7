function [objective, nonlcon, get_stats] = ...
    create_persistent_mdf_functions( ...
    box,d_initial,f_initial,CO2_initial,cache_file)

    % Persistent cache for successful MDF evaluations

    if nargin < 5
        cache_file = 'MDF_evaluation_cache.mat';
    end

    %% Create robust MDF functions

    [objective_original, constraints_original, ...
        original_stats] = ...
        create_robust_mdf_functions( ...
        box,d_initial,f_initial,CO2_initial);

    %% Cache compatibility information

    signature.box = box;
    signature.d_initial = d_initial;
    signature.f_initial = f_initial;
    signature.CO2_initial = CO2_initial;

    % Increment if discipline or solver code changes
    signature.model_version = 2;

    %% Initialise storage

    Z = zeros(numel(box.lo),0);
    J_cache = zeros(1,0);
    C_cache = zeros(3,0);

    persistent_hits = 0;
    new_evaluations = 0;

    %% Load previous successful evaluations

    if isfile(cache_file)

        S = load(cache_file);

        if ~isequaln(S.signature,signature)

            error('MDF:IncompatibleCache', ...
                'Cache belongs to a different model.');

        end

        Z = S.Z;
        J_cache = S.J_cache;
        C_cache = S.C_cache;

        assert(size(Z,1) == numel(box.lo))
        assert(size(Z,2) == numel(J_cache))
        assert(size(C_cache,1) == 3)
        assert(size(C_cache,2) == size(Z,2))

        assert(all(isfinite(Z(:))))
        assert(all(isfinite(J_cache(:))))
        assert(all(isfinite(C_cache(:))))

        fprintf('\nLoaded %d cached designs.\n', ...
                size(Z,2));

    end

    loaded_designs = size(Z,2);

    %% Return function handles

    objective = @cached_objective;
    nonlcon = @cached_constraints;
    get_stats = @return_stats;

    %% Shared evaluation function

    function [J,c] = evaluate_design_cached(z)

        z = z(:);

        if numel(z) ~= numel(box.lo)

            error('MDF:InvalidDimension', ...
                'Incorrect number of design variables.');

        end

        if ~isreal(z) || any(~isfinite(z))

            error('MDF:InvalidDesign', ...
                'Invalid design variables.');

        end

        if any(z < -1e-10) || any(z > 1+1e-10)

            error('MDF:OutsideBounds', ...
                'Design outside normalised bounds.');

        end

        %% Search exact design vector

        idx = find(all(Z == z,1),1);

        if ~isempty(idx)

            J = J_cache(idx);

            c = C_cache(:,idx);

            persistent_hits = persistent_hits + 1;

            return

        end

        %% Evaluate new design

        stats_before = original_stats();

        J = objective_original(z);

        [c,ceq] = constraints_original(z);

        stats_after = original_stats();

        assert(isempty(ceq))

        %% Do not permanently store failed evaluations

        if stats_after.Q3D_failures > ...
                stats_before.Q3D_failures || ...
           stats_after.penalty_cache_hits > ...
                stats_before.penalty_cache_hits

            return

        end

        %% Store successful evaluation

        Z(:,end+1) = z;

        J_cache(end+1) = J;

        C_cache(:,end+1) = c(:);

        new_evaluations = new_evaluations + 1;

        %% Save cache safely through temporary file

        cache_folder = fileparts(cache_file);

        if isempty(cache_folder)
            cache_folder = pwd;
        end

        temporary_file = ...
            [tempname(cache_folder), '.mat'];

        save(temporary_file, ...
             'Z','J_cache','C_cache','signature');

        [ok,msg] = movefile( ...
            temporary_file,cache_file,'f');

        if ~ok

            error('MDF:CacheSaveFailure', ...
                  '%s',msg);

        end

        fprintf('Saved successful design %d.\n', ...
                size(Z,2));

    end

    %% Objective function

    function J = cached_objective(z)

        [J,~] = evaluate_design_cached(z);

    end

    %% Constraint function

    function [c,ceq] = cached_constraints(z)

        [~,c] = evaluate_design_cached(z);

        ceq = [];

    end

    %% Computational statistics

    function stats = return_stats()

        stats = original_stats();

        stats.persistent_cache_hits = ...
            persistent_hits;

        stats.loaded_designs = loaded_designs;

        stats.new_successful_designs = ...
            new_evaluations;

        stats.total_saved_designs = size(Z,2);

    end

end