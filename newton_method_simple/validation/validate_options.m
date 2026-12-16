
function options = validate_options(options)
% VALIDATE_OPTIONS Validate and initialize algorithm options.
%
% Input:
%   options : Structure containing algorithm settings (optional)
%
% Output:
%   options : Validated structure with default values
%             assigned to missing fields.
%
% Available options:
%   tolerance       : Convergence tolerance (default: 1e-3)
%   max_iterations  : Maximum iterations (default: 200)
%   verbose         : Display iteration information (default: false)

    %% 1. Initialize Default Options

    % Create an empty structure if no options are provided.
    if nargin < 1 || isempty(options)
        options = struct();
    end

    %% 2. Validate Options Structure

    % Ensure that the input is a scalar structure.
    if ~isstruct(options) || ~isscalar(options)
        error('NewtonMethod:InvalidOptions', ...
              'Options must be a scalar structure.');
    end

    %% 3. Validate Option Names

    % Define the supported option names.
    valid_fields = {'tolerance', 'max_iterations', 'verbose'};

    % Identify unsupported option names.
    provided_fields = fieldnames(options);
    unknown_fields = setdiff(provided_fields, valid_fields);

    if ~isempty(unknown_fields)
        error('NewtonMethod:UnknownOption', ...
              'Unknown option: %s', unknown_fields{1});
    end

    %% 4. Assign Default Values

    % Assign default tolerance if not provided.
    if ~isfield(options, 'tolerance')
        options.tolerance = 1e-3;
    end

    % Assign default maximum iterations if not provided.
    if ~isfield(options, 'max_iterations')
        options.max_iterations = 200;
    end

    % Disable iteration display by default.
    if ~isfield(options, 'verbose')
        options.verbose = false;
    end

    %% 5. Validate Tolerance

    % Tolerance must be a positive finite real scalar.
    if ~isnumeric(options.tolerance) || ...
       ~isscalar(options.tolerance) || ...
       ~isreal(options.tolerance) || ...
       ~isfinite(options.tolerance) || ...
       options.tolerance <= 0

        error('NewtonMethod:InvalidTolerance', ...
              'Tolerance must be a positive finite real scalar.');
    end

    %% 6. Validate Maximum Iterations

    % Maximum iterations must be a positive integer.
    if ~isnumeric(options.max_iterations) || ...
       ~isscalar(options.max_iterations) || ...
       ~isreal(options.max_iterations) || ...
       ~isfinite(options.max_iterations) || ...
       options.max_iterations < 1 || ...
       options.max_iterations ~= floor(options.max_iterations)

        error('NewtonMethod:InvalidMaxIterations', ...
              'Maximum iterations must be a positive integer.');
    end

    %% 7. Validate Verbose Option

    % Verbose must be a logical scalar.
    if ~islogical(options.verbose) || ...
       ~isscalar(options.verbose)

        error('NewtonMethod:InvalidVerbose', ...
              'Verbose must be a logical scalar.');
    end

end
