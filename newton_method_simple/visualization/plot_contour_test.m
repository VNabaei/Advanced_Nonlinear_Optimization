syms x y

vars = [x, y];

f = x^2 + y^2;

% Compute numerical function handle.
f_handle = matlabFunction(f, 'Vars', {vars});

% Find critical points.
analysis = find_critical_points(f, vars);

% Compute symbolic Hessian.
H = jacobian(jacobian(f, vars).', vars);

% Classify critical points.
analysis = classify_critical_points(analysis, H, vars);

% Define optimization results.
results.x_history = [
    4, 2, 1, 0;
    3, 1, 0.5, 0
];

results.x_final = [0; 0];
results.iterations = 3;
results.converged = true;

% Define visualization options.
options = struct();

% Plot contour.
fig = plot_contour(f_handle, results, analysis, options);