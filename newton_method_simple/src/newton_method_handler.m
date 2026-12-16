function results = newton_method_handler(f_symbolic, vars, x0)
% NEWTON_METHOD_HANDLER Manage the complete Newton optimization workflow.
%
% Inputs:
%   f_symbolic : Symbolic objective function
%   vars       : Symbolic variables (two variables)
%   x0         : Initial point
%
% Output:
%   results    : Structure containing optimization results,
%                derivatives, critical point analysis, and output paths.

    %% 1. Load Configuration

    settings = config();


    %% 2. Input Validation

    % Validate the problem definition.
    validate_inputs(f_symbolic, vars, x0);

    % Validate internal algorithm settings.
    algorithm_options = validate_options(settings.algorithm);


    %% 3. Compute Derivatives

    [f_handle, grad_f, hess_f, derivatives] = ...
        compute_derivatives(f_symbolic, vars);


    %% 4. Run Newton Method

    results = newton_method( ...
        f_handle, grad_f, hess_f, x0, algorithm_options);


    %% 5. Validate Algorithm Results

    validate_results(results);


    %% 6. Critical Point Analysis

    analysis = find_critical_points(f_symbolic, vars);

    analysis = classify_critical_points( ...
        analysis, derivatives);


    %% 7. Combine Results

    results.problem.objective = f_symbolic;
    results.problem.variables = vars;
    results.problem.initial_point = x0;

    results.derivatives = derivatives;
    results.analysis = analysis;


    %% 8. Create Run Directory

    % Determine the project root directory.
    project_root = fileparts(fileparts(mfilename('fullpath')));

    % Generate a unique run identifier.
    run_timestamp = datestr(now, 'yyyymmdd_HHMMSSFFF');

    output_dir = fullfile( ...
        project_root, ...
        'results', ...
        'Newton_Simple', ...
        ['run_' run_timestamp]);

    data_dir = fullfile(output_dir, 'data');
    figures_dir = fullfile(output_dir, 'figures');

    % Create output directories.
    [status, message] = mkdir(data_dir);

    if ~status
        error('NewtonMethod:DirectoryCreationFailed', ...
            'Could not create output directory: %s', message);
    end

    [status, message] = mkdir(figures_dir);

    if ~status
        error('NewtonMethod:DirectoryCreationFailed', ...
            'Could not create figures directory: %s', message);
    end

    % Store output directory before saving results.
    results.output_dir = output_dir;


    %% 9. Reporting

    save_results(results, data_dir);

    save_history(results, data_dir);

    generate_report(results, output_dir);


    %% 10. Visualization

    plot_contour(f_handle, results, analysis, figures_dir);

    plot_objective_surface(f_handle, results, figures_dir);

    plot_convergence(results, figures_dir);

end
