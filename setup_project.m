
function setup_project()
% SETUP_PROJECT Prepare the MATLAB environment for Newton Method.
%
% This function:
%   1. Identifies the repository root directory.
%   2. Checks MATLAB version compatibility.
%   3. Checks Symbolic Math Toolbox availability.
%   4. Adds the required project directories to MATLAB path.
%   5. Verifies symbolic differentiation functionality.
%
% Usage:
%   Run setup_project before executing main.m.
%
% Requirements:
%   - MATLAB R2018b or newer.
%   - Symbolic Math Toolbox with a valid license.

    fprintf('\n========================================\n');
    fprintf('       Newton Method - Project Setup\n');
    fprintf('========================================\n\n');

    %% 1. Identify Repository Root

    project_root = fileparts(mfilename('fullpath'));

    if isempty(project_root)
        error('Setup:ProjectRootNotFound', ...
            'Could not identify the repository root directory.');
    end

    fprintf('[1/4] Repository root identified:\n%s\n\n', ...
        project_root);

    %% 2. Check MATLAB Version

    current_version = version('-release');

    if verLessThan('matlab', '9.5')
        error('Setup:UnsupportedMATLABVersion', ...
            ['MATLAB R2018b or newer is required. ' ...
             'Current version: %s'], current_version);
    end

    fprintf('[2/4] MATLAB version check passed: %s\n\n', ...
        current_version);

    %% 3. Check Symbolic Math Toolbox

    toolbox_info = ver('symbolic');

    if isempty(toolbox_info)
        error('Setup:MissingSymbolicToolbox', ...
            'Symbolic Math Toolbox is not installed.');
    end

    if ~license('test', 'Symbolic_Toolbox')
        error('Setup:MissingSymbolicLicense', ...
            'A valid Symbolic Math Toolbox license is required.');
    end

    fprintf('[3/4] Symbolic Math Toolbox check passed.\n');
    fprintf('       Toolbox version: %s\n\n', ...
        toolbox_info.Version);

    %% 4. Configure Project Path

    required_directories = {
        fullfile(project_root, 'newton_method_simple', 'src')
        fullfile(project_root, 'newton_method_simple', 'visualization')
        fullfile(project_root, 'newton_method_simple', 'reporting')
    };

    for k = 1:numel(required_directories)

        if ~isfolder(required_directories{k})
            error('Setup:MissingProjectDirectory', ...
                'Required directory not found: %s', ...
                required_directories{k});
        end

        addpath(genpath(required_directories{k}));
    end

    fprintf('[4/4] Required project directories added to MATLAB path.\n');

    %% 5. Verify Symbolic Functionality

    try
        syms x y

        test_function = x^2 + y^2;
        test_gradient = jacobian(test_function, [x, y]);

        expected_gradient = [2*x, 2*y];

        if ~isequal(test_gradient, expected_gradient)
            error('Setup:SymbolicVerificationFailed', ...
                'Symbolic differentiation returned an unexpected result.');
        end

    catch ME
        error('Setup:SymbolicInitializationFailed', ...
            ['Symbolic Math Toolbox could not be initialized.\n' ...
             'Please check your MATLAB installation and toolbox paths.\n' ...
             'Original error: %s'], ME.message);
    end

    fprintf('\n========================================\n');
    fprintf('   Project setup completed successfully!\n');
    fprintf('========================================\n\n');

    fprintf('You can now run main.m.\n\n');

end
