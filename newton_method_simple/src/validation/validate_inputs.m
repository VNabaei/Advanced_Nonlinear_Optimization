
function validate_inputs(f_symbolic, vars, x0)
% VALIDATE_INPUTS Validate the problem definition for Newton Method.
%
% Inputs:
%   f_symbolic : Symbolic scalar objective function
%   vars       : Two distinct symbolic variables
%   x0         : Initial point containing two finite real values

    %% 1. Validate Objective Function

    if ~isa(f_symbolic, 'sym')
        error('NewtonMethod:InvalidObjective', ...
            'The objective function must be a symbolic expression.');
    end

    if ~isscalar(f_symbolic)
        error('NewtonMethod:InvalidObjective', ...
            'The objective function must be scalar.');
    end


    %% 2. Validate Symbolic Variables

    if ~isa(vars, 'sym')
        error('NewtonMethod:InvalidVariables', ...
            'The variables must be symbolic.');
    end

    if numel(vars) ~= 2
        error('NewtonMethod:InvalidVariables', ...
            'Exactly two symbolic variables are required.');
    end

    vars = vars(:);

    if numel(unique(vars)) ~= 2
        error('NewtonMethod:InvalidVariables', ...
            'The symbolic variables must be distinct.');
    end


  %% 3. Validate Objective Function Variables

objective_vars = symvar(char(f_symbolic));

variable_names = cell(numel(vars), 1);

for k = 1:numel(vars)
    variable_names{k} = char(vars(k));
end

for k = 1:numel(objective_vars)

    if ~any(strcmp(objective_vars{k}, variable_names))
        error('NewtonMethod:UndefinedVariable', ...
            'The objective function contains an undefined variable.');
    end

end

    %% 4. Validate Initial Point

    if ~isnumeric(x0) || numel(x0) ~= 2
        error('NewtonMethod:InvalidInitialPoint', ...
            'The initial point must contain exactly two numeric values.');
    end

    if ~isreal(x0) || any(~isfinite(x0(:)))
        error('NewtonMethod:InvalidInitialPoint', ...
            'The initial point must contain finite real values.');
    end

end
