syms x y

vars = [x, y];

f = x^2 + y^2;

f_handle = matlabFunction(f, 'Vars', {vars});

analysis = find_critical_points(f, vars);

H = jacobian(jacobian(f, vars).', vars);

analysis = classify_critical_points(analysis, H, vars);

results.x_history = [
    4, 2, 1, 0;
    3, 1, 0.5, 0
];

results.x_final = [0; 0];
results.iterations = 3;
results.converged = true;

%-------
options = struct();

% Plot contour.
fig = plot_contour(f_handle, results, analysis, options);