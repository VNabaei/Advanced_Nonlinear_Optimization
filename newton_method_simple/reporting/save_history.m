
function saved_files = save_history(results, output_dir)
% SAVE_HISTORY Save optimization history in MAT and CSV formats.
%
%   saved_files = save_history(results, output_dir)
%
% Inputs:
%   results    - Structure containing:
%       x_history
%       f_history
%       grad_norm_history
%       iterations
%
%   output_dir - Directory for saving history files.
%
% Output:
%   saved_files - Structure containing:
%       mat_file
%       csv_file
%
% Saved files:
%   history.mat
%   history.csv

    %% 1. Validate Inputs

    if nargin < 2
        error('SaveHistory:NotEnoughInputs', ...
            'Results and output directory are required.');
    end

    if ~isstruct(results) || ~isscalar(results)
        error('SaveHistory:InvalidResults', ...
            'Results must be a scalar structure.');
    end

    if ~ischar(output_dir) || isempty(output_dir)
        error('SaveHistory:InvalidOutputDirectory', ...
            'Output directory must be a non-empty character vector.');
    end

    %% 2. Validate Required Fields

    required_fields = {
        'x_history'
        'f_history'
        'grad_norm_history'
        'iterations'
    };

    for k = 1:numel(required_fields)

        if ~isfield(results, required_fields{k})

            error('SaveHistory:MissingField', ...
                'Missing results field: %s', ...
                required_fields{k});

        end

    end

    %% 3. Extract History Data

    x_history = results.x_history;
    f_history = results.f_history(:).';
    grad_norm_history = results.grad_norm_history(:).';

    iterations = results.iterations;

    %% 4. Validate Data Types and Values

    if ~isnumeric(x_history) || ...
            ~isreal(x_history) || ...
            isempty(x_history) || ...
            any(~isfinite(x_history(:)))

        error('SaveHistory:InvalidXHistory', ...
            'X history must contain finite real numeric values.');

    end

    if ~isnumeric(f_history) || ...
            ~isreal(f_history) || ...
            isempty(f_history) || ...
            any(~isfinite(f_history))

        error('SaveHistory:InvalidObjectiveHistory', ...
            'Objective history must contain finite real values.');

    end

    if ~isnumeric(grad_norm_history) || ...
            ~isreal(grad_norm_history) || ...
            isempty(grad_norm_history) || ...
            any(~isfinite(grad_norm_history)) || ...
            any(grad_norm_history < 0)

        error('SaveHistory:InvalidGradientHistory', ...
            'Gradient norm history must contain finite non-negative values.');

    end

    if ~isnumeric(iterations) || ...
            ~isscalar(iterations) || ...
            ~isreal(iterations) || ...
            ~isfinite(iterations) || ...
            iterations < 0 || ...
            iterations ~= floor(iterations)

        error('SaveHistory:InvalidIterations', ...
            'Iterations must be a non-negative integer.');

    end

    %% 5. Validate History Dimensions

    number_of_records = iterations + 1;

    if size(x_history, 2) ~= number_of_records || ...
            numel(f_history) ~= number_of_records || ...
            numel(grad_norm_history) ~= number_of_records

        error('SaveHistory:InconsistentHistory', ...
            'All history arrays must contain iterations + 1 records.');

    end

    %% 6. Create Output Directory

    if ~exist(output_dir, 'dir')

        [success, message] = mkdir(output_dir);

        if ~success
            error('SaveHistory:DirectoryCreationFailed', ...
                'Could not create output directory: %s', message);
        end

    end

    %% 7. Prepare History Structure

    history.x_history = x_history;
    history.f_history = f_history;
    history.grad_norm_history = grad_norm_history;
    history.iterations = iterations;

    %% 8. Save MAT File

    mat_file = fullfile(output_dir, 'history.mat');

    try

        save(mat_file, 'history');

    catch ME

        error('SaveHistory:MATFileError', ...
            'Failed to save MAT file: %s', ME.message);

    end

    %% 9. Prepare CSV Table

    iteration_indices = (0:iterations).';

    number_of_variables = size(x_history, 1);

    variable_names = cell(1, number_of_variables);

    for k = 1:number_of_variables
        variable_names{k} = sprintf('x%d', k);
    end

    iteration_table = table(iteration_indices, ...
        'VariableNames', {'iteration'});

    x_table = array2table(x_history.', ...
        'VariableNames', variable_names);

    objective_table = table(f_history.', ...
        'VariableNames', {'objective_value'});

    gradient_table = table(grad_norm_history.', ...
        'VariableNames', {'gradient_norm'});

    history_table = [
        iteration_table, ...
        x_table, ...
        objective_table, ...
        gradient_table
    ];

    %% 10. Save CSV File

    csv_file = fullfile(output_dir, 'history.csv');

    try

        writetable(history_table, csv_file);

    catch ME

        error('SaveHistory:CSVFileError', ...
            'Failed to save CSV file: %s', ME.message);

    end

    %% 11. Return Saved File Paths

    saved_files.mat_file = mat_file;
    saved_files.csv_file = csv_file;

end
