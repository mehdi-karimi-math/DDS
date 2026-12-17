%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Solving an optimization problem subject to two hyperbolic constraints.
%% Specifically:
%%                min  sum(x-y)  or sum(x+y)
%%                          x in Lambda(p_1,e_1),
%%                          y in Lambda(p_2,e_2),
%% The problem is unbounded for min  sum(x-y) and has an optimal solution for 
%% min  sum(x+y)

%% Copyright (c) 2026, by 
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

 clearvars c A b cons;
%% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);

NK=[  20   5  3;  
      20   10 5;
      20   15  10;
      50   10  5;
      50   25 10;
      50   30 20;
      100  10 5;
      100  20 10;
      100  30 20;
      200  10 5;
      200  20 10;
      200  30 20;
      500  10 5;
      500  20 10;
      500  30 20;
      ];

 %% Table settings

table_num = 6;
num_columns = 7;
total_rows = size(NK,1);

%% Determine the indices to generate

if ~exist('selected_rows', 'var') || isequal(selected_rows, 0)

    row_indices = 1:total_rows;

    if exist('short_version', 'var') && short_version
        row_indices = 1:min(12,total_rows);
    end

else

    row_indices = selected_rows(:)';

    assert(all(row_indices >= 1 & ...
               row_indices <= total_rows & ...
               row_indices == floor(row_indices)), ...
           'Selected index is outside the table range.');

end

%% Set up the output directory

if ~exist('scriptDir_table', 'var')
    scriptDir_table = fileparts(mfilename('fullpath'));
end

if ~exist('resultsDir', 'var')
    resultsDir = fullfile(scriptDir_table, 'Results');
end

if ~isfolder(resultsDir)
    mkdir(resultsDir);
end

%% Determine the output filename

base_filename = get_table_filename( ...
    table_num, row_indices, total_rows);

outfile = fullfile(resultsDir, [base_filename '.txt']);

fid = fopen(outfile, 'w');

assert(fid ~= -1, 'Unable to open the output file.');

fprintf(fid, '%% Table 6: Problems with two hyperbolic constraints\n\n');

fprintf(fid, ['$n$ & $k_1$ & $k_2$ & Optimal Value / Status & ' ...
              'DDS Iterations & DDS Time (s) \\\\ \\hline\n']);

%% Storage for numerical results

% Each parameter combination generates two rows
results = NaN(2*total_rows, num_columns);
DDS_status = cell(2*total_rows, 1);

% Manuscript row numbers corresponding to selected indices
paper_rows = reshape([2*row_indices-1; 2*row_indices], [], 1);
paper_rows_double = reshape([row_indices; row_indices], [], 1);

fprintf('\n====================================================\n');
fprintf('Table 6: Problems with two hyperbolic constraints\n');
fprintf('Each selected index generates two problem instances:\n');
fprintf('  Case 1: Problem with an optimal solution\n');
fprintf('  Case 2: Unbounded problem\n');
fprintf('====================================================\n');

%% Solve the selected problems

for it = row_indices

    num_var = NK(it,1);
    degree  = NK(it,2);
    degree2 = NK(it,3);

    n = num_var;

    fprintf('\nParameter combination %d of %d\n', it, total_rows);
    fprintf('n = %d, k1 = %d, k2 = %d\n', ...
            n, degree, degree2);

    A_HB = eye(n,n);
    b_HB = zeros(n,1);

    % Defining the first hyperbolic constraint

    cons{1,1} = 'HB';
    cons{1,2} = [n];
    cons{1,3} = generate_ek_slp(n, degree);
    cons{1,4} = 'straight_line';
    cons{1,5} = ones(n,1);

    A{1,1} = [A_HB zeros(n,n)];
    b{1,1} = b_HB;

    % Defining the second hyperbolic constraint

    cons{2,1} = 'HB';
    cons{2,2} = [n];
    cons{2,3} = generate_ek_slp(n, degree2);
    cons{2,4} = 'straight_line';
    cons{2,5} = ones(n,1);

    A{2,1} = [zeros(n,n) A_HB];
    b{2,1} = b_HB;

    %% Solve both cases

    for cas = 1:2

        % Original manuscript row number
        row = 2*(it-1) + cas;

        fprintf('\nTable 6, Paper Row %d of %d\n', ...
                row, 2*total_rows);

        if cas == 1

            c = [ones(n,1); ones(n,1)];

            fprintf('Case 1: Expected optimal solution\n');

        else

            c = [ones(n,1); -ones(n,1)];

            fprintf('Case 2: Expected unboundedness\n');

        end

        [x,y,info] = DDS(c,A,b,cons);

        % Store problem parameters and computational results
        results(row,1:6) = [n, degree, degree2, cas, ...
                            info.iter, info.time];

        %% Report solver results

        if info.status == 1

            % Calculate the optimal objective value
            obj_val = c(:)' * x(:);

            results(row,7) = obj_val;
            DDS_status{row} = 'Optimal';

            fprintf(fid, ...
                '%d & %d & %d & %.8e & %d & %.2f \\\\ \\hline\n', ...
                results(row,[1:3,7,5:6]));

        else

            % Store the actual DDS termination status
            DDS_status{row} = 'Unbounded';

            fprintf(fid, ...
                '%d & %d & %d & %s & %d & %.2f \\\\ \\hline\n', ...
                n, degree, degree2, DDS_status{row}, ...
                info.iter, info.time);

        end

    end

end

fclose(fid);

%% Create MATLAB table

T6 = array2table(results(paper_rows,:), 'VariableNames', ...
    {'n', 'k1', 'k2', 'Case', ...
     'DDS Iterations', 'DDS Time (s)', 'Optimal Value'});

% Add solver status
T6.('DDS Status') = DDS_status(paper_rows);

% Add original manuscript row numbers
T6 = addvars(T6, paper_rows_double, ...
    'Before', 1, ...
    'NewVariableNames', 'Paper Row');

%% Display final results

fprintf('\n====================================================\n');
fprintf('Final results for Table 6\n');
fprintf('====================================================\n\n');

disp(T6);

%% Save the results

writetable(T6, fullfile(resultsDir, [base_filename '.csv']));

save(fullfile(resultsDir, [base_filename '.mat']), 'T6');

fprintf('\nResults saved in:\n%s\n', resultsDir);
fprintf('Output filename: %s\n', base_filename);