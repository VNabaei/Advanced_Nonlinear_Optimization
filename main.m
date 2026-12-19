
% MAIN Entry point for the Newton optimization project.

%% 1. Identify Project Root

project_dir = fileparts(mfilename('fullpath'));

%% 2. Add Project Root to MATLAB Path

addpath(project_dir);

%% 3. Configure Project

setup_project();

%% 4. Define Optimization Problem

problem = define_problem();

%% 5. Display Problem Information

fprintf('\n========================================\n');
fprintf('       Optimization Problem\n');
fprintf('========================================\n\n');

disp('Objective Function:');
disp(problem.f);

disp('Decision Variables:');
disp(problem.vars);

disp('Initial Point:');
disp(problem.x0);


%% 6. Run Newton Method

fprintf('\n========================================\n');
fprintf('       Running Newton Method\n');
fprintf('========================================\n');

results = newton_method_handler( ...
    problem.f, ...
    problem.vars, ...
    problem.x0);
