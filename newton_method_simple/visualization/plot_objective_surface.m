
function fig = plot_objective_surface(f_handle, results, analysis, options)
% PLOT_OBJECTIVE_SURFACE Visualize an objective function as a 3D surface.
%
% Inputs:
%   f_handle : Numeric function handle of the objective function.
%   results  : Optimization results structure.
%   analysis : Critical point analysis structure.
%   options  : Optional visualization settings.
%
% Output:
%   fig      : Handle to the generated figure.
%
% Required fields in results:
%   x_history
%   x_final
%   iterations
%   converged
%
% Optional fields in analysis:
%   critical_points
%   classifications
%
% Available options:
%   grid_size                : Number of grid points per axis.
%   padding_ratio            : Relative padding around plotted points.
%   show_iteration_numbers   : Display iteration numbers.
%   show_critical_labels     : Display critical point labels.
%   figure_visible           : 'on' or 'off'.
%
% MATLAB compatibility:
%   MATLAB R2018b or newer.

    %% 1. Validate Function Handle

    if ~isa(f_handle, 'function_handle')
        error('Visualization:InvalidFunctionHandle', ...
            'The objective function must be a function handle.');
    end


    %% 2. Validate Results Structure

    if ~isstruct(results) || ~isscalar(results)
        error('Visualization:InvalidResults', ...
            'Results must be a scalar structure.');
    end

    required_fields = {
        'x_history'
        'x_final'
        'iterations'
        'converged'
    };

    for k = 1:numel(required_fields)

        if ~isfield(results, required_fields{k})
            error('Visualization:MissingResultField', ...
                'Missing required result field: %s.', ...
                required_fields{k});
        end

    end


    %% 3. Validate Optimization History

    x_history = results.x_history;

    if ~isnumeric(x_history) || ...
            isempty(x_history) || ...
            size(x_history, 1) ~= 2 || ...
            ~isreal(x_history) || ...
            any(~isfinite(x_history(:)))

        error('Visualization:InvalidHistory', ...
            'Point history must be a finite real 2-by-N matrix.');
    end


    %% 4. Validate Final Point

    x_final = results.x_final;

    if ~isnumeric(x_final) || ...
            numel(x_final) ~= 2 || ...
            ~isreal(x_final) || ...
            any(~isfinite(x_final(:)))

        error('Visualization:InvalidFinalPoint', ...
            'Final point must contain two finite real values.');
    end

    x_final = x_final(:);


    %% 5. Validate Iteration Information

    if ~isnumeric(results.iterations) || ...
            ~isscalar(results.iterations) || ...
            ~isreal(results.iterations) || ...
            ~isfinite(results.iterations) || ...
            results.iterations < 0 || ...
            results.iterations ~= floor(results.iterations)

        error('Visualization:InvalidIterations', ...
            'Iteration count must be a nonnegative integer.');
    end

    if ~islogical(results.converged) || ...
            ~isscalar(results.converged)

        error('Visualization:InvalidConvergenceStatus', ...
            'Convergence status must be a logical scalar.');
    end


    %% 6. Validate Analysis Structure

    if isempty(analysis)
        analysis = struct();
    end

    if ~isstruct(analysis) || ~isscalar(analysis)
        error('Visualization:InvalidAnalysis', ...
            'Analysis must be a scalar structure.');
    end

    critical_points = zeros(0, 2);

    if isfield(analysis, 'critical_points') && ...
            ~isempty(analysis.critical_points)

        critical_points = analysis.critical_points;

        if ~isnumeric(critical_points) || ...
                size(critical_points, 2) ~= 2 || ...
                ~isreal(critical_points) || ...
                any(~isfinite(critical_points(:)))

            error('Visualization:InvalidCriticalPoints', ...
                'Critical points must be finite real N-by-2 values.');
        end

    end


    %% 7. Set Default Visualization Options

    default_options.grid_size = 100;
    default_options.padding_ratio = 0.15;
    default_options.show_iteration_numbers = true;
    default_options.show_critical_labels = true;
    default_options.figure_visible = 'on';


    %% 8. Validate and Complete Options

    if nargin < 4 || isempty(options)
        options = struct();
    end

    if ~isstruct(options) || ~isscalar(options)
        error('Visualization:InvalidOptions', ...
            'Visualization options must be a scalar structure.');
    end

    option_names = fieldnames(default_options);

    for k = 1:numel(option_names)

        field_name = option_names{k};

        if ~isfield(options, field_name) || isempty(options.(field_name))
            options.(field_name) = default_options.(field_name);
        end

    end


    % Validate grid size.
    if ~isnumeric(options.grid_size) || ...
            ~isscalar(options.grid_size) || ...
            ~isreal(options.grid_size) || ...
            ~isfinite(options.grid_size) || ...
            options.grid_size < 2 || ...
            options.grid_size ~= floor(options.grid_size)

        error('Visualization:InvalidGridSize', ...
            'Grid size must be an integer greater than or equal to 2.');
    end


    % Validate padding ratio.
    if ~isnumeric(options.padding_ratio) || ...
            ~isscalar(options.padding_ratio) || ...
            ~isreal(options.padding_ratio) || ...
            ~isfinite(options.padding_ratio) || ...
            options.padding_ratio < 0

        error('Visualization:InvalidPaddingRatio', ...
            'Padding ratio must be a nonnegative finite scalar.');
    end


    % Validate display options.
    if ~islogical(options.show_iteration_numbers) || ...
            ~isscalar(options.show_iteration_numbers)

        error('Visualization:InvalidDisplayOption', ...
            'show_iteration_numbers must be a logical scalar.');
    end

    if ~islogical(options.show_critical_labels) || ...
            ~isscalar(options.show_critical_labels)

        error('Visualization:InvalidDisplayOption', ...
            'show_critical_labels must be a logical scalar.');
    end


    % Validate figure visibility.
    if ~ischar(options.figure_visible) || ...
            ~any(strcmp(options.figure_visible, {'on', 'off'}))

        error('Visualization:InvalidFigureVisibility', ...
            'figure_visible must be either on or off.');
    end


    %% 9. Calculate Automatic Plot Range

    all_points = x_history.';

    all_points = [all_points; x_final.'];

    if ~isempty(critical_points)
        all_points = [all_points; critical_points];
    end

    x_min = min(all_points(:, 1));
    x_max = max(all_points(:, 1));

    y_min = min(all_points(:, 2));
    y_max = max(all_points(:, 2));


    % Calculate minimum ranges to avoid zero-width axes.
    x_range = x_max - x_min;
    y_range = y_max - y_min;

    if x_range == 0
        x_range = max(1, abs(x_min) * 0.1);
    end

    if y_range == 0
        y_range = max(1, abs(y_min) * 0.1);
    end


    % Add padding around the plotted points.
    x_padding = options.padding_ratio * x_range;
    y_padding = options.padding_ratio * y_range;

    x_limits = [x_min - x_padding, x_max + x_padding];
    y_limits = [y_min - y_padding, y_max + y_padding];


    %% 10. Generate Evaluation Grid

    x_values = linspace( ...
        x_limits(1), x_limits(2), options.grid_size);

    y_values = linspace( ...
        y_limits(1), y_limits(2), options.grid_size);

    [X, Y] = meshgrid(x_values, y_values);

    Z = NaN(size(X));


    %% 11. Evaluate Objective Function on the Grid

    for i = 1:size(X, 1)

        for j = 1:size(X, 2)

            try

                value = f_handle([X(i, j), Y(i, j)]);

                if isnumeric(value) && ...
                        isscalar(value) && ...
                        isreal(value) && ...
                        isfinite(value)

                    Z(i, j) = value;

                end

            catch

                % Invalid function evaluations remain NaN.

            end

        end

    end


    % Check whether the grid contains valid function values.
    if all(isnan(Z(:)))

        error('Visualization:InvalidFunctionEvaluation', ...
            'The objective function could not be evaluated on the grid.');
    end


    %% 12. Evaluate Optimization Path on the Surface

    path_values = NaN(1, size(x_history, 2));

    for k = 1:size(x_history, 2)

        try

            value = f_handle(x_history(:, k).');

            if isnumeric(value) && ...
                    isscalar(value) && ...
                    isreal(value) && ...
                    isfinite(value)

                path_values(k) = value;

            end

        catch

            error('Visualization:InvalidPathEvaluation', ...
                'The objective function could not be evaluated at history point %d.', ...
                k);

        end

    end


    %% 13. Evaluate Final Point

    try

        final_value = f_handle(x_final.');

    catch

        error('Visualization:InvalidFinalEvaluation', ...
            'The objective function could not be evaluated at the final point.');
    end

    if ~isnumeric(final_value) || ...
            ~isscalar(final_value) || ...
            ~isreal(final_value) || ...
            ~isfinite(final_value)

        error('Visualization:InvalidFinalEvaluation', ...
            'The final objective value must be a finite real scalar.');
    end


    %% 14. Evaluate Critical Points

    critical_values = NaN(size(critical_points, 1), 1);

    for k = 1:size(critical_points, 1)

        try

            value = f_handle(critical_points(k, :));

            if isnumeric(value) && ...
                    isscalar(value) && ...
                    isreal(value) && ...
                    isfinite(value)

                critical_values(k) = value;

            end

        catch

            % Invalid critical point evaluations remain NaN.

        end

    end


    %% 15. Create Figure

    fig = figure('Visible', options.figure_visible);

    hold on;


    %% 16. Plot Objective Function Surface

    surface_handle = surf(X, Y, Z);

    set(surface_handle, ...
        'FaceAlpha', 0.75, ...
        'EdgeColor', 'none', ...
        'DisplayName', 'Objective Function Surface');


    %% 17. Plot Optimization Path

    path_handle = plot3( ...
        x_history(1, :), ...
        x_history(2, :), ...
        path_values, ...
        'r-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 5, ...
        'MarkerFaceColor', 'r', ...
        'DisplayName', 'Optimization Path');


    %% 18. Display Iteration Numbers

    if options.show_iteration_numbers

        for k = 1:size(x_history, 2)

            if isfinite(path_values(k))

                text( ...
                    x_history(1, k), ...
                    x_history(2, k), ...
                    path_values(k), ...
                    sprintf('  %d', k - 1), ...
                    'FontSize', 8, ...
                    'Color', 'k');

            end

        end

    end


    %% 19. Plot Initial Point

    initial_handle = plot3( ...
        x_history(1, 1), ...
        x_history(2, 1), ...
        path_values(1), ...
        'gs', ...
        'MarkerSize', 9, ...
        'MarkerFaceColor', 'g', ...
        'DisplayName', 'Initial Point');


    %% 20. Plot Final Point

    if results.converged

        final_handle = plot3( ...
            x_final(1), ...
            x_final(2), ...
            final_value, ...
            'rp', ...
            'MarkerSize', 13, ...
            'MarkerFaceColor', 'r', ...
            'DisplayName', 'Final Point');

    else

        final_handle = plot3( ...
            x_final(1), ...
            x_final(2), ...
            final_value, ...
            'rp', ...
            'MarkerSize', 13, ...
            'MarkerFaceColor', 'none', ...
            'DisplayName', 'Final Point (Not Converged)');

    end


    %% 21. Plot Critical Points

    critical_handles = [];
    critical_labels = {};

    if ~isempty(critical_points)

        critical_types = cell(size(critical_points, 1), 1);

        % Read classification information if available.
        if isfield(analysis, 'classifications') && ...
                numel(analysis.classifications) == size(critical_points, 1)

            for k = 1:size(critical_points, 1)

                critical_types{k} = ...
                    analysis.classifications(k).type;

            end

        else

            for k = 1:size(critical_points, 1)

                critical_types{k} = 'unclassified';

            end

        end


        % Define marker styles for different critical point types.
        critical_type_names = {
            'local_minimum'
            'local_maximum'
            'saddle_point'
            'inconclusive'
            'unclassified'
            'classification_failed'
        };

        critical_markers = {
            'v'
            '^'
            'd'
            'x'
            'o'
            '+'
        };

        critical_colors = {
            'm'
            'c'
            'k'
            'y'
            'k'
            'r'
        };


        % Plot each critical point.
        for k = 1:size(critical_points, 1)

            if ~isfinite(critical_values(k))
                continue;
            end

            current_type = critical_types{k};

            type_index = find( ...
                strcmp(critical_type_names, current_type), 1);

            if isempty(type_index)

                marker = 'o';
                marker_color = 'k';

            else

                marker = critical_markers{type_index};
                marker_color = critical_colors{type_index};

            end


            % Create legend entry for each critical point.
            current_handle = plot3( ...
                critical_points(k, 1), ...
                critical_points(k, 2), ...
                critical_values(k), ...
                marker, ...
                'Color', marker_color, ...
                'MarkerSize', 10, ...
                'LineWidth', 1.8);

            critical_handles = [critical_handles; current_handle];

            critical_labels{end + 1} = ...
                strrep(current_type, '_', ' ');


            % Display classification label.
            if options.show_critical_labels

                text( ...
                    critical_points(k, 1), ...
                    critical_points(k, 2), ...
                    critical_values(k), ...
                    ['  ' strrep(current_type, '_', ' ')], ...
                    'FontSize', 8, ...
                    'Color', marker_color);

            end

        end

    end


    %% 22. Format Figure

    xlabel('x_1', 'FontSize', 11);
    ylabel('x_2', 'FontSize', 11);
    zlabel('f(x_1, x_2)', 'FontSize', 11);

    title('Objective Function Surface and Optimization Path', ...
        'FontSize', 12);

    xlim(x_limits);
    ylim(y_limits);

    grid on;
    box on;

    view(45, 30);

    colorbar;

    hold off;


 %% 23. Create Legend

legend_handles = [
    surface_handle
    path_handle
    initial_handle
    final_handle
];

legend_labels = {
    'Objective Function Surface'
    'Optimization Path'
    'Initial Point'
    'Final Point'
};

% Append critical point handles and labels.
if ~isempty(critical_handles)

    legend_handles = [
        legend_handles
        critical_handles(:)
    ];

    legend_labels = [
        legend_labels
        critical_labels(:)
    ];

end

legend(legend_handles, legend_labels, ...
    'Location', 'best');

end
