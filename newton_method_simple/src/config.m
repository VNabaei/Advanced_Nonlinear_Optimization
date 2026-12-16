
function config = config()
% CONFIG Define fixed settings for Newton Method Simple.
%
% These settings are internal and cannot be modified by the user
% in the current version.

    %% Algorithm Settings

    config.algorithm.tolerance = 1e-3;
    config.algorithm.max_iterations = 200;

    %% Execution Settings

    config.execution.verbose = true;

    %% Future Development
    % TODO: Allow users to customize algorithm settings
    % in future versions.

end
