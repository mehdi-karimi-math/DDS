%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% A file for creating Table 1 of the paper

%% Copyright (c) 2025, by 
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clearvars Z A b cons;
%% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);

NK=[  20   5;  
      20   10;
      20   15;
      50   10;
      50   25;
      50   30;
      100  10;
      100  20;
      100  30;
      200  10;
      200  20;
      200  30;
      500  10;
      500  20;
      500  30;
      1000 10;
      1000 20;
      1000 30;
      2000 10];

 %% Table settings

table_num = 1;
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

    num_var = NK(it,1);
    degree = NK(it,2);

    fprintf('\nTable 1, Row %d of %d: n = %d, k = %d\n', ...
            it, size(NK,1), num_var, degree);

    scriptDir = fileparts(mfilename('fullpath'));
    filename = fullfile(scriptDir, ...
                       sprintf('data_%d_%d.mat', num_var, degree));

    load(filename, 'A', 'c', 'b', 'cons');

    fprintf('Running DDS 3.0 ...\n');

    [x,y,info] = DDS(c,A,b,cons);

    size_c = length(c)-1;
    
    % Calculate the primal objective value
    obj_val = c(:)' * x(:);

    % Store numerical results
    results(it,:) = [num_var, degree, size_c, ...
                     nchoosek(num_var,degree), ...
                     info.iter, info.time, obj_val];

    % Generate LaTeX row
    fprintf(fid, ...
        '(%d,%d) & %d & %.1e & 0.5 & & & %d & %.2f & %.8e \\\\ \\hline\n', ...
        results(it,:));

end

fclose(fid);

%% Create MATLAB table

T1 = array2table(results(row_indices,:), 'VariableNames', ...
    {'n', 'k', '# of variables', '# of monomials', ...
     'DDS Iterations', 'DDS Time (s)', 'Optimal Value'});

% Add experiment numbers
T1 = addvars(T1, row_indices(:), ...
    'Before', 1, 'NewVariableNames', 'No.');

% Display the table
fprintf('\n====================================================\n');
fprintf('Final results for Table 1\n');
fprintf('====================================================\n\n');

disp(T1);

% Save CSV file
writetable(T1, ...
    fullfile(resultsDir, [base_filename '.csv']));

% Save MATLAB table
save(fullfile(resultsDir, [base_filename '.mat']), 'T1');