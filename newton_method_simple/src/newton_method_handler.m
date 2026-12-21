
function results = newton_method_handler(f_symbolic, vars, x0)
% NEWTON_METHOD_HANDLER Manage the complete Newton optimization workflow.
%??? ???? ????? ????? ?????? ?? ????? ?? ???
% Inputs:
%   f_symbolic : Symbolic objective function
%   vars       : Symbolic variables (two variables)
%   x0         : Initial point
%
% Output:
%   results    : Structure containing optimization results,
%                derivatives, critical point analysis, and output paths.

    %% 1. Load Configuration
% ???????? ???????
    settings = config();

    %% 2. Input Validation

    % Validate the problem definition.
    validate_inputs(f_symbolic, vars, x0);

    % Validate internal algorithm settings.
    algorithm_options = validate_options(settings.algorithm);


    %% 3. Compute Derivatives
    % ?????? ????? ??????? ? ?????
    [f_handle, grad_f, hess_f, derivatives] =  compute_derivatives(f_symbolic, vars);

    % Provide a gradient alias for reporting compatibility.
    derivatives.gradient = derivatives.jacobian;


    %% 4. Run Newton Method
% ????? ???? ???????? (?????? ??????)
    results = newton_method(  f_handle, grad_f, hess_f, x0, algorithm_options);


    %% 5. Validate Algorithm Results

    validate_results(results);
    %% 6. Critical Point Analysis

    analysis = find_critical_points(f_symbolic, vars);

    analysis = classify_critical_points( ...
        analysis, derivatives.hessian, vars);
    %% 7. Combine Results

    results.problem.objective = f_symbolic;
    results.problem.variables = vars;
    results.problem.initial_point = x0;

    results.derivatives = derivatives;
    results.analysis = analysis;


    %% 8. Prepare Run Metadata
% ????? ????? ???? ?? ????
    run_timestamp = datestr(now, 'yyyymmdd_HHMMSSFFF');

    metadata.execution_timestamp = run_timestamp;
    metadata.matlab_version = version;
    metadata.x0 = x0(:);
    metadata.execution_verbose = settings.execution.verbose;
    metadata.algorithm = settings.algorithm;


    %% 9. Determine Project Root

    % Locate the project root independently of the current folder.
    handler_path = mfilename('fullpath');
    handler_directory = fileparts(handler_path);
    module_directory = fileparts(handler_directory);
    project_root = fileparts(module_directory);


    %% 10. Create Run Directory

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
        error('NewtonMethod:DirectoryCreationFailed',  'Could not create data directory: %s', message);
    end

    [status, message] = mkdir(figures_dir);

    if ~status
        error('NewtonMethod:DirectoryCreationFailed', 'Could not create figures directory: %s', message);
    end

    % Store output directory.
    results.output_dir = output_dir;


    %% 11. Configure Visualization

    visualization_options = struct();

    % Figures are displayed first and closed after being saved.
    visualization_options.figure_visible = 'on';


    %% 12. Generate Figures

    contour_fig = plot_contour( ...
        f_handle, results, analysis, visualization_options);

    surface_fig = plot_objective_surface( ...
        f_handle, results, analysis, visualization_options);

    convergence_fig = plot_convergence( ...
        results, visualization_options);


    %% 13. Save Figures

    figures = {
        contour_fig
        surface_fig
        convergence_fig
    };

    figure_names = {
        'contour'
        'objective_surface'
        'convergence'
    };

    [saved_files, save_errors] = save_figures( ...
        figures, figure_names, figures_dir);

    % Store figure-saving information.
    results.figure_files = saved_files;
    results.figure_save_errors = save_errors;


    %% 14. Generate Text Report

    report_file = generate_report( ...
        results, analysis, derivatives, metadata, output_dir);

    results.report_file = report_file;


    %% 15. Save Optimization Data

    save_results( ...
        results, analysis, derivatives, metadata, data_dir);

    save_history(results, data_dir);
    %% 16. Display Output Location

    if settings.execution.verbose

        fprintf('\nNewton Method execution completed.\n');
        fprintf('Output directory:\n%s\n', output_dir);

    end

end
