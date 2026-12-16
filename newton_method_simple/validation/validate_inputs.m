
function validate_inputs(f, grad_f, hess_f, x0)
% VALIDATE_INPUTS Validate the main inputs of Newton's method.
%
% Inputs:
%   f       : Objective function handle
%   grad_f  : Gradient function handle
%   hess_f  : Hessian function handle
%   x0      : Initial point (vector)
%
% This function checks the validity of all required inputs
% before the optimization algorithm starts.

    %% 1. Validate Function Handles

    % Check whether all mathematical functions are function handles.
    function_handles = {f, grad_f, hess_f};

    for i = 1:length(function_handles)

        if ~isa(function_handles{i}, 'function_handle')
            error('NewtonMethod:InvalidFunction', ...
                  'Objective, gradient and Hessian must be function handles.');
        end

    end

    %% 2. Validate Initial Point

    % Ensure that the initial point is a nonempty numeric vector.
    if ~isnumeric(x0) || ~isvector(x0) || isempty(x0)
        error('NewtonMethod:InvalidInitialPoint', ...
              'Initial point must be a nonempty numeric vector.');
    end

    % Ensure that all elements are finite real numbers.
    if ~isreal(x0) || any(~isfinite(x0(:)))
        error('NewtonMethod:InvalidInitialPoint', ...
              'Initial point must contain finite real values.');
    end

end
