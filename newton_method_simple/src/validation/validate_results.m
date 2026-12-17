function validate_results(results)
% VALIDATE_RESULTS Validate the numerical results of Newton Method.
%
% Input:
%   results : Structure containing optimization results
%
% This function checks the structure, dimensions, and numerical
% validity of the optimization results and iteration history.

    %% 1. Validate Results Structure

    if ~isstruct(results)
        error('NewtonMethod:InvalidResults', ...
            'Results must be a structure.');
    end


    %% 2. Validate Required Fields

    required_fields = {
        'x_final'
        'f_final'
        'iterations'
        'converged'
        'x_history'
        'f_history'
        'grad_norm_history'
    };

    for k = 1:numel(required_fields)

        if ~isfield(results, required_fields{k})
            error('NewtonMethod:MissingResultField', ...
                'Missing required result field: %s.', ...
                required_fields{k});
        end

    end


    %% 3. Validate Final Point

    if ~isnumeric(results.x_final) || ...
            numel(results.x_final) ~= 2 || ...
            ~isreal(results.x_final) || ...
            any(~isfinite(results.x_final(:)))

        error('NewtonMethod:InvalidFinalPoint', ...
            'Final point must contain two finite real numeric values.');
    end


    %% 4. Validate Final Objective Value

    if ~isnumeric(results.f_final) || ...
            ~isscalar(results.f_final) || ...
            ~isreal(results.f_final) || ...
            ~isfinite(results.f_final)

        error('NewtonMethod:InvalidFinalValue', ...
            'Final objective value must be a finite real scalar.');
    end


    %% 5. Validate Iteration Count

    if ~isnumeric(results.iterations) || ...
            ~isscalar(results.iterations) || ...
            ~isreal(results.iterations) || ...
            ~isfinite(results.iterations) || ...
            results.iterations < 0 || ...
            results.iterations ~= floor(results.iterations)

        error('NewtonMethod:InvalidIterationCount', ...
            'Iteration count must be a nonnegative integer.');
    end


    %% 6. Validate Convergence Status

    if ~islogical(results.converged) || ...
            ~isscalar(results.converged)

        error('NewtonMethod:InvalidConvergenceStatus', ...
            'Convergence status must be a logical scalar.');
    end


    %% 7. Validate History Dimensions

    if ~isnumeric(results.x_history) || ...
            size(results.x_history, 1) ~= 2 || ...
            isempty(results.x_history) || ...
            any(~isfinite(results.x_history(:))) || ...
            ~isreal(results.x_history)

        error('NewtonMethod:InvalidPointHistory', ...
            'Point history must be a finite real 2-by-N numeric matrix.');
    end


    history_length = size(results.x_history, 2);

    if ~isnumeric(results.f_history) || ...
            ~isvector(results.f_history) || ...
            numel(results.f_history) ~= history_length || ...
            ~isreal(results.f_history) || ...
            any(~isfinite(results.f_history(:)))

        error('NewtonMethod:InvalidObjectiveHistory', ...
            'Objective history must contain N finite real values.');
    end


    if ~isnumeric(results.grad_norm_history) || ...
            ~isvector(results.grad_norm_history) || ...
            numel(results.grad_norm_history) ~= history_length || ...
            ~isreal(results.grad_norm_history) || ...
            any(~isfinite(results.grad_norm_history(:))) || ...
            any(results.grad_norm_history(:) < 0)

        error('NewtonMethod:InvalidGradientHistory', ...
            'Gradient norm history must contain N finite nonnegative values.');
    end


    %% 8. Validate Iteration and History Consistency

    if history_length ~= results.iterations + 1
        error('NewtonMethod:InconsistentHistory', ...
            'History length must equal iterations plus one.');
    end


    %% 9. Validate Final Results Consistency

    if ~isequal(results.x_final(:), results.x_history(:, end))
        error('NewtonMethod:InconsistentFinalPoint', ...
            'Final point does not match the last point in history.');
    end


    if results.f_final ~= results.f_history(end)
        error('NewtonMethod:InconsistentFinalValue', ...
            'Final objective value does not match the last history value.');
    end

end