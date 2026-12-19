
function analysis = find_critical_points(f_symbolic, vars)
% FIND_CRITICAL_POINTS Find real critical points of a symbolic function.
%
% Inputs:
%   f_symbolic : Symbolic scalar objective function
%   vars       : Two symbolic variables
%
% Output:
%   analysis   : Structure containing critical point information
%
% Fields:
%   critical_points    : Numeric matrix; each row is a critical point
%   jacobian           : Symbolic jacobian
%   symbolic_solutions : Symbolic solutions returned by solve
%   status             : Analysis status
%   message            : Description of the analysis result

    %% 1. Initialize Output

    analysis.critical_points = zeros(0, 2);
    analysis.jacobian = sym([]);
    analysis.symbolic_solutions = struct();
    analysis.status = 'failed';
    analysis.message = 'Critical point analysis has not been completed.';


    %% 2. Validate Basic Inputs

    if ~isa(f_symbolic, 'sym') || ~isscalar(f_symbolic)
        error('NewtonMethod:InvalidObjective', ...
            'The objective function must be a symbolic scalar.');
    end

    if ~isa(vars, 'sym') || numel(vars) ~= 2
        error('NewtonMethod:InvalidVariables', ...
            'Exactly two symbolic variables are required.');
    end

    vars = vars(:).';

    if isequal(vars(1), vars(2))
        error('NewtonMethod:InvalidVariables', ...
            'The symbolic variables must be distinct.');
    end


    %% 3. Compute Symbolic Gradient

    jacobian_symbolic = jacobian(f_symbolic, vars).';

    analysis.jacobian = jacobian_symbolic;


    %% 4. Construct the Critical Point Equations

    equations = jacobian_symbolic == 0;


    %% 5. Solve the Symbolic System

    try

        %[solution_x, solution_y] = solve(equations, vars);
        [solution_x, solution_y, parameters, conditions] = ...
        solve(equations, vars, 'ReturnConditions', true);

    catch ME

        analysis.status = 'failed';
        analysis.message = sprintf( ...
            'Symbolic solver failed: %s', ME.message);

        return;

    end

    analysis.symbolic_solutions.x = solution_x;
    analysis.symbolic_solutions.y = solution_y;
    analysis.symbolic_solutions.parameters = parameters;
    analysis.symbolic_solutions.conditions = conditions;

    %% 6. Check for Empty Solutions

    if isempty(solution_x) || isempty(solution_y)

        analysis.status = 'no_real_solution';
        analysis.message = ...
            'No real critical points were found.';

        return;

    end


    %% 7. Check Solution Dimensions

    if numel(solution_x) ~= numel(solution_y)

        analysis.status = 'incomplete';
        analysis.message = ...
            'The symbolic solver returned inconsistent solution dimensions.';

        return;

    end


    %% 8. Detect Parameterized Solutions
%% 8. Detect Parameterized Solutions

if ~isempty(parameters)

    analysis.status = 'infinite_solutions';
    analysis.message = ...
        'The critical point set contains free parameters.';

    return;

end


    %% 9. Extract Real Finite Solutions

    critical_points = zeros(0, 2);

    for k = 1:numel(solution_x)

        try

            point = double([solution_x(k), solution_y(k)]);

        catch

            analysis.status = 'incomplete';
            analysis.message = ...
                'Some symbolic solutions could not be converted to numeric values.';

            return;

        end

        if ~isreal(point) || any(~isfinite(point))

            continue;

        end

        critical_points(end + 1, :) = point;

    end


    %% 10. Remove Duplicate Solutions

    if ~isempty(critical_points)
        critical_points = unique(critical_points, 'rows');
    end

    analysis.critical_points = critical_points;


    %% 11. Set Final Analysis Status

    if isempty(critical_points)

        analysis.status = 'no_real_solution';
        analysis.message = ...
            'The system has no finite real critical points.';

    else

        analysis.status = 'success';
        analysis.message = ...
            'Real critical points were successfully identified.';

    end

end
