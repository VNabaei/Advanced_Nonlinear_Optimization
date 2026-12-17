
function fig = plot_convergence(results, options)
% PLOT_CONVERGENCE Visualize the convergence history of an optimization algorithm.
%
%   fig = plot_convergence(results)
%   fig = plot_convergence(results, options)
%
% Inputs:
%   results - Structure containing:
%       f_history          Objective function values
%       grad_norm_history  Gradient norm values
%       iterations         Number of iterations
%       converged          Convergence status
%
%   options - Optional structure containing:
%       figure_visible     'on' or 'off' (default: 'on')
%
% Output:
%   fig - Figure handle
%
% Notes:
%   - The objective function history is plotted using a linear scale.
%   - The gradient norm history is plotted using a logarithmic scale.
%   - Zero gradient norms are replaced by a small positive display value
%     because logarithmic plots cannot display zero.
%   - Saving figures is handled by the Reporting module.

    %% 1. Validate Results

    if nargin < 1 || ~isstruct(results)
        error('PlotConvergence:InvalidResults', ...
            'The results input must be a structure.');
    end

    required_fields = {
        'f_history'
        'grad_norm_history'
        'iterations'
        'converged'
    };

    for k = 1:numel(required_fields)

        if ~isfield(results, required_fields{k})
            error('PlotConvergence:MissingField', ...
                'Missing results field: %s', ...
                required_fields{k});
        end

    end

    %% 2. Validate Options

    if nargin < 2 || isempty(options)
        options = struct();
    end

    if ~isstruct(options)
        error('PlotConvergence:InvalidOptions', ...
            'Options must be a structure.');
    end

    if ~isfield(options, 'figure_visible')
        options.figure_visible = 'on';
    end

    if ~ischar(options.figure_visible) || ...
            ~any(strcmp(options.figure_visible, {'on', 'off'}))

        error('PlotConvergence:InvalidVisibility', ...
            'figure_visible must be either ''on'' or ''off''.');

    end

    %% 3. Extract History Data

    f_history = results.f_history(:).';
    grad_norm_history = results.grad_norm_history(:).';

    iterations = results.iterations;
    converged = results.converged;

    %% 4. Validate History Data

    if isempty(f_history) || isempty(grad_norm_history)

        error('PlotConvergence:EmptyHistory', ...
            'History vectors must not be empty.');

    end

    if numel(f_history) ~= numel(grad_norm_history)

        error('PlotConvergence:HistorySizeMismatch', ...
            'Objective and gradient histories must have equal lengths.');

    end

    if ~isnumeric(f_history) || ...
            ~isreal(f_history) || ...
            any(~isfinite(f_history))

        error('PlotConvergence:InvalidObjectiveHistory', ...
            'Objective history must contain finite real values.');

    end

    if ~isnumeric(grad_norm_history) || ...
            ~isreal(grad_norm_history) || ...
            any(~isfinite(grad_norm_history)) || ...
            any(grad_norm_history < 0)

        error('PlotConvergence:InvalidGradientHistory', ...
            'Gradient norm history must contain finite non-negative values.');

    end

    if ~isnumeric(iterations) || ...
            ~isscalar(iterations) || ...
            ~isfinite(iterations) || ...
            iterations < 0 || ...
            iterations ~= floor(iterations)

        error('PlotConvergence:InvalidIterations', ...
            'Iterations must be a non-negative integer.');

    end

    if ~islogical(converged) || ~isscalar(converged)

        error('PlotConvergence:InvalidConvergenceStatus', ...
            'Converged must be a logical scalar.');

    end

    if numel(f_history) ~= iterations + 1

        error('PlotConvergence:InconsistentIterations', ...
            'History length must equal iterations + 1.');

    end

    %% 5. Generate Iteration Indices

    iteration_indices = 0:iterations;

    %% 6. Prepare Gradient Norm for Logarithmic Plot

    display_gradient_norm = grad_norm_history;

    positive_values = grad_norm_history(grad_norm_history > 0);

    if isempty(positive_values)

        display_floor = eps;

    else

        display_floor = min(positive_values) * 0.1;

    end

    display_gradient_norm(display_gradient_norm == 0) = display_floor;

    %% 7. Determine Convergence Status

    if converged
        convergence_status = 'Converged';
    else
        convergence_status = 'Not Converged';
    end

    %% 8. Create Figure

    fig = figure( ...
        'Name', sprintf( ...
            'Convergence History | %s | Iterations: %d', ...
            convergence_status, iterations), ...
        'NumberTitle', 'off', ...
        'Color', 'w', ...
        'Visible', options.figure_visible);

    %% 9. Plot Objective Function History

    subplot(2, 1, 1);

    plot(iteration_indices, f_history, ...
        '-o', ...
        'LineWidth', 1.5, ...
        'MarkerSize', 5);

    grid on;
    box on;

    xlabel('Iteration');
    ylabel('f(x_k)');

    title('Objective Function Value');

    xlim([0, max(1, iterations)]);

    %% 10. Plot Gradient Norm History

    subplot(2, 1, 2);

    semilogy(iteration_indices, display_gradient_norm, ...
        '-o', ...
        'LineWidth', 1.5, ...
        'MarkerSize', 5);

    grid on;
    box on;

    xlabel('Iteration');
    ylabel('||\nabla f(x_k)||_2');

    title('Gradient Norm');

    xlim([0, max(1, iterations)]);

    %% 11. Add Convergence Information

    annotation(fig, 'textbox', ...
        [0.15, 0.005, 0.7, 0.045], ...
        'String', sprintf( ...
            'Status: %s    |    Iterations: %d    |    Final Gradient Norm: %.4e', ...
            convergence_status, ...
            iterations, ...
            grad_norm_history(end)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'EdgeColor', 'none', ...
        'FontSize', 9);

end
