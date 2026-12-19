
function [saved_files, save_errors] = ...
    save_figures(figures, figure_names, output_dir)
% SAVE_FIGURES Save generated figures and close them.
%
% Inputs:
%   figures      : Cell array of figure handles.
%   figure_names : Cell array of file names without extensions.
%   output_dir   : Existing output directory.
%
% Outputs:
%   saved_files  : Structure containing saved figure paths.
%   save_errors  : Cell array containing saving errors.
%
% MATLAB compatibility:
%   MATLAB R2018b or newer.

    %% 1. Validate Inputs

    if ~iscell(figures) || ~iscell(figure_names)

        error('Reporting:InvalidFigureInputs', ...
            'Figures and figure names must be cell arrays.');

    end

    if numel(figures) ~= numel(figure_names)

        error('Reporting:FigureCountMismatch', ...
            'Figures and figure names must have equal lengths.');

    end

    if ~ischar(output_dir) || isempty(output_dir)

        error('Reporting:InvalidOutputDirectory', ...
            'Output directory must be a nonempty character vector.');

    end

    if ~exist(output_dir, 'dir')

        error('Reporting:MissingOutputDirectory', ...
            'Output directory does not exist: %s', output_dir);

    end


    %% 2. Initialize Outputs

    saved_files = struct();
    save_errors = {};


    %% 3. Save Figures

    for k = 1:numel(figures)

        current_figure = figures{k};
        current_name = figure_names{k};

        if ~ischar(current_name) || isempty(current_name)

            save_errors{end + 1} = ...
                sprintf('Invalid figure name at index %d.', k);

            continue;

        end

        if ~isvarname(current_name)

            save_errors{end + 1} = ...
                sprintf('Invalid figure name: %s.', current_name);

            continue;

        end

        if isempty(current_figure) || ~ishandle(current_figure)

            save_errors{end + 1} = ...
                sprintf('Invalid figure handle: %s.', current_name);

            continue;

        end


        file_path = fullfile( ...
            output_dir, [current_name '.png']);


        try

            saveas(current_figure, file_path);

            saved_files.(current_name) = file_path;

        catch ME

            saved_files.(current_name) = '';

            save_errors{end + 1} = ...
                sprintf('%s: %s', current_name, ME.message);

        end


        %% Close Current Figure

       % if ishandle(current_figure)

            %close(current_figure);

        %end

    end

end
