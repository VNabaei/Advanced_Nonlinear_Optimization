function results = newton_method(f, grad_f, hess_f, x0, options)
% NEWTON_METHOD Classical multivariable Newton optimization method.
% ?? ??? ??????? ???? ???? ???????? ?????? ?????? ???? ?????
% Inputs:
%   f        : Objective function handle
%   grad_f   : Gradient function handle
%   hess_f   : Hessian function handle
%   x0       : Initial point
%   options  : Algorithm settings
%
% Output:
%   results  : Structure containing optimization results
%              and iteration history.

    %% 1. Initialization

    x = x0(:);

    tolerance = options.tolerance;
    max_iterations = options.max_iterations;

    iterations = 0;
    converged = false;

    f_current = f(x);
    g_current = grad_f(x);
    g_current = g_current(:);

    grad_norm = norm(g_current, 2);


    %% 2. Initialize Iteration History

    x_history = x;
    f_history = f_current;
    grad_norm_history = grad_norm;


    %% 3. Newton Iteration

    for k = 1:max_iterations

        % Check convergence.
        if grad_norm < tolerance
            converged = true;
            break;
        end

        % Evaluate Hessian.
        H = hess_f(x);

        % Solve the Newton system.
        if rcond(H) == 0
            error('NewtonMethod:SingularHessian','The Hessian matrix is singular.');
        end
    %?? ?????? ???????
        y = H \ g_current;

        if any(~isfinite(y))
            error('NewtonMethod:InvalidNewtonStep','The Newton step contains non-finite values.');
        end

        % Update the solution.
        x_new = x - y;

        % Evaluate objective and gradient.
        f_new = f(x_new);

        g_new = grad_f(x_new);
        g_new = g_new(:);

        grad_norm_new = norm(g_new, 2);

        % Update iteration history.
        x_history(:, end + 1) = x_new;
        f_history(end + 1) = f_new;
        grad_norm_history(end + 1) = grad_norm_new;

        % Update iteration count.
        iterations = k;

        % Update current values.
        x = x_new;
        f_current = f_new;
        g_current = g_new;
        grad_norm = grad_norm_new;

    end


    %% 4. Final Convergence Check

    if grad_norm < tolerance
        converged = true;
    end


    %% 5. Prepare Results

    results.x_final = x;
    results.f_final = f_current;

    results.iterations = iterations;
    results.converged = converged;

    results.x_history = x_history;
    results.f_history = f_history;
    results.grad_norm_history = grad_norm_history;


    %% 6. Set Exit Message
% ???? ???? ???? ? ???????
    if converged
        results.exit_message =  'Convergence achieved: gradient norm is below tolerance.';
    else
        results.exit_message ='Maximum number of iterations reached.';
    end

end