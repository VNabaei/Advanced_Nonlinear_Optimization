
function analysis = classify_critical_points(analysis, hessian_symbolic, vars)
% CLASSIFY_CRITICAL_POINTS Classify critical points using the Hessian test.
%
% Inputs:
%   analysis         : Output structure of find_critical_points
%   hessian_symbolic : Symbolic Hessian matrix (2-by-2)
%   vars             : Two symbolic variables
%
% Output:
%   analysis         : Updated analysis structure
%
% Additional output fields:
%   classifications
%   classification_status
%   classification_message

    %% 1. Validate Analysis Structure

    if ~isstruct(analysis) || ~isscalar(analysis) || ...
            ~isfield(analysis, 'status') || ...
            ~isfield(analysis, 'critical_points')

        error('NewtonMethod:InvalidAnalysis', ...
            'A valid critical point analysis structure is required.');
    end


    %% 2. Initialize Classification Output

    empty_classification = struct( ...
        'point', [], ...
        'hessian', [], ...
        'determinant', [], ...
        'type', '', ...
        'message', '');

    analysis.classifications = repmat(empty_classification, 0, 1);

    analysis.classification_status = 'failed';

    analysis.classification_message = ...
        'Critical point classification has not been completed.';


    %% 3. Validate Hessian

    if ~isa(hessian_symbolic, 'sym') || ...
            ~isequal(size(hessian_symbolic), [2, 2])

        error('NewtonMethod:InvalidHessian', ...
            'The symbolic Hessian must be a 2-by-2 matrix.');
    end


    %% 4. Validate Variables

    if ~isa(vars, 'sym') || numel(vars) ~= 2

        error('NewtonMethod:InvalidVariables', ...
            'Exactly two symbolic variables are required.');
    end

    vars = vars(:).';

    if isequal(vars(1), vars(2))

        error('NewtonMethod:InvalidVariables', ...
            'The symbolic variables must be distinct.');
    end


    %% 5. Check Critical Point Analysis Status

    if strcmp(analysis.status, 'infinite_solutions') || ...
            strcmp(analysis.status, 'no_real_solution')

        analysis.classification_status = 'not_applicable';

        analysis.classification_message = ...
            'Classification requires finite real critical points.';

        return;

    elseif ~strcmp(analysis.status, 'success')

        analysis.classification_status = 'failed';

        analysis.classification_message = ...
            'Critical point analysis was not successful.';

        return;

    end


    %% 6. Validate Critical Points

    critical_points = analysis.critical_points;

    if isempty(critical_points)

        analysis.classification_status = 'not_applicable';

        analysis.classification_message = ...
            'No critical points are available for classification.';

        return;

    end

    if ~isnumeric(critical_points) || ...
            size(critical_points, 2) ~= 2 || ...
            ~isreal(critical_points) || ...
            any(~isfinite(critical_points(:)))

        error('NewtonMethod:InvalidCriticalPoints', ...
            'Critical points must be finite real numeric rows.');
    end


    %% 7. Set Classification Tolerance

    classification_tolerance = 1e-10;

    number_of_points = size(critical_points, 1);

    classifications = repmat( ...
        empty_classification, number_of_points, 1);

    number_of_failures = 0;


    %% 8. Classify Each Critical Point

    for k = 1:number_of_points

        point = critical_points(k, :).';

        classifications(k).point = point;

        try

            % Evaluate the symbolic Hessian.
            hessian_at_point = subs( ...
                hessian_symbolic, vars, point.');

            hessian_numeric = double(hessian_at_point);

            % Validate the evaluated Hessian.
            if ~isequal(size(hessian_numeric), [2, 2]) || ...
                    ~isreal(hessian_numeric) || ...
                    any(~isfinite(hessian_numeric(:)))

                error('NewtonMethod:InvalidEvaluatedHessian', ...
                    'The evaluated Hessian is not finite and real.');

            end

            % Store the evaluated Hessian.
            classifications(k).hessian = hessian_numeric;

            % Calculate the Hessian determinant.
            determinant_value = det(hessian_numeric);

            classifications(k).determinant = determinant_value;


            %% Apply the Second Derivative Test

            if determinant_value > classification_tolerance

                if hessian_numeric(1, 1) > classification_tolerance

                    classifications(k).type = 'local_minimum';

                    classifications(k).message = ...
                        'The point is a local minimum.';

                elseif hessian_numeric(1, 1) < -classification_tolerance

                    classifications(k).type = 'local_maximum';

                    classifications(k).message = ...
                        'The point is a local maximum.';

                else

                    classifications(k).type = 'inconclusive';

                    classifications(k).message = ...
                        'The Hessian test is numerically inconclusive.';

                end

            elseif determinant_value < -classification_tolerance

                classifications(k).type = 'saddle_point';

                classifications(k).message = ...
                    'The point is a saddle point.';

            else

                classifications(k).type = 'inconclusive';

                classifications(k).message = ...
                    'The Hessian determinant is numerically zero.';

            end

        catch ME

            number_of_failures = number_of_failures + 1;

            classifications(k).type = 'classification_failed';

            classifications(k).message = ME.message;

        end

    end


    %% 9. Store Classification Results

    analysis.classifications = classifications;


    %% 10. Set Overall Classification Status

    if number_of_failures == 0

        analysis.classification_status = 'success';

        analysis.classification_message = ...
            'All critical points were processed successfully.';

    elseif number_of_failures < number_of_points

        analysis.classification_status = 'partial';

        analysis.classification_message = ...
            'Some critical points could not be classified.';

    else

        analysis.classification_status = 'failed';

        analysis.classification_message = ...
            'None of the critical points could be classified.';

    end

end
