
function setup_project()
% SETUP_PROJECT Prepare the MATLAB environment for Newton Method.
%
% This function:
%   1. Identifies the repository root directory.
%   2. Checks MATLAB version compatibility.
%   3. Verifies Symbolic Math Toolbox availability and license.
%   4. Checks Symbolic Math Toolbox function paths.
%   5. Adds required project directories to MATLAB path.
%   6. Verifies symbolic differentiation and function generation.
%
% Requirements:
%   - MATLAB R2018b or newer.
%   - Symbolic Math Toolbox with a valid license.
    
%??? ??????? ???? ? ??? ?????? ??????? 
    restoredefaultpath
    rehash toolboxcache
    %clear classes
    %clear functions

    fprintf('\n========================================\n');
    fprintf('       Newton Method - Project Setup\n');
    fprintf('========================================\n\n');

    %% 1. Identify Repository Root

    project_root = fileparts(mfilename('fullpath'));
    %?? ???? ?????
    if isempty(project_root)
        error('Setup:ProjectRootNotFound','Could not identify the repository root directory.');
    end
    
    fprintf('[1/6] Repository root identified:\n%s\n\n', project_root);

    %% 2. Check MATLAB Version

    current_version = version('-release');
     %?? ???? ??????(??????)
    if verLessThan('matlab', '9.5')
        error('Setup:UnsupportedMATLABVersion', ['MATLAB R2018b or newer is required. ' 'Current version: %s'], current_version);
    end

    fprintf('[2/6] MATLAB version check passed: %s\n\n', current_version);

    %% 3. Verify Symbolic Math Toolbox License

    fprintf('[3/6] Checking Symbolic Math Toolbox...\n');
    % ?? ???????? ???? ???? ???? ????? ??????? ???
    if ~license('test', 'Symbolic_Toolbox')
        error('Setup:MissingSymbolicLicense',   'A valid Symbolic Math Toolbox license is required.');
    end

    symbolic_root = fullfile(matlabroot,  'toolbox', 'symbolic', 'symbolic');
    
    %?? ??? ??? ? ???? ?????
    if ~isfolder(symbolic_root)
        error('Setup:SymbolicToolboxNotFound','Symbolic Math Toolbox directory was not found:\n%s', symbolic_root);
    end

    fprintf('       Symbolic Math Toolbox license is available.\n');


    %% 4. Verify Symbolic Function Paths
% ?? ???? ???? ????? ???? ???? ?? ???????? (?????) MathToolbox

    fprintf('[4/6] Checking Symbolic Math Toolbox function paths...\n');

    required_functions = {
        'syms'
        'sym'
        'sympref'
        'matlabFunction'
        'mupadmex'
    };

    for k = 1:numel(required_functions)

        function_name = required_functions{k};
        function_path = which(function_name);

        if isempty(function_path)
            error('Setup:MissingSymbolicFunction', 'Required function "%s" was not found.',function_name);
        end

        if ~strncmpi(function_path,  [symbolic_root filesep], length(symbolic_root) + 1)

            error('Setup:SymbolicPathConflict', ...
                ['Incorrect path detected for "%s".\n' ...
                 'Expected directory:\n%s\n' ...
                 'Actual location:\n%s'], ...
                function_name, symbolic_root, function_path);

        end

    end

    % Check the symbolic jacobian method separately.

    symbolic_jacobian_path =  fullfile(symbolic_root, '@sym', 'jacobian.m');

    if ~isfile(symbolic_jacobian_path)
        error('Setup:MissingSymbolicJacobian', ...
            'Symbolic jacobian method was not found:\n%s', ...
            symbolic_jacobian_path);
    end

    fprintf('       Symbolic function paths are correct.\n\n');

    %% 5. Configure Project Path

% ???? ???? ????? ?????? ???? ??????

    required_directories = {
        fullfile(project_root, 'newton_method_simple', 'src')
        fullfile(project_root, 'newton_method_simple', 'visualization')
        fullfile(project_root, 'newton_method_simple', 'reporting')
    };

    for k = 1:numel(required_directories)

        current_directory = required_directories{k};

        if ~isfolder(current_directory)
            error('Setup:MissingProjectDirectory', ...
                'Required directory not found: %s', ...
                current_directory);
        end

        addpath(genpath(current_directory));

    end

    fprintf('[5/6] Required project directories added to MATLAB path.\n\n');

    %% 6. Verify Symbolic Differentiation and Function Generation
%-------------------------------------------------------------------------------
%
%???? ?? ???? ???? ??? ?? ????? ???????? ??? ??? ?? ???? ??????
%
%--------------------------------------------------------------------------------

%     try
% 
%         % Define symbolic variables.
% 
%         syms setup_x setup_y
% 
%         test_vars = [setup_x, setup_y];
% 
%         % Define a test objective function.
% 
%         test_function = setup_x^2 + setup_y^2;
% 
%         % Compute symbolic gradient and Hessian.
% 
%         test_gradient = jacobian(test_function, test_vars).';
% 
%         test_hessian = jacobian(test_gradient, test_vars);
% 
%         % Generate numerical function handles.
% 
%         f_raw = matlabFunction(test_function, ...
%             'Vars', {test_vars});
% 
%         grad_raw = matlabFunction(test_gradient, ...
%             'Vars', {test_vars});
% 
%         hess_raw = matlabFunction(test_hessian, ...
%             'Vars', {test_vars});
% 
%         % Evaluate generated functions.
% 
%         test_point = [1, 2];
% 
%         actual_f = f_raw(test_point);
%         actual_gradient = reshape(grad_raw(test_point), [], 1);
%         actual_hessian = reshape(hess_raw(test_point), 2, 2);
% 
%         % Define expected results.
% 
%         expected_f = 5;
%         expected_gradient = [2; 4];
%         expected_hessian = [2, 0; 0, 2];
% 
%     catch ME
% 
%         error('Setup:SymbolicInitializationFailed', ...
%             ['Symbolic Math Toolbox verification failed.\n' ...
%              'Original error: %s'], ME.message);
% 
%     end

    % Compare actual and expected results.

    %tolerance = 1e-10;

    %if abs(double(actual_f) - expected_f) > tolerance || ...
       %any(abs(double(actual_gradient(:)) - expected_gradient(:)) > tolerance) || ...
       %any(abs(double(actual_hessian(:)) - expected_hessian(:)) > tolerance)

        %error('Setup:SymbolicVerificationFailed', ...
           % 'Symbolic differentiation returned unexpected results.');

    %end

  % fprintf('[6/6] Symbolic differentiation and function generation passed.\n');

    fprintf('\n========================================\n');
   
    fprintf('   Project setup completed successfully!\n');

     fprintf(' Step [1 to 5] is passed (not 6) \n');

    fprintf('========================================\n\n');


end
