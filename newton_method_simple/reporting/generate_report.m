
function report_file = generate_report( ...
    results, analysis, derivatives, metadata, output_dir)
% GENERATE_REPORT Generate a human-readable optimization report.
%
%   report_file = generate_report(results, analysis, ...
%       derivatives, metadata, output_dir)
%
% Inputs:
%   results     - Optimization algorithm results.
%   analysis    - Critical point analysis results.
%   derivatives - Symbolic objective, gradient, and Hessian.
%   metadata    - Execution metadata and configuration.
%   output_dir  - Directory provided by the handler.
%
% Output:
%   report_file - Full path of the generated report.
%
% Output file:
%   report.txt

    %% 1. Validate Inputs

    if nargin ~= 5
        error('GenerateReport:InvalidNumberOfInputs', ...
            'Exactly five input arguments are required.');
    end

    input_structures = {
        results, 'results'
        analysis, 'analysis'
        derivatives, 'derivatives'
        metadata, 'metadata'
    };

    for k = 1:size(input_structures, 1)

        current_structure = input_structures{k, 1};
        current_name = input_structures{k, 2};

        if ~isstruct(current_structure) || ...
                ~isscalar(current_structure)

            error('GenerateReport:InvalidInputStructure', ...
                '%s must be a scalar structure.', current_name);

        end

    end

    if ~ischar(output_dir) || isempty(output_dir)

        error('GenerateReport:InvalidOutputDirectory', ...
            'Output directory must be a non-empty character vector.');

    end

    if ~exist(output_dir, 'dir')

        error('GenerateReport:DirectoryNotFound', ...
            'Output directory does not exist: %s', output_dir);

    end

    %% 2. Define Report File

    report_file = fullfile(output_dir, 'report.txt');

    fid = fopen(report_file, 'w');

    if fid == -1

        error('GenerateReport:FileOpenError', ...
            'Could not open report file for writing.');

    end

    file_cleanup = onCleanup(@() fclose(fid));

    %% 3. Report Title

    fprintf(fid, '====================================================\n');
    fprintf(fid, '             OPTIMIZATION EXECUTION REPORT          \n');
    fprintf(fid, '====================================================\n\n');

    %% 4. Execution Information

    fprintf(fid, '1. EXECUTION INFORMATION\n');
    fprintf(fid, '----------------------------------------------------\n');

    print_metadata(fid, metadata);

    fprintf(fid, '\n');

    %% 5. Problem Definition

    fprintf(fid, '2. PROBLEM DEFINITION\n');
    fprintf(fid, '----------------------------------------------------\n');

    if isfield(derivatives, 'objective')

        fprintf(fid, 'Objective Function:\n');
        fprintf(fid, '%s\n\n', ...
            char(derivatives.objective));

    else

        fprintf(fid, 'Objective Function: Not available\n\n');

    end

    if isfield(derivatives, 'gradient')

        fprintf(fid, 'Gradient:\n');
        fprintf(fid, '%s\n\n', ...
            char(derivatives.gradient));

    else

        fprintf(fid, 'Gradient: Not available\n\n');

    end

    if isfield(derivatives, 'hessian')

        fprintf(fid, 'Hessian:\n');
        fprintf(fid, '%s\n\n', ...
            char(derivatives.hessian));

    else

        fprintf(fid, 'Hessian: Not available\n\n');

    end

    %% 6. Algorithm Configuration

    fprintf(fid, '3. ALGORITHM CONFIGURATION\n');
    fprintf(fid, '----------------------------------------------------\n');

    print_metadata_section(fid, metadata, 'algorithm');

    fprintf(fid, '\n');

    %% 7. Optimization Results

    fprintf(fid, '4. OPTIMIZATION RESULTS\n');
    fprintf(fid, '----------------------------------------------------\n');

    if isfield(results, 'x_initial')

        fprintf(fid, 'Initial Point: %s\n', ...
            format_value(results.x_initial));

    elseif isfield(metadata, 'x0')

        fprintf(fid, 'Initial Point: %s\n', ...
            format_value(metadata.x0));

    else

        fprintf(fid, 'Initial Point: Not available\n');

    end

    if isfield(results, 'x_final')

        fprintf(fid, 'Final Point: %s\n', ...
            format_value(results.x_final));

    else

        fprintf(fid, 'Final Point: Not available\n');

    end

    if isfield(results, 'f_final')

        fprintf(fid, 'Final Objective Value: %s\n', ...
            format_value(results.f_final));

    else

        fprintf(fid, 'Final Objective Value: Not available\n');

    end

    if isfield(results, 'iterations')

        fprintf(fid, 'Number of Iterations: %s\n', ...
            format_value(results.iterations));

    else

        fprintf(fid, 'Number of Iterations: Not available\n');

    end

    if isfield(results, 'converged')

        if results.converged
            convergence_status = 'Converged';
        else
            convergence_status = 'Not Converged';
        end

        fprintf(fid, 'Convergence Status: %s\n', ...
            convergence_status);

    else

        fprintf(fid, 'Convergence Status: Not available\n');

    end

    if isfield(results, 'exit_message')

        fprintf(fid, 'Exit Message: %s\n', ...
            results.exit_message);

    end

    fprintf(fid, '\n');

    %% 8. Analysis of the Descent Property

    fprintf(fid, '5. ANALYSIS OF THE DESCENT PROPERTY\n');
    fprintf(fid, '----------------------------------------------------\n');

    if isfield(results, 'f_history') && ...
            isnumeric(results.f_history) && ...
            isreal(results.f_history) && ...
            numel(results.f_history) >= 2 && ...
            all(isfinite(results.f_history(:)))

        objective_history = results.f_history(:);

        objective_changes = diff(objective_history);

        tolerance = 1e-12 * ...
            max(1, max(abs(objective_history)));

        increasing_steps = find(objective_changes > tolerance);

        if ~isempty(increasing_steps)

            fprintf(fid, ...
                'Objective function increases were detected.\n\n');

            fprintf(fid, 'Increasing Iteration(s):\n\n');

            for k = 1:numel(increasing_steps)

                iteration = increasing_steps(k);

                fprintf(fid, 'Iteration %d -> %d:\n', ...
                    iteration - 1, iteration);

                fprintf(fid, '  Previous Objective Value: %.10f\n', ...
                    objective_history(iteration));

                fprintf(fid, '  New Objective Value:      %.10f\n', ...
                    objective_history(iteration + 1));

                fprintf(fid, '  Objective Increase:       %.10f\n\n', ...
                    objective_changes(iteration));

            end

            fprintf(fid, ...
                ['The optimization results show that the objective ' ...
                 'function increased during at least one iteration.\n\n']);

            fprintf(fid, ...
                ['This observation demonstrates that the classical ' ...
                 'Newton method with a full step does not necessarily ' ...
                 'decrease the objective function at every iteration.\n\n']);

            fprintf(fid, ...
                ['Even if the Newton direction is a descent direction, ' ...
                 'taking a full Newton step may increase the objective ' ...
                 'function value.\n\n']);

            fprintf(fid, ...
                ['Therefore, classical Newton method without step-size ' ...
                 'control, such as line search or damping, is not ' ...
                 'guaranteed to be a descent method.\n']);

        else

            fprintf(fid, ...
                ['No significant objective function increase was ' ...
                 'observed during this execution.\n\n']);

            fprintf(fid, ...
                ['However, this result does not imply that classical ' ...
                 'Newton method is guaranteed to be a descent method.\n']);

        end

    else

        fprintf(fid, ...
            'Objective function history is unavailable or invalid.\n');

        fprintf(fid, ...
            'The descent property could not be evaluated.\n');

    end

    fprintf(fid, '\n');

    %% 9. Critical Point Analysis

    fprintf(fid, '6. CRITICAL POINT ANALYSIS\n');
    fprintf(fid, '----------------------------------------------------\n');

    if isfield(analysis, 'status')

        fprintf(fid, 'Analysis Status: %s\n', ...
            analysis.status);

    end

    if isfield(analysis, 'message')

        fprintf(fid, 'Analysis Message: %s\n', ...
            analysis.message);

    end

    if isfield(analysis, 'classification_status')

        fprintf(fid, 'Classification Status: %s\n', ...
            analysis.classification_status);

    end

    if isfield(analysis, 'classification_message')

        fprintf(fid, 'Classification Message: %s\n', ...
            analysis.classification_message);

    end

    fprintf(fid, '\n');

    if isfield(analysis, 'critical_points') && ...
            ~isempty(analysis.critical_points)

        critical_points = analysis.critical_points;

        fprintf(fid, 'Critical Points:\n');

        for k = 1:size(critical_points, 1)

            fprintf(fid, '  Point %d: %s\n', ...
                k, format_value(critical_points(k, :).'));

        end

    else

        fprintf(fid, 'No finite critical points available.\n');

    end

    fprintf(fid, '\n');

    %% 10. Critical Point Classifications

    fprintf(fid, '7. CRITICAL POINT CLASSIFICATIONS\n');
    fprintf(fid, '----------------------------------------------------\n');

    if isfield(analysis, 'classifications') && ...
            ~isempty(analysis.classifications)

        classifications = analysis.classifications;

        for k = 1:numel(classifications)

            fprintf(fid, '\nClassification %d:\n', k);

            if isfield(classifications(k), 'point')

                fprintf(fid, '  Point: %s\n', ...
                    format_value(classifications(k).point));

            end

            if isfield(classifications(k), 'type')

                fprintf(fid, '  Type: %s\n', ...
                    classifications(k).type);

            end

            if isfield(classifications(k), 'determinant')

                fprintf(fid, '  Hessian Determinant: %s\n', ...
                    format_value(classifications(k).determinant));

            end

            if isfield(classifications(k), 'message')

                fprintf(fid, '  Message: %s\n', ...
                    classifications(k).message);

            end

        end

    else

        fprintf(fid, 'No classification results available.\n');

    end

    %% 11. Final Report Information

    fprintf(fid, '\n====================================================\n');
    fprintf(fid, '                 END OF REPORT                     \n');
    fprintf(fid, '====================================================\n');

    %% 12. Close Report File

    clear file_cleanup;

end


%% Local Helper Functions

function print_metadata(fid, metadata)

    metadata_fields = fieldnames(metadata);

    for k = 1:numel(metadata_fields)

        field_name = metadata_fields{k};
        field_value = metadata.(field_name);

        if isstruct(field_value) || isempty(field_value)
            continue;
        end

        fprintf(fid, '%s: %s\n', ...
            field_name, format_value(field_value));

    end

end


function print_metadata_section(fid, metadata, section_name)

    if ~isfield(metadata, section_name)

        fprintf(fid, 'Configuration: Not available\n');
        return;

    end

    section = metadata.(section_name);

    if ~isstruct(section)

        fprintf(fid, '%s\n', format_value(section));
        return;

    end

    section_fields = fieldnames(section);

    for k = 1:numel(section_fields)

        field_name = section_fields{k};
        field_value = section.(field_name);

        fprintf(fid, '%s: %s\n', ...
            field_name, format_value(field_value));

    end

end


function output = format_value(value)

    if ischar(value)

        output = value;

    elseif isa(value, 'sym')

        output = char(value);

    elseif isnumeric(value) || islogical(value)

        if isempty(value)

            output = 'Empty';

        elseif isscalar(value)

            output = num2str(value, 10);

        else

            output = mat2str(value, 10);

        end

    else

        output = 'Not available';

    end

end
