%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Minimizing quantum relative entropy subject to hyperbolic and linear constraints.

%% Copyright (c) 2026, by
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% This code solve the following optimization problem
%       min    qre(I+x_1*A_1+...+x_m*A_m, I+y_1*B_1+...+y_m*B_m)
%       s.t.   x \in Lambda(p,e)
%              x >= gamma
% where qre(X,Y) is the quantum relative entropy of two symmetric
% functions, and Lambda(p,e) is the hyperbolicity cone created by 
% p in the direction of e. In this file, p is the elementray symmetric
% polynoial with parametr (m,k). 

 clearvars Z A b cons;

 %% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);

 NK=[10 10 5 .1;
     10 10 5 1;
     20 10 5 .1;
     20 10 5 1;
     30 50 10 .1;
     30 50 10 1;
     30 100 10 .1;
     30 100 10 1;
     50 50 10 .1;
     50 50 10 1;
     50 200 10 .1;
     50 200 10 1;
     100 50 10 .1;
     100 50 10 1;
     100 500 10 .1;
     100 500 10 1;
     100 1000 10 .1;
     100 1000 10 1;
 ];
 
 %% Table settings

table_num = 5;
num_columns = 7;
total_rows = size(NK,1);

%% Determine the rows to generate

if ~exist('selected_rows', 'var') || isequal(selected_rows, 0)

    row_indices = 1:total_rows;

    % Generate a smaller table if short_version is enabled
    if exist('short_version', 'var') && short_version
        row_indices = 1:min(2,total_rows);
    end

else

    row_indices = selected_rows(:)';

    assert(all(row_indices >= 1 & ...
               row_indices <= total_rows & ...
               row_indices == floor(row_indices)), ...
           'Selected row number is outside the table range.');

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

%% Storage for numerical results

results = NaN(numel(row_indices), num_columns);
for r = 1:length(row_indices)

    it = row_indices(r);

    fprintf('\nGenerating paper row %d\n', it);

    k = NK(it,1);
    num_var = NK(it,2);
    degree = NK(it,3);
    gamma = NK(it,4);

    fprintf(['\nTable 5, Row %d of %d: ' ...
             'k = %d, n = %d, degree = %d, gamma = %.1f\n'], ...
             it, size(NK,1), k, num_var, degree, gamma);

    scriptDir = fileparts(mfilename('fullpath'));

    if gamma == .1
        filename = fullfile(scriptDir, ...
            sprintf('data_%d_%d_%d.mat', k, num_var, degree));
    elseif gamma == 1
        filename = fullfile(scriptDir, ...
            sprintf('data_%d_%d_%d_infea.mat', k, num_var, degree));
    end

    load(filename, 'c', 'A', 'b', 'cons');

    fprintf('Running DDS 3.0 ...\n');

    [x,y,info] = DDS(c,A,b,cons);

    % Store problem parameters and computational results
    results(it,1:6) = [k, num_var, degree, gamma, ...
                       info.iter, info.time];

    if info.status == 1

        % Calculate the primal objective value
        obj_val = c(:)' * x(:);

        results(it,7) = obj_val;
        DDS_status{it} = 'Optimal';

        % Generate LaTeX row with optimal objective value
        fprintf(fid, ...
            '%d & %d & %d & %.1f & %.8e & %d & %.1f \\\\ \\hline\n', ...
            results(it,[1:4,7,5:6]));

    else
        
        results(it,7) = NaN;
        DDS_status{it} = 'Infeasible';

        % Generate LaTeX row for infeasible problem
        fprintf(fid, ...
            '%d & %d & %d & %.1f & Infeasible & %d & %.1f \\\\ \\hline\n', ...
            results(it,1:6));

    end

end

fclose(fid);

%% Create MATLAB table

T5 = array2table(results(row_indices,:), 'VariableNames', ...
    {'k', '# of variables', 'Degree', 'Gamma', ...
     'DDS Iterations', 'DDS Time (s)', 'Optimal Value'});

% Add solver status column
selected_status = DDS_status(row_indices);
T5.('DDS Status') = selected_status(:);

% Add original manuscript row numbers
T5 = addvars(T5, row_indices(:), ...
    'Before', 1, ...
    'NewVariableNames', 'Paper Row');

% Display the table
fprintf('\n====================================================\n');
fprintf('Final results for Table 5\n');
fprintf('====================================================\n\n');

disp(T5);

% Save CSV file
writetable(T5, ...
    fullfile(resultsDir, [base_filename '.csv']));

% Save MATLAB table
save(fullfile(resultsDir, [base_filename '.mat']), 'T5');