function [f_handle, grad_handle, hess_handle, derivatives] = ...
    compute_derivatives(f_symbolic, vars)
% COMPUTE_DERIVATIVES Compute symbolic derivatives and create function handles.
%
% Inputs:
%   f_symbolic : Symbolic objective function
%   vars       : Symbolic variables (two variables)
%
% Outputs:
%   f_handle    : Objective function handle
%   grad_handle : Gradient function handle
%   hess_handle : Hessian function handle
%   derivatives : Structure containing symbolic derivatives

    %% 1. Prepare Variables

    % Ensure that the variables are represented as a row vector.
    vars = vars(:).';

    %% 2. Compute Symbolic Derivatives

    % Compute the symbolic gradient.
    gradient_symbolic = gradient(f_symbolic, vars);

    % Compute the symbolic Hessian matrix.
    hessian_symbolic = jacobian(gradient_symbolic, vars);

    %% 3. Generate Raw Function Handles

    % Convert symbolic expressions into function handles.
    f_raw = matlabFunction(f_symbolic, 'Vars', {vars});

    grad_raw = matlabFunction(gradient_symbolic, 'Vars', {vars});

    hess_raw = matlabFunction(hessian_symbolic, 'Vars', {vars});

    %% 4. Create Standardized Function Handles

    % Accept column vectors as inputs.
    f_handle = @(x) f_raw(x(:).');

    % Return the gradient as a column vector.
    grad_handle = @(x) reshape(grad_raw(x(:).'), [], 1);

    % Return the Hessian as a 2-by-2 matrix.
    hess_handle = @(x) reshape(hess_raw(x(:).'), 2, 2);

    %% 5. Store Symbolic Expressions

    derivatives.objective = f_symbolic;
    derivatives.gradient = gradient_symbolic;
    derivatives.hessian = hessian_symbolic;

end