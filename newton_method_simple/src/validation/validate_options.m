function options = validate_options(options)
% VALIDATE_OPTIONS Validate Newton Method algorithm settings.
%
% Inputs:
%   options : Structure containing algorithm settings
%
% Output:
%   options : Validated algorithm settings

    %% 1. Validate Structure

    if ~isstruct(options)
        error('NewtonMethod:InvalidOptions', 'Algorithm options must be a structure.');
    end


    %% 2. Validate Tolerance

    if ~isfield(options, 'tolerance') || ...
            ~isnumeric(options.tolerance) || ...
            ~isscalar(options.tolerance) || ...
            ~isreal(options.tolerance) || ...
            ~isfinite(options.tolerance) || ...
            options.tolerance <= 0

        error('NewtonMethod:InvalidTolerance', 'Tolerance must be a positive finite real scalar.');
    end


    %% 3. Validate Maximum Iterations

    if ~isfield(options, 'max_iterations') || ...
            ~isnumeric(options.max_iterations) || ...
            ~isscalar(options.max_iterations) || ...
            ~isreal(options.max_iterations) || ...
            ~isfinite(options.max_iterations) || ...
            options.max_iterations <= 0 || ...
            options.max_iterations ~= floor(options.max_iterations)

        error('NewtonMethod:InvalidMaxIterations', 'Maximum iterations must be a positive integer.');
    end

end