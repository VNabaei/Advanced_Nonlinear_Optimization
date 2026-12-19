
function problem = define_problem()
% DEFINE_PROBLEM Define the optimization problem.

    %% Symbolic Variables

    syms x y

    %% Objective Function

    problem.f = x^4 - 2*x^2 + y^2;

    %% Decision Variables

    problem.vars = [x, y];

    %% Initial Point

    problem.x0 = [-0.75; 0];

end
