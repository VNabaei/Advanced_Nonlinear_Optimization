
function saved_file = save_results(results, analysis, derivatives, metadata, output_dir)
% SAVE_RESULTS Save optimization and analysis results in MAT format.
%
%   saved_file = save_results(results, analysis, derivatives, metadata, output_dir)
%
% Inputs:
%   results     - Optimization algorithm results.
%   analysis    - Critical point analysis results.
%   derivatives - Symbolic objective, gradient, and Hessian.
%   metadata    - Execution metadata.
%   output_dir  - Directory provided by the handler.
%
% Output:
%   saved_file  - Full path of the saved MAT file.
%
% Saved file:
%   results.mat

    %% 1. Validate Number of Inputs

    if nargin ~= 5
        error('SaveResults:InvalidNumberOfInputs', ...
            'Exactly five input arguments are required.');
    end

    %% 2. Validate Input Structures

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

            error('SaveResults:InvalidInputStructure', ...
                '%s must be a scalar structure.', current_name);

        end

    end

    %% 3. Validate Output Directory

    if ~ischar(output_dir) || isempty(output_dir)

        error('SaveResults:InvalidOutputDirectory', ...
            'Output directory must be a non-empty character vector.');

    end

    if ~exist(output_dir, 'dir')

        error('SaveResults:DirectoryNotFound', ...
            'Output directory does not exist: %s', output_dir);

    end

    %% 4. Prepare Results Data

    saved_data.results = results;
    saved_data.analysis = analysis;
    saved_data.derivatives = derivatives;
    saved_data.metadata = metadata;

    %% 5. Define Output File

    saved_file = fullfile(output_dir, 'results.mat');

    %% 6. Save Results

    try

        save(saved_file, '-struct', 'saved_data');

    catch ME

        error('SaveResults:FileSaveError', ...
            'Failed to save results file: %s', ME.message);

    end

end
