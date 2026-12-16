
function results = newton_method(f, grad_f, hess_f, x0, options)
% NEWTON_METHOD Classical multivariable Newton optimization method.
%
% Inputs:
%   f        : Objective function handle
%   grad_f   : Gradient function handle
%   hess_f   : Hessian function handle
%   x0       : Initial point
%   options  : Optional algorithm settings
%
% Output:
%   results  : Structure containing optimization results
%              and iteration history.

    %% 1. Initialization

    % Convert the initial point into a column vector.
    x = x0(:);

    % Extract algorithm settings.
    tolerance = options.tolerance;
    max_iterations = options.max_iterations;

    % Initialize iteration counter and convergence status.
    iterations = 0;
    converged = false;

    % Evaluate the objective function and gradient at the initial point.
    f_current = f(x);
    g_current = grad_f(x);

    % Convert gradient into a column vector.
    g_current = g_current(:);

    % Calculate the initial gradient norm.
    grad_norm = norm(g_current, 2);

    %% 2. Initialize Iteration History

    % Store the initial point and its corresponding values.
    x_history = x;
    f_history = f_current;
    grad_norm_history = grad_norm;

    %% 3. Newton Iteration

    for k = 1:max_iterations

        % Check the convergence criterion.
        if grad_norm < tolerance
            converged = true;
            break;
        end

        % Evaluate the Hessian at the current point.
        H = hess_f(x);

        % Solve the Newton system: H * y = gradient.
        y = H \ g_current;

        % Update the current point.
        x_new = x - y;

        % Evaluate the objective function and gradient at the new point.
        f_new = f(x_new);
        g_new = grad_f(x_new);

        % Convert gradient into a column vector.
        g_new = g_new(:);

        % Calculate the new gradient norm.
        grad_norm_new = norm(g_new, 2);

        %% 4. Update Iteration History

        % Store the new point and corresponding values.
        x_history(:, end + 1) = x_new;
        f_history(end + 1) = f_new;
        grad_norm_history(end + 1) = grad_norm_new;

        % Update the iteration counter.
        iterations = k;

        %% 5. Update Current Values

        x = x_new;
        f_current = f_new;
        g_current = g_new;
        grad_norm = grad_norm_new;

    end

    %% 6. Final Convergence Check

    if grad_norm < tolerance
        converged = true;
    end

    %% 7. Prepare Results

    results.x_final = x;
    results.f_final = f_current;
    results.iterations = iterations;
    results.converged = converged;

    results.x_history = x_history;
    results.f_history = f_history;
    results.grad_norm_history = grad_norm_history;

    % Set an appropriate termination message.
    if converged
        results.exit_message = ...
            'Convergence achieved: gradient norm is below tolerance.';
    else
        results.exit_message = ...
            'Maximum number of iterations reached.';
    end

end
