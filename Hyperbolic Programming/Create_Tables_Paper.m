%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Reproducing the numerical results in the paper
%%
%% Copyright (c) 2026, by
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

short_version = false;

%% Set up the main directory

scriptDir_table = fileparts(mfilename('fullpath'));

% Directory for storing numerical results
resultsDir = fullfile(scriptDir_table, 'Results');

if ~isfolder(resultsDir)
    mkdir(resultsDir);
end

% Add the main directory to access shared functions
addpath(scriptDir_table);

%% Select numerical experiments

fprintf('\n====================================================\n');
fprintf('       DDS 3.0: Numerical Experiments\n');
fprintf('====================================================\n\n');

fprintf('0: Reproduce all tables and figures\n');
fprintf('1: Table 1 - Elementary symmetric polynomials\n');
fprintf('2: Table 2 - Projection problems: DDS vs FW\n');
fprintf('3: Table 3 - Vamos-like hyperbolic polynomials\n');
fprintf('4: Table 4 - Composition of hyperbolic polynomials\n');
fprintf('5: Table 5 - Quantum relative entropy minimization\n');
fprintf('6: Table 6 - Problems with two hyperbolic constraints\n');
fprintf('7: Table 7\n');
fprintf('8: Figure 2 - Comparison with the homotopy method\n');

fprintf('\n----------------------------------------------------\n');
fprintf('Notes:\n');
fprintf('Each row of Tables 2 and 3 reports the mean and\n');
fprintf('standard deviation of results over 10 instances.\n');
fprintf('Selecting a row of these tables runs all 10 instances.\n');
fprintf('Some of the larger instances may require substantial\n');
fprintf('computational time.\n');
fprintf('----------------------------------------------------\n\n');

table_number = input('Enter your selection (0-8): ');

% Validate the table number
assert(isnumeric(table_number) && ...
       isscalar(table_number) && ...
       ismember(table_number, 0:8), ...
       'Invalid selection. Please enter an integer from 0 to 8.');

%% Select table rows

if table_number >= 1 && table_number <= 7

    fprintf('\nEnter 0 to generate all rows of the selected table.\n');
    fprintf('Enter a single row number to generate one row.\n');
    fprintf('Enter a vector, e.g., [1 3 5], to generate multiple rows.\n\n');

    selected_rows = input('Enter row number(s): ');

    assert(isnumeric(selected_rows) && ...
           isreal(selected_rows) && ...
           isvector(selected_rows) && ...
           ~isempty(selected_rows) && ...
           all(isfinite(selected_rows)) && ...
           all(selected_rows == floor(selected_rows)) && ...
           (isequal(selected_rows,0) || all(selected_rows >= 1)), ...
           'Invalid row selection.');

    selected_rows = unique(selected_rows, 'stable');

else

    % Generate all rows when reproducing all experiments
    selected_rows = 0;

end

%% Set up the Frank-Wolfe solver if required

if table_number == 0 || table_number == 2

    % Check if the FW solver was manually downloaded
    fwDir = fullfile(scriptDir_table, 'solver');

    if ~isfile(fullfile(fwDir, 'poly_proj.m'))

        % Check if the repository was automatically downloaded
        fwDir = fullfile(scriptDir_table, ...
                        'dfw_projection-master', 'solver');

        if ~isfile(fullfile(fwDir, 'poly_proj.m'))

            fprintf('\nDownloading Frank-Wolfe solver...\n');

            url = ['https://github.com/bflourenco/', ...
                   'dfw_projection/archive/refs/heads/master.zip'];

            zipFile = [tempname, '.zip'];

            websave(zipFile, url);
            unzip(zipFile, scriptDir_table);
            delete(zipFile);

        end
    end

    % Verify that the required file exists
    assert(isfile(fullfile(fwDir, 'poly_proj.m')), ...
           'Frank-Wolfe solver installation failed.');

    % Add the solver to the MATLAB path
    addpath(genpath(fwDir));

    fprintf('Frank-Wolfe solver is ready.\n');

end

%% Table 1

if table_number == 0 || table_number == 1

    fprintf('\nGenerating results for Table 1...\n');

    run(fullfile(scriptDir_table, ...
        'Entropy-ESP', 'HB_entropy_Table.m'));

end

%% Table 2

if table_number == 0 || table_number == 2

    fprintf('\nGenerating results for Table 2...\n');
    fprintf('Each row represents 10 problem instances.\n');

    run(fullfile(scriptDir_table, ...
        'Projection-Hyper Cone', 'Proj_DDS_FW_Table.m'));

end

%% Table 3

if table_number == 0 || table_number == 3

    fprintf('\nGenerating results for Table 3...\n');
    fprintf('Each row represents 10 problem instances.\n');

    run(fullfile(scriptDir_table, ...
        'Vamos-like Hyper Poly', 'Proj_DDS_Vamos_Table.m'));

end

%% Table 4

if table_number == 0 || table_number == 4

    fprintf('\nGenerating results for Table 4...\n');

    run(fullfile(scriptDir_table, ...
        'Composite Hyperbolic', 'Proj_DDS_Comp_Table.m'));

end

%% Table 5

if table_number == 0 || table_number == 5

    fprintf('\nGenerating results for Table 5...\n');

    run(fullfile(scriptDir_table, ...
        'QRE-Hyper Cone', 'HB_QRE_Table.m'));

end

%% Figure 2

if table_number == 0 || table_number == 8

    fprintf('\nGenerating results for Figure 2...\n');

    run(fullfile(scriptDir_table, 'DDS_Homotopy_Fig.m'));

end

%% Table 6

if table_number == 0 || table_number == 6

    fprintf('\nGenerating results for Table 6...\n');

    run(fullfile(scriptDir_table, ...
        'HB_Unbounded', 'HB_double_unbounded.m'));

end

%% Table 7

if table_number == 0 || table_number == 7

    fprintf('\nGenerating results for Table 7...\n');

    run(fullfile(scriptDir_table, 'HB_Table7.m'));

end

%% Completion message

fprintf('\n====================================================\n');
fprintf('Selected numerical experiments completed.\n');
fprintf('Results directory:\n%s\n', scriptDir_table);
fprintf('====================================================\n');